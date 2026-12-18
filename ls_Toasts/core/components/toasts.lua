local _, addon = ...
local E, P, C, D, L = addon.E, addon.P, addon.C, addon.D, addon.L
addon.Toasts = {}

-- Lua
local _G = getfenv(0)
local next = _G.next
local t_insert = _G.table.insert
local t_remove = _G.table.remove
local t_wipe = _G.table.wipe
local type = _G.type
local unpack = _G.unpack

-- Mine
local freeToasts = {}
local toasts = {}

local toast_proto = {}
do
	function toast_proto:OnShow()
		if self._data.init_show then
			if self._data.sound_file then
				PlaySound(self._data.sound_file)
			end

			self:FadeIn(self._data.vfx)
			self:FadeOut()

			self._data.init_show = false
		end
	end

	function toast_proto:OnClick(button)
		if button == "RightButton" then
			self:Release()
		end
	end

	function toast_proto:OnEnter()
		local quadrant = E:GetScreenQuadrant(self)
		local p, rP, x, y = "TOPLEFT", "BOTTOMRIGHT", -2, 2

		if quadrant == "BOTTOMLEFT" or quadrant == "BOTTOM" then
			p, rP, x, y = "BOTTOMLEFT", "TOPRIGHT", -2, -2
		elseif quadrant == "TOPRIGHT" or quadrant == "RIGHT" then
			p, rP, x, y = "TOPRIGHT", "BOTTOMLEFT", 2, 2
		elseif quadrant == "BOTTOMRIGHT" then
			p, rP, x, y = "BOTTOMRIGHT", "TOPLEFT", 2, -2
		end

		addon.Tooltip:SetAnchor(self, p, rP, x, y)

		self:StopFadeOut()
	end

	function toast_proto:OnLeave()
		BattlePetTooltip:Hide()
		GameTooltip:Hide()
		GarrisonFollowerTooltip:Hide()
		GarrisonShipyardFollowerTooltip:Hide()

		self:FadeOut()
	end

	function toast_proto:FadeIn(showVFX)
		if showVFX then
			self.AnimInFull:Play()
		else
			self.AnimInReduced:Play()
		end
	end

	function toast_proto:StopFadeIn()
		self.AnimInFull:Stop()
		self.AnimInReduced:Stop()
	end

	function toast_proto:FadeOut()
		self.AnimOut:Stop()
		self.AnimOut:Play()
	end

	function toast_proto:StopFadeOut()
		self.AnimOut:Stop()
		self:SetAlpha(1)
	end

	local order = 0
	function toast_proto:Spawn(anchorID, isDND)
		order = order + 1

		self._data.anchor = anchorID
		self._data.dnd = isDND
		self._data.order = order

		local config = addon:GetAnchorConfigByID(anchorID)

		self:SetScale(config.scale)
		self.AnimOut.Anim1:SetStartDelay(config.fadeout_delay)

		P:Queue(self, anchorID)

		P.CallbackHandler:Fire("ToastSpawned", self)
	end

	function toast_proto:Release()
		self:SetParent(UIParent)
		self:ClearAllPoints()
		self:SetAlpha(1)
		self:Hide()
		self:SetScript("OnClick", self.OnClick)
		self:SetScript("OnEnter", self.OnEnter)

		self:HideArrows()
		self:StopFadeIn()
		self:StopFadeOut()
		self:SetLeavesShown(false)
		self:SetDragonShown(false)
		self:SetIconOffset(0, 0)
		self:SetIconSize(42, 42)
		self:SetIconBorderShown(true)
		self:SetIconHighlightShown(false)
		self:ResetBottomIconText()
		self:ResetMiddleIconText()
		self:ResetTopIconText()
		self:ResetText()
		self:SetTitle("")
		self:ResetSlots()

		P:ResetSkin(self)

		-- a toast that's recycled before spawning
		if self._data.anchor then
			P:Dequeue(self, self._data.anchor)
		end

		t_wipe(self._data)
		t_insert(freeToasts, self)

		self._data.init_show = true

		P.CallbackHandler:Fire("ToastReleased", self)
	end

	function toast_proto:SetBackground(id)
		local skin = P:GetSkin(C.db.profile.skin)

		if not skin.bg[id] then
			id = "default"
		end

		if type(skin.bg[id].texture) == "table" then
			self.Background:SetColorTexture(unpack(skin.bg[id].texture))
			self.Background:SetHorizTile(false)
			self.Background:SetVertTile(false)
			self.Background:SetTexCoord(1, 0, 1, 0)
		else
			if skin.bg[id].tile then
				self.Background:SetTexture(skin.bg[id].texture, "REPEAT", "REPEAT")
				self.Background:SetHorizTile(true)
				self.Background:SetVertTile(true)
				self.Background:SetTexCoord(1, 0, 1, 0)
			else
				self.Background:SetTexture(skin.bg[id].texture)
				self.Background:SetHorizTile(false)
				self.Background:SetVertTile(false)
				self.Background:SetTexCoord(unpack(skin.bg[id].tex_coords))
			end
		end

		self.Background:SetVertexColor(unpack(skin.bg[id].color))
	end

	function toast_proto:SetBorderColor(...)
		self.Border:SetVertexColor(...) -- ACHIEVEMENT_GOLD_BORDER_COLOR
	end

	function toast_proto:SetTitle(...)
		self.Title:SetText(...)
	end

	function toast_proto:SetFormattedTitle(...)
		self.Title:SetFormattedText(...)
	end

	function toast_proto:SetText(...)
		self.Text:SetText(...)
	end

	function toast_proto:SetFormattedText(...)
		self.Text:SetFormattedText(...)
	end

	function toast_proto:SetAnimatedText(...)
		self.Text:SetAnimatedText(...)
	end

	function toast_proto:ResetText()
		self.Text:ResetText()
	end

	function toast_proto:SetTextColor(...)
		self.Text:SetTextColor(...)
	end

	function toast_proto:SetIconTexture(texture, l, r, t, b)
		self.Icon:SetTexture(texture)

		if l then
			self.Icon:SetTexCoord(l, r, t, b)
		end
	end

	function toast_proto:SetIconAtlas(atlas, resetTexCoords)
		self.Icon:SetAtlas(atlas, false, nil, resetTexCoords or false)
	end

	function toast_proto:SetIconSize(...)
		self.Icon:SetSize(...)
	end

	function toast_proto:SetIconOffset(...)
		self.Icon:SetPoint("TOPLEFT", ...)
	end

	function toast_proto:SetIconBorderColor(...)
		self.IconBorder:SetVertexColor(...)
	end

	function toast_proto:SetIconBorderShown(...)
		self.IconBorder:SetShown(...)
	end

	function toast_proto:SetBottomIconText(text)
		self.IconText1:SetText(text)
		self.IconText1Background:SetShown(text ~= "")
	end

	function toast_proto:SetFormattedBottomIconText(...)
		self.IconText1:SetFormattedText(...)
		self.IconText1Background:Show()
	end

	function toast_proto:SetAnimatedBottomIconText(text, formatter)
		self.IconText1:SetAnimatedText(text, formatter)
		self.IconText1Background:SetShown(formatter(text) ~= "")
	end

	function toast_proto:ResetBottomIconText()
		self.IconText1:ResetText()
		self.IconText1Background:Hide()
	end

	function toast_proto:SetMiddleIconText(...)
		self.IconText2:SetText(...)
		self.IconText2.Blink:Stop()
		self.IconText2.Blink:Play()
	end

	function toast_proto:SetFormattedMiddleIconText(...)
		self.IconText2:SetFormattedText(...)
		self.IconText2.Blink:Stop()
		self.IconText2.Blink:Play()
	end

	function toast_proto:SetAnimatedMiddleIconText(text, formatter)
		self.IconText2:SetAnimatedText(text, formatter)
		self.IconText2.Blink:Stop()
		self.IconText2.Blink:Play()
	end

	function toast_proto:ResetMiddleIconText()
		self.IconText2:ResetText()
		self.IconText2.Blink:Stop()
	end

	function toast_proto:SetTopIconText(text)
		self.IconText3:SetText(text)
		self.IconText3Background:SetShown(text ~= "")
	end

	function toast_proto:SetFormattedTopIconText(...)
		self.IconText3:SetFormattedText(...)
		self.IconText3Background:Show()
	end

	function toast_proto:SetAnimatedTopIconText(text, formatter)
		self.IconText3:SetAnimatedText(text, formatter)
		self.IconText3Background:SetShown(formatter(text) ~= "")
	end

	function toast_proto:ResetTopIconText()
		self.IconText3:ResetText()
		self.IconText3Background:Hide()
	end

	function toast_proto:SetIconHighlightShown(...)
		self.IconHighlight:SetShown(...)
	end

	function toast_proto:CanShowIconHighlight()
		return not self.IconHighlight.isHidden
	end

	function toast_proto:SetLeavesShown(...)
		for i = 1, #self.Leaves do
			self.Leaves[i]:SetShown(...)
		end
	end

	function toast_proto:CanShowLeaves()
		return not self.Leaves.isHidden
	end

	function toast_proto:SetLeavesVertexColor(...)
		for i = 1, #self.Leaves do
			self.Leaves[i]:SetVertexColor(...)
		end
	end

	function toast_proto:SetDragonShown(...)
		self.Dragon:SetShown(...)
	end

	function toast_proto:CanShowDragon()
		return not self.Dragon.isHidden
	end

	function toast_proto:AddSlot(...)
		self.Slots:Add(...)
	end

	function toast_proto:ResetSlots()
		self.Slots:Reset()
	end

	function toast_proto:SetArrowsTextureByQuality(...)
		self.Arrows:SetTextureByQuality(...)
	end

	function toast_proto:ShowArrows()
		self.Arrows:Play()
	end

	function toast_proto:HideArrows()
		self.Arrows:Stop()
	end
end

local function toastAnimIn_OnFinished(self)
	local toast = self:GetParent()

	if toast._data.show_arrows then
		toast:ShowArrows()

		toast._data.show_arrows = false
	end
end

local function toastAnimOut_OnFinished(self)
	self:GetParent():Release()
end

local num = 0
local function constructToast()
	num = num + 1

	local toast = Mixin(CreateFrame("Button", "LSToast" .. num, UIParent), toast_proto)
	toast:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	toast:SetFlattensRenderLayers(true)
	toast:SetFrameStrata(C.db.profile.strata)
	toast:SetSize(224, 48)
	toast:Hide()
	toast:SetScript("OnShow", toast.OnShow)
	toast:SetScript("OnClick", toast.OnClick)
	toast:SetScript("OnEnter", toast.OnEnter)
	toast:SetScript("OnLeave", toast.OnLeave)

	local bg = toast:CreateTexture(nil, "BACKGROUND", nil, -8)
	bg:SetAllPoints()
	toast.Background = bg

	local border = addon.Border:Create(toast, "BACKGROUND", 1)
	toast.Border = border

	local title = toast:CreateFontString(nil, "ARTWORK")
	title:SetPoint("TOPLEFT", 50, -2)
	title:SetPoint("TOPRIGHT", -2, -2)
	title:SetHeight(14)
	toast.Title = title

	local text = addon.AnimatedText:Create(toast, "ARTWORK")
	text:SetPoint("BOTTOMLEFT", 50, 2)
	text:SetPoint("BOTTOMRIGHT", -2, 2)
	text:SetHeight(28)
	text:SetMaxLines(2)
	toast.Text = text

	local textBG = toast:CreateTexture(nil, "BACKGROUND", nil, 1)
	textBG:SetPoint("TOPLEFT", 50, -2)
	textBG:SetPoint("BOTTOMRIGHT", -2, 2)
	textBG:SetTexture("Interface\\AddOns\\ls_Toasts\\assets\\text-bg")
	textBG:SetTexCoord(1 / 256, 173 / 256, 1 / 64, 45 / 64)
	textBG:SetVertexColor(0, 0, 0)
	toast.TextBackground = textBG

	-- ! move to a separate file
	-- .Leaves
	do
		local leaves = {}
		toast.Leaves = leaves

		local leafTL = toast:CreateTexture(nil, "BACKGROUND", nil, 2)
		leafTL:SetTexture("Interface\\AddOns\\ls_Toasts\\assets\\toast-overlay-leaves")
		leafTL:SetTexCoord(1 / 512, 213 / 512, 1 / 128, 81 / 128)
		leafTL:SetSize(212 / 2, 80 / 2)
		leafTL:Hide()
		t_insert(leaves, leafTL)

		local leafTR = toast:CreateTexture(nil, "BACKGROUND", nil, 2)
		leafTR:SetTexture("Interface\\AddOns\\ls_Toasts\\assets\\toast-overlay-leaves")
		leafTR:SetTexCoord(213 / 512, 301 / 512, 1 / 128, 61 / 128)
		leafTR:SetSize(88 / 2, 60 / 2)
		leafTR:Hide()
		t_insert(leaves, leafTR)

		local leafBR = toast:CreateTexture(nil, "BACKGROUND", nil, 2)
		leafBR:SetTexture("Interface\\AddOns\\ls_Toasts\\assets\\toast-overlay-leaves")
		leafBR:SetTexCoord(301 / 512, 365 / 512, 1 / 128, 37 / 128)
		leafBR:SetSize(64 / 2, 36 / 2)
		leafBR:Hide()
		t_insert(leaves, leafBR)
	end

	local iconParent = CreateFrame("Frame", nil, toast)
	iconParent:SetFlattensRenderLayers(true)
	iconParent:SetFrameLevel(toast:GetFrameLevel() + 1)
	iconParent:SetPoint("TOPLEFT", 3, -3)
	iconParent:SetSize(42, 42)
	toast.IconParent = iconParent

	local icon = iconParent:CreateTexture(nil, "BACKGROUND", nil, 2)
	icon:SetPoint("TOPLEFT", 0, 0)
	icon:SetSize(42, 42)
	toast.Icon = icon

	local iconHL = iconParent:CreateTexture(nil, "BACKGROUND", nil, 3)
	iconHL:SetAllPoints()
	iconHL:Hide()
	toast.IconHighlight = iconHL

	local iconBorder = addon.Border:Create(iconParent, "BACKGROUND", 5)
	toast.IconBorder = iconBorder

	local dragon = iconParent:CreateTexture(nil, "BACKGROUND", nil, 6)
	dragon:SetPoint("TOPLEFT", toast, "TOPLEFT", -25, 16)
	dragon:SetSize(83, 83)
	dragon:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Gold-Dragon")
	dragon:SetDesaturated(true)
	dragon:SetVertexColor(1, 0.625, 0)
	dragon:Hide()
	toast.Dragon = dragon

	local iconText1 = addon.AnimatedText:Create(iconParent, "ARTWORK")
	iconText1:SetPoint("BOTTOMRIGHT", -1, 1)
	toast.IconText1 = iconText1

	local iconText1BG = iconParent:CreateTexture(nil, "BACKGROUND", nil, 4)
	iconText1BG:SetPoint("LEFT", 0, 0)
	iconText1BG:SetPoint("TOP", iconText1, "TOP", 0, 1)
	iconText1BG:SetPoint("BOTTOMRIGHT", 0, 0)
	iconText1BG:SetColorTexture(1, 1, 1, 1)
	iconText1BG:SetGradient("VERTICAL", {r = 0, g = 0, b = 0, a = 0.85}, {r = 0, g = 0, b = 0, a = 0})
	iconText1BG:Hide()
	toast.IconText1Background = iconText1BG

	local iconText2 = addon.AnimatedText:Create(iconParent, "ARTWORK")
	iconText2:SetPoint("BOTTOMRIGHT", iconText1, "TOPRIGHT", 0, 2)
	iconText2:SetAlpha(0)
	toast.IconText2 = iconText2

	-- .IconText2.Blink
	do
		local ag = toast:CreateAnimationGroup()
		ag:SetToFinalAlpha(true)
		iconText2.Blink = ag

		local anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(iconText2)
		anim:SetOrder(1)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
		anim:SetDuration(0)

		anim:SetTarget(iconText2)
		anim:SetOrder(2)
		anim:SetFromAlpha(0)
		anim:SetToAlpha(1)
		anim:SetDuration(0.2)

		anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(iconText2)
		anim:SetOrder(3)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
		anim:SetStartDelay(0.4)
		anim:SetDuration(0.4)
	end

	local iconText3 = addon.AnimatedText:Create(iconParent, "ARTWORK")
	iconText3:SetPoint("TOPLEFT", 1, -1)
	toast.IconText3 = iconText3

	local iconText3BG = iconParent:CreateTexture(nil, "BACKGROUND", nil, 4)
	iconText3BG:SetPoint("LEFT", 0, 0)
	iconText3BG:SetPoint("BOTTOM", iconText3, "BOTTOM", 0, -1)
	iconText3BG:SetPoint("TOPRIGHT", 0, 0)
	iconText3BG:SetColorTexture(1, 1, 1, 1)
	iconText3BG:SetGradient("VERTICAL", {r = 0, g = 0, b = 0, a = 0}, {r = 0, g = 0, b = 0, a = 0.85})
	iconText3BG:Hide()
	toast.IconText3Background = iconText3BG

	toast.Arrows = addon.Arrows:Create(iconParent)

	local glowParent = CreateFrame("Frame", nil, toast)
	glowParent:SetFlattensRenderLayers(true)
	glowParent:SetFrameLevel(toast:GetFrameLevel() + 2)
	glowParent:SetAllPoints()

	local glow = glowParent:CreateTexture(nil, "OVERLAY", nil, 2)
	glow:SetBlendMode("ADD")
	glow:SetAlpha(0)
	toast.Glow = glow

	local shine = glowParent:CreateTexture(nil, "OVERLAY", nil, 1)
	shine:SetBlendMode("ADD")
	shine:SetAlpha(0)
	toast.Shine = shine

	-- .AnimInFull, .AnimInReduced, .AnimOut
	do
		local ag = toast:CreateAnimationGroup()
		ag:SetScript("OnFinished", toastAnimIn_OnFinished)
		ag:SetToFinalAlpha(true)
		toast.AnimInFull = ag

		local anim = ag:CreateAnimation("Alpha")
		anim:SetOrder(1)
		anim:SetFromAlpha(0)
		anim:SetToAlpha(1)
		anim:SetDuration(0)
		ag.Anim1 = anim

		anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(glow)
		anim:SetOrder(2)
		anim:SetFromAlpha(0)
		anim:SetToAlpha(1)
		anim:SetDuration(0.2)
		ag.Anim2 = anim

		anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(glow)
		anim:SetOrder(3)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
		anim:SetDuration(0.5)
		ag.Anim3 = anim

		anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(shine)
		anim:SetOrder(2)
		anim:SetFromAlpha(0)
		anim:SetToAlpha(1)
		anim:SetDuration(0.2)
		ag.Anim4 = anim

		anim = ag:CreateAnimation("Translation")
		anim:SetTarget(shine)
		anim:SetOrder(3)
		anim:SetDuration(0.85)
		ag.Anim5 = anim

		anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(shine)
		anim:SetOrder(3)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
		anim:SetStartDelay(0.35)
		anim:SetDuration(0.5)
		ag.Anim6 = anim

		ag = toast:CreateAnimationGroup()
		ag:SetScript("OnFinished", toastAnimIn_OnFinished)
		ag:SetToFinalAlpha(true)
		toast.AnimInReduced = ag

		anim = ag:CreateAnimation("Alpha")
		anim:SetOrder(1)
		anim:SetFromAlpha(0)
		anim:SetToAlpha(1)
		anim:SetDuration(0.15)
		ag.Anim1 = anim

		ag = toast:CreateAnimationGroup()
		ag:SetScript("OnFinished", toastAnimOut_OnFinished)
		toast.AnimOut = ag

		anim = ag:CreateAnimation("Alpha")
		anim:SetOrder(1)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
		anim:SetDuration(1.2)
		ag.Anim1 = anim
	end

	toast.Slots = addon.Slots:Create(toast)

	toast._data = {
		init_show = true,
	}

	P:SetSkin(toast, C.db.profile.skin)

	t_insert(toasts, toast)

	P.CallbackHandler:Fire("ToastCreated", toast)

	return toast
end

function addon.Toasts:Find(toastEvent, dataType, dataValue)
	if dataType and dataValue then
		for _, queuedToasts in next, P:GetQueuedToasts() do
			for _, t in next, queuedToasts do
				if (not toastEvent or toastEvent == t._data.event) and (t._data[dataType] == dataValue) then
					return t, true
				end
			end
		end

		for _, activeToasts in next, P:GetActiveToasts() do
			for _, t in next, activeToasts do
				if (not toastEvent or toastEvent == t._data.event) and (t._data[dataType] == dataValue) then
					return t
				end
			end
		end
	end
end

function addon.Toasts:Get(toastEvent, dataType, dataValue)
	local toast, isQueued = addon.Toasts:Find(toastEvent, dataType, dataValue)
	local isNew

	if not toast then
		toast = t_remove(freeToasts, 1)
		if not toast then
			toast = constructToast()
		end

		isNew = true
	end

	return toast, isNew, isQueued
end

function addon.Toasts:GetAll()
	return toasts
end

-- ! rework all of these
function P:UpdateScale(anchorID)
	local scale = addon:GetAnchorConfigByID(anchorID).scale

	addon.Anchor:Get(anchorID):SetSize(224 * scale, 48 * scale)

	for _, toast in next, self:GetActiveToasts(anchorID) do
		toast:SetScale(scale)
	end

	for _, toast in next, self:GetQueuedToasts(anchorID) do
		toast:SetScale(scale)
	end
end

function P:UpdateFadeOutDelay(anchorID)
	local delay = addon:GetAnchorConfigByID(anchorID).fadeout_delay

	for _, toast in next, self:GetActiveToasts(anchorID) do
		toast.AnimOut.Anim1:SetStartDelay(delay)
	end

	for _, toast in next, self:GetQueuedToasts(anchorID) do
		toast.AnimOut.Anim1:SetStartDelay(delay)
	end
end

function P:UpdateStrata()
	local strata = C.db.profile.strata

	for _, toast in next, toasts do
		toast:SetFrameStrata(strata)
	end
end

function P:UpdateFont()
	local skin = self:GetSkin(C.db.profile.skin)
	local fontPath = LibStub("LibSharedMedia-3.0"):Fetch("font", C.db.profile.font.name)
	local fontSize = C.db.profile.font.size
	local fontSlug = C.db.profile.font.slug and ", SLUG" or ""

	for _, toast in next, toasts do
		-- .Title
		toast.Title:SetFont(fontPath, fontSize, skin.title.flags .. fontSlug)
		toast.Title:SetShadowOffset(skin.title.shadow and 1 or 0, skin.title.shadow and -1 or 0)

		-- .Text
		toast.Text:SetFont(fontPath, fontSize, skin.text.flags .. fontSlug)
		toast.Text:SetShadowOffset(skin.text.shadow and 1 or 0, skin.text.shadow and -1 or 0)

		-- .IconText1
		toast.IconText1:SetFont(fontPath, fontSize, skin.icon_text_1.flags .. fontSlug)
		toast.IconText1:SetShadowOffset(skin.icon_text_1.shadow and 1 or 0, skin.icon_text_1.shadow and -1 or 0)

		-- .IconText2
		toast.IconText2:SetFont(fontPath, fontSize, skin.icon_text_2.flags .. fontSlug)
		toast.IconText2:SetShadowOffset(skin.icon_text_2.shadow and 1 or 0, skin.icon_text_2.shadow and -1 or 0)

		-- .IconText3
		toast.IconText3:SetFont(fontPath, fontSize, skin.icon_text_3.flags .. fontSlug)
		toast.IconText3:SetShadowOffset(skin.icon_text_3.shadow and 1 or 0, skin.icon_text_3.shadow and -1 or 0)
	end
end

function P:UpdateSkin()
	local id = C.db.profile.skin

	for _, toast in next, toasts do
		self:SetSkin(toast, id)
	end
end
