local _, addon = ...
local E, P, C, D, L, LEM = addon.E, addon.P, addon.C, addon.D, addon.L, addon.LibEditMode
addon.Anchor = {}

-- Lua
local _G = getfenv(0)
local hooksecurefunc = _G.hooksecurefunc
local ipairs = _G.ipairs
local m_floor = _G.math.floor
local m_min = _G.math.min
local m_random = _G.math.random
local m_round = _G.math.round
local next = _G.next
local s_format = _G.string.format
local t_insert = _G.table.insert
local t_removemulti = _G.table.removemulti
local t_removevalue = _G.table.removevalue
local t_wipe = _G.table.wipe
local tonumber = _G.tonumber
local tostring = _G.tostring

-- Mine
local anchors = {}
local activeAnchors = {}
local options = {}

E:RegisterEvent("PLAYER_REGEN_ENABLED", function()
	for _, anchor in next, activeAnchors do
		anchor:DeferredRefreshQueue()
	end
end)

local fullscreenParent = UIParent

local function reparentRefresh(parent)
	if fullscreenParent == parent then
		for _, anchor in next, activeAnchors do
			anchor:ReparentToasts()
			anchor:Resume()
			anchor:DeferredRefreshQueue()
		end
	end
end

-- do this in case it's a cinematic frame that's hiding UIParent
UIParent:HookScript("OnHide", function()
	for _, anchor in next, activeAnchors do
		anchor:Pause()
	end
end)

UIParent:HookScript("OnShow", function(self)
	reparentRefresh(self)
end)

hooksecurefunc(AlertFrame, "SetFullScreenFrame", function(_, frame)
	fullscreenParent = frame

	reparentRefresh(frame)
end)

hooksecurefunc(AlertFrame, "ClearFullScreenFrame", function()
	fullscreenParent = UIParent
end)

local costructAnchor
do
	local refreshDummyToast
	do
		local icons = {
			"Interface/ICONS/Spell_Misc_EmotionAfraid",
			"Interface/ICONS/Spell_Misc_EmotionAngry",
			"Interface/ICONS/Spell_Misc_EmotionHappy",
			"Interface/ICONS/Spell_Misc_EmotionSad",
		}

		function refreshDummyToast(toast, anchor)
			if not activeAnchors[anchor:GetID()] then return end

			addon.Skin:Apply(toast, anchor:GetSkinData())

			toast:SetScale(anchor:GetConfig().scale)

			toast.Title:SetText("You Broke!")
			toast.Text:SetText("Something, Probably /jk")
			toast.Icon:SetTexture(icons[m_random(1, 4)])
		end
	end

	local function anchorOnSizeChanged(self)
		if not activeAnchors[self:GetID()] then return end

		if self:IsPaused() then
			local config = self:GetConfig()

			self.DummyToast:SetScale(config.scale)
		end
	end

	local function onPositionChanged(anchor, layoutName, point, x, y)
		local index = anchor:GetID()
		if not activeAnchors[index] then return end

		C.db.profile.layouts[layoutName].anchors[index].point.point = point
		C.db.profile.layouts[layoutName].anchors[index].point.x = x
		C.db.profile.layouts[layoutName].anchors[index].point.y = y
	end

	local function floatFormatter(value)
		return s_format("%.1f", value)
	end

	local anchor_proto = {}
	do
		function anchor_proto:AcquireToast()
			local toast, isNew = self.toastPool:Acquire()
			if isNew then
				addon.Skin:Set(toast, self:GetSkinID())
			end

			return toast
		end

		function anchor_proto:ReleaseToast(toast)
			addon.Skin:Reset(toast, self:GetSkinID())

			self.toastPool:Release(toast)
		end

		function anchor_proto:ReparentToasts()
			for _, toast in next, self.active do
				toast:SetParent(fullscreenParent)
			end
		end

		function anchor_proto:FindToast(event, dataType, dataValue)
			for _, toast in next, self.active do
				if (not event or event == toast.data.event) and (toast.data[dataType] == dataValue) then
					return toast
				end
			end

			for _, toast in next, self.queued do
				if (not event or event == toast.data.event) and (toast.data[dataType] == dataValue) then
					return toast, true
				end
			end

			for _, toast in next, self.queuedDND do
				if (not event or event == toast.data.event) and (toast.data[dataType] == dataValue) then
					return toast, true
				end
			end
		end

		function anchor_proto:QueueToast(toast, isDND)
			if isDND then
				t_insert(self.queuedDND, toast)
			else
				t_insert(self.queued, toast)
			end

			self:DeferredRefreshQueue()
		end

		function anchor_proto:DequeueToast(toast, isInstant)
			t_removevalue(self.queued, toast)
			t_removevalue(self.queuedDND, toast)

			if t_removevalue(self.active, toast) > 0 then
				if isInstant then
					self:RefreshQueue()
				else
					self:DeferredRefreshQueue()
				end
			end

			self:ReleaseToast(toast)
		end

		function anchor_proto:Flush()
			t_wipe(self.active)
			t_wipe(self.queued)
			t_wipe(self.queuedDND)

			self.toastPool:ReleaseAll()
		end

		function anchor_proto:Pause()
			self.isPaused = true

			self.DummyToast:Show()
		end

		function anchor_proto:Resume()
			self.isPaused = false

			self.DummyToast:Hide()
		end

		function anchor_proto:IsPaused()
			return self.isPaused
		end

		function anchor_proto:GetConfig()
			return addon:GetAnchorConfigByID(self:GetID())
		end

		function anchor_proto:GetSkinID()
			return self:GetConfig().skin
		end

		function anchor_proto:GetSkinData()
			return addon.Skin:GetData(self:GetSkinID())
		end

		function anchor_proto:RefreshSkin()
			local skinID = self:GetSkinID()

			for toast in self.toastPool:EnumerateActive() do
				addon.Skin:Set(toast, skinID)
			end

			for _, toast in self.toastPool:EnumerateInactive() do
				addon.Skin:Set(toast, skinID)
			end

			addon.Skin:Apply(self.DummyToast, self:GetSkinData())
		end

		function anchor_proto:RefreshStrata()
			for _, toast in next, self.active do
				toast:SetFrameStrata(C.db.profile.strata)
			end
		end

		function anchor_proto:DumpActive()
			print(L["ANCHOR_FRAME_#"]:format(self:GetID()), "|cff44dc36Active|r Toasts:")

			for _, toast in next, self.active do
				print("  |cff267dce" .. toast:GetDebugName() .. "|r:")

				for k, v in next, toast.data do
					print("    |cfff6c442" .. k .. "|r:", v)
				end
			end
		end

		function anchor_proto:DumpQueued()
			print(L["ANCHOR_FRAME_#"]:format(self:GetID()), "|cffdc4436Queued|r Toasts:")

			for _, toast in next, self.queued do
				print("  |cff267dce" .. toast:GetDebugName() .. "|r:")

				for k, v in next, toast.data do
					print("    |cfff6c442" .. k .. "|r:", v)
				end
			end

			for _, toast in next, self.queuedDND do
				print("  |cff267dce" .. toast:GetDebugName() .. "|r:")

				for k, v in next, toast.data do
					print("    |cfff6c442" .. k .. "|r:", v)
				end
			end
		end

		function anchor_proto:DeferredRefreshQueue()
			if not self.deferredUpdate then
				self.deferredUpdate = function()
					self:RefreshQueue()

					self.timer = nil
				end
			end

			if not self.timer then
				self.timer = C_Timer.NewTimer(0.1, self.deferredUpdate)
			end
		end

		do
			local function setUpToast(toast, config)
				toast:SetParent(fullscreenParent)
				toast:SetFrameStrata(C.db.profile.strata)
				toast:SetScale(config.scale)
				toast:SetFadeOutDelay(config.fadeout_delay)
				toast:Show()

				return toast
			end

			function anchor_proto:RefreshQueue()
				if not activeAnchors[self:GetID()] then return end
				if not fullscreenParent:IsShown() then return end

				local config = self:GetConfig()
				local active = self.active

				if not self:IsPaused() then
					if #active < config.max_active_toasts then
						local num = m_min(config.max_active_toasts - #active, #self.queued)
						for _, queued in next, {t_removemulti(self.queued, 1, num)} do
							t_insert(active, setUpToast(queued, config))
						end

						if not InCombatLockdown() then
							num = m_min(config.max_active_toasts - #active, #self.queuedDND)
							for _, queued in next, {t_removemulti(self.queuedDND, 1, num)} do
								t_insert(active, setUpToast(queued, config))
							end
						end
					end
				end

				local scale = config.scale
				local xStep = m_round(224 * scale + config.growth_offset_x)
				local yStep = m_round(48 * scale + config.growth_offset_y)

				for i, toast in ipairs(active) do
					if config.growth_direction == "DOWN" then
						if i == 1 then
							toast:SetPoint("TOPLEFT", self, "TOPLEFT", 0, 0)
						else
							toast:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -yStep * (i - 1))
						end
					elseif config.growth_direction == "UP" then
						if i == 1 then
							toast:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 0, 0)
						else
							toast:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 0, yStep * (i - 1))
						end
					elseif config.growth_direction == "LEFT" then
						if i == 1 then
							toast:SetPoint("TOPRIGHT", self, "TOPRIGHT", 0, 0)
						else
							toast:SetPoint("TOPRIGHT", self, "TOPRIGHT", -xStep * (i - 1), 0)
						end
					elseif config.growth_direction == "RIGHT" then
						if i == 1 then
							toast:SetPoint("TOPLEFT", self, "TOPLEFT", 0, 0)
						else
							toast:SetPoint("TOPLEFT", self, "TOPLEFT", xStep * (i - 1), 0)
						end
					end
				end
			end
		end
	end

	local getSkinOptions
	do
		local t = {}

		function getSkinOptions()
			t_wipe(t)

			local list = addon.Skin:GetList()
			for i, id in next, addon.Skin:GetOrder() do
				t[i] = {
					isRadio = true,
					text = list[id],
					value = id
				}
			end

			return t
		end
	end

	function costructAnchor(index)
		local anchor = Mixin(CreateFrame("Button", "LSToastAnchor" .. index, UIParent), anchor_proto)
		anchor:SetID(index)
		anchor:SetClampedToScreen(true)
		anchor:SetClampRectInsets(-4, 4, 4, -4)
		anchor:SetScript("OnSizeChanged", anchorOnSizeChanged)
		anchor:Hide()

		local toast = addon.Toast:GetDummy()
		toast:SetPoint("TOPLEFT", anchor, "TOPLEFT", 0, 0)
		toast:SetScript("OnShow", function(self)
			refreshDummyToast(self, anchor)
		end)
		anchor.DummyToast = toast

		anchor.toastPool = addon.Toast:CreatePool(anchor)
		anchor.active = {}
		anchor.queued = {}
		anchor.queuedDND = {}
		anchor.timer = nil

		LEM:AddFrame(anchor, onPositionChanged, D.profile.layouts["*"].anchors["**"].point, L["ANCHOR_FRAME_#"]:format(index))

		LEM:AddFrameSettings(anchor, {
			{
				name = L["SKIN"],
				kind = LEM.SettingType.Dropdown,
				default = D.profile.layouts["*"].anchors["**"].skin,
				get = function(layoutName)
					return C.db.profile.layouts[layoutName].anchors[index].skin
				end,
				set = function(layoutName, value)
					if C.db.profile.layouts[layoutName].anchors[index].skin ~= value then
						C.db.profile.layouts[layoutName].anchors[index].skin = value

						addon.Anchor:RefreshSkin(index)
					end
				end,
				values = getSkinOptions,
			},
			{
				name = L["TOAST_NUM"],
				desc = L["DEFAULT_VALUE"]:format(D.profile.layouts["*"].anchors["**"].max_active_toasts),
				kind = LEM.SettingType.Slider,
				default = D.profile.layouts["*"].anchors["**"].max_active_toasts,
				get = function(layoutName)
					return C.db.profile.layouts[layoutName].anchors[index].max_active_toasts
				end,
				set = function(layoutName, value)
					if C.db.profile.layouts[layoutName].anchors[index].max_active_toasts ~= value then
						C.db.profile.layouts[layoutName].anchors[index].max_active_toasts = value
					end
				end,
				minValue = 1,
				maxValue = 20,
				valueStep = 1,
			},
			{
				name = _G.HUD_EDIT_MODE_SETTING_BAGS_SIZE,
				desc = L["DEFAULT_VALUE"]:format(D.profile.layouts["*"].anchors["**"].scale),
				kind = LEM.SettingType.Slider,
				default = D.profile.layouts["*"].anchors["**"].scale,
				get = function(layoutName)
					return C.db.profile.layouts[layoutName].anchors[index].scale
				end,
				set = function(layoutName, value)
					value = m_floor((value + 0.005) * 100) / 100
					if C.db.profile.layouts[layoutName].anchors[index].scale ~= value then
						C.db.profile.layouts[layoutName].anchors[index].scale = value

						anchor:SetSize(m_round(224 * value), m_round(48 * value))
					end
				end,
				minValue = 0.5,
				maxValue = 2,
				valueStep = 0.01,
				formatter = FormatPercentageRounded,
			},
			{
				name = L["FADE_OUT_DELAY"],
				desc = L["DEFAULT_VALUE"]:format(D.profile.layouts["*"].anchors["**"].fadeout_delay),
				kind = LEM.SettingType.Slider,
				default = D.profile.layouts["*"].anchors["**"].fadeout_delay,
				get = function(layoutName)
					return C.db.profile.layouts[layoutName].anchors[index].fadeout_delay
				end,
				set = function(layoutName, value)
					value = m_floor((value + 0.05) * 10) / 10
					if C.db.profile.layouts[layoutName].anchors[index].fadeout_delay ~= value then
						C.db.profile.layouts[layoutName].anchors[index].fadeout_delay = value
					end
				end,
				minValue = 0.8,
				maxValue = 30,
				valueStep = 0.1,
				formatter = floatFormatter,
			},
			{
				name = L["GROWTH"],
				kind = LEM.SettingType.Divider,
			},
			{
				name = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION,
				kind = LEM.SettingType.Dropdown,
				default = D.profile.layouts["*"].anchors["**"].growth_direction,
				get = function(layoutName)
					return C.db.profile.layouts[layoutName].anchors[index].growth_direction
				end,
				set = function(layoutName, value)
					if C.db.profile.layouts[layoutName].anchors[index].growth_direction ~= value then
						C.db.profile.layouts[layoutName].anchors[index].growth_direction = value

						anchor:DeferredRefreshQueue()
					end
				end,
				values = {
					{
						isRadio = true,
						text = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION_UP,
						value = "UP",
					},
					{
						isRadio = true,
						text = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION_DOWN,
						value = "DOWN",
					},
					{
						isRadio = true,
						text = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION_LEFT,
						value = "LEFT",
					},
					{
						isRadio = true,
						text = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION_RIGHT,
						value = "RIGHT",
					},
				},
			},
			{
				name = L["OFFSET_X"],
				desc = L["DEFAULT_VALUE"]:format(D.profile.layouts["*"].anchors["**"].growth_offset_x),
				kind = LEM.SettingType.Slider,
				default = D.profile.layouts["*"].anchors["**"].growth_offset_x,
				get = function(layoutName)
					return C.db.profile.layouts[layoutName].anchors[index].growth_offset_x
				end,
				set = function(layoutName, value)
					if C.db.profile.layouts[layoutName].anchors[index].growth_offset_x ~= value then
						C.db.profile.layouts[layoutName].anchors[index].growth_offset_x = value

						anchor:DeferredRefreshQueue()
					end
				end,
				minValue = 4,
				maxValue = 48,
				valueStep = 1,
			},
			{
				name = L["OFFSET_Y"],
				desc = L["DEFAULT_VALUE"]:format(D.profile.layouts["*"].anchors["**"].growth_offset_y),
				kind = LEM.SettingType.Slider,
				default = D.profile.layouts["*"].anchors["**"].growth_offset_y,
				get = function(layoutName)
					return C.db.profile.layouts[layoutName].anchors[index].growth_offset_y
				end,
				set = function(layoutName, value)
					if C.db.profile.layouts[layoutName].anchors[index].growth_offset_y ~= value then
						C.db.profile.layouts[layoutName].anchors[index].growth_offset_y = value

						anchor:DeferredRefreshQueue()
					end
				end,
				minValue = 4,
				maxValue = 48,
				valueStep = 1,
			},
		})

		LEM:RegisterCallback("enter", function()
			if not activeAnchors[index] then return end

			anchor:Pause()
		end)

		LEM:RegisterCallback("exit", function()
			if not activeAnchors[index] then return end

			anchor:Resume()
			anchor:RefreshQueue()
		end)

		t_insert(anchors, index, anchor)

		return anchor
	end
end

local addAnchor
do
	local function delete(info)
		addon:RemoveAnchorConfigByID(tonumber(info[#info - 1]))
		addon:UpdateLayoutSettings()
		addon.Anchor:UpdateOptions()
	end

	local function resetPosition(info)
		addon:ResetAnchorPointByID(tonumber(info[#info - 1]))
		addon:UpdateLayoutSettings()
	end

	local function getAnchorForType(info)
		return addon:GetAnchorIDForType(info[#info]) == tonumber(info[#info - 1])
	end

	local function setAnchorForType(info)
		addon:GetTypeConfigs()[info[#info]] = tonumber(info[#info - 1])
	end

	function addAnchor(index)
		if not activeAnchors[index] then
			-- while a pool could be used here, it's rarely used, so it's not worth it
			activeAnchors[index] = anchors[index] or costructAnchor(index)

			activeAnchors[index]:Flush()

			if not options[index] then
				options[index] = {
					order = 9 + index,
					type = "group",
					name = L["ANCHOR_FRAME_#"]:format(index),
					inline = true,
					get = getAnchorForType,
					set = setAnchorForType,
					args = {
						spacer_1 = {
							order = 9996,
							type = "description",
							name = " ",
						},
						reset = {
							order = 9997,
							name = _G.HUD_EDIT_MODE_RESET_POSITION,
							type = "execute",
							width = "full",
							func = resetPosition,
						},
					},
				}

				if index ~= 1 then
					options[index].args.delete = {
						order = 9999,
						name = L["DELETE"],
						type = "execute",
						width = "full",
						func = delete,
					}
				end
			end

			C.options.args.anchors.args[tostring(index)] = options[index]
		end
	end
end

local function removeAnchor(index)
	if index ~= 1 and activeAnchors[index] then

		activeAnchors[index]:Resume()
		activeAnchors[index]:Flush()
		activeAnchors[index]:Hide()
		activeAnchors[index] = nil

		C.options.args.anchors.args[tostring(index)] = nil
	end
end

local function layoutCallback(layoutName)
	-- AceDB takes care of layout table duplication
	local layout = C.db.profile.layouts[layoutName]
	local numAnchorConfigs = addon:GetNumAnchorConfigs()

	for i = 1, numAnchorConfigs do
		addAnchor(i)
	end

	for i = numAnchorConfigs + 1, #anchors do
		removeAnchor(i)
	end

	for _, anchor in next, activeAnchors do
		local id = anchor:GetID()
		local config = layout.anchors[id]

		-- it's here because of the anchor #1 whose config isn't created via AddAnchorConfigByID, instead of
		-- overcomplicating things I'll just reassign ids here
		config.id = id

		-- it'd load even if the skin got deleted, but there would be an empty field in the config
		if not addon.Skin:GetName(config.skin) then
			config.skin = "default"
		end

		anchor:SetSize(m_round(224 * config.scale), m_round(48 * config.scale))
		anchor:ClearAllPoints()
		anchor:SetPoint(config.point.point, config.point.x, config.point.y)

		if LEM.isEditing then
			anchor:Show()
			anchor:Pause()
		else
			anchor:Hide()
			anchor:Resume()
		end
	end

	addon.Anchor:UpdateOptions()
end

LEM:RegisterCallback("layout", layoutCallback)

LEM:RegisterCallback("enter", function()
	for _, anchor in next, activeAnchors do
		anchor:Show()
	end
end)

LEM:RegisterCallback("exit", function()
	for _, anchor in next, activeAnchors do
		anchor:Hide()
	end
end)

function addon:UpdateLayoutSettings()
	layoutCallback(addon:GetActiveLayoutName())
end

function addon.Anchor:Get(index)
	return activeAnchors[index]
end

function addon.Anchor:Flush(index)
	activeAnchors[index]:Flush()
end

function addon.Anchor:FlushAll()
	for _, anchor in next, activeAnchors do
		anchor:Flush()
	end
end

function addon.Anchor:DumpToasts()
	for _, anchor in next, activeAnchors do
		anchor:DumpActive()
		anchor:DumpQueued()
	end
end

function addon.Anchor:CheckSkins(deletedID)
	for _, anchor in next, activeAnchors do
		if anchor:GetSkinID() == deletedID then
			local config = anchor:GetConfig()
			config.skin = "default"

			anchor:RefreshSkin()
		end
	end
end

function addon.Anchor:RefreshSkin(anchorID)
	local anchor = activeAnchors[anchorID]
	if anchor then
		anchor:RefreshSkin()
	end
end

function addon.Anchor:RefreshStrata()
	for _, anchor in next, activeAnchors do
		anchor:RefreshStrata()
	end
end

function addon.Anchor:GetActive()
	return activeAnchors
end

function addon.Anchor:UpdateOptions()
	local num = addon:GetNumAnchorConfigs()

	for k in next, C.db.profile.types do
		for i = 1, num do
			i = tostring(i)
			if C.options.args.types.args[k] and C.options.args.anchors.args[i] and not C.options.args.anchors.args[i].args[k] then
				C.options.args.anchors.args[i].args[k] = {
					order = C.options.args.types.args[k].order,
					type = "toggle",
					name = C.options.args.types.args[k].name,
				}
			end
		end
	end
end
