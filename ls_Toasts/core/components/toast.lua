local _, addon = ...
local E, P, C, D, L = addon.E, addon.P, addon.C, addon.D, addon.L
addon.Toast = {}

-- Lua
local _G = getfenv(0)
local next = _G.next
local pairs = _G.pairs
local t_wipe = _G.table.wipe

-- Mine
local toast_proto = {}
do
	function toast_proto:OnShow()
		if self.data.init_show then
			if self.data.sound_file then
				PlaySound(self.data.sound_file)
			end

			self:FadeIn(self.data.vfx)
			self:FadeOut()

			self.data.init_show = false
		end
	end

	function toast_proto:OnClick(button)
		if button == "RightButton" then
			self:GetAnchor():DequeueToast(self, true)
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

	function toast_proto:Spawn(isDND)
		self:GetAnchor():QueueToast(self, isDND)

		P.CallbackHandler:Fire("ToastSpawned", self)
	end

	function toast_proto:Release()
		self:GetAnchor():DequeueToast(self)
	end

	function toast_proto:SetBackgroundTexture(texture, hTile, vTile)
		-- yes, it's needed
		self.Background:SetTexture(0)
		self.Background:SetTexture(texture, hTile and "REPEAT" or "CLAMP", vTile and "REPEAT" or "CLAMP")
		self.Background:SetHorizTile(hTile)
		self.Background:SetVertTile(vTile)
		self.Background:ResetTexCoord()
	end

	function toast_proto:SetBackgroundColor(...)
		self.Background:SetVertexColor(...)
	end

	function toast_proto:SetBorderColor(...)
		self.Border:SetVertexColor(...)
	end

	function toast_proto:SetTitle(...)
		self.Title:SetText(...)
	end

	function toast_proto:SetFormattedTitle(...)
		self.Title:SetFormattedText(...)
	end

	function toast_proto:SetTitleBackgroundColor(...)
		self.TitleBackground:SetVertexColor(...)
	end

	function toast_proto:SetTitleBackgroundTexture(texture, hTile, vTile)
		-- yes, it's needed
		self.TitleBackground:SetTexture(0)
		self.TitleBackground:SetTexture(texture, hTile and "REPEAT" or "CLAMP", vTile and "REPEAT" or "CLAMP")
		self.TitleBackground:SetHorizTile(hTile)
		self.TitleBackground:SetVertTile(vTile)
		self.TitleBackground:ResetTexCoord()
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

		function toast_proto:SetTextBackgroundColor(...)
		self.TextBackground:SetVertexColor(...)
	end

	function toast_proto:SetTextBackgroundTexture(texture, hTile, vTile)
		-- yes, it's needed
		self.TextBackground:SetTexture(0)
		self.TextBackground:SetTexture(texture, hTile and "REPEAT" or "CLAMP", vTile and "REPEAT" or "CLAMP")
		self.TextBackground:SetHorizTile(hTile)
		self.TextBackground:SetVertTile(vTile)
		self.TextBackground:ResetTexCoord()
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

	function toast_proto:SetLeavesShown(...)
		self.Leaves:SetShown(...)
	end

	function toast_proto:CanShowLeaves()
		return self.Leaves.isEnabled
	end

	function toast_proto:SetLeafColor(...)
		self.Leaves:SetVertexColor(...)
	end

	function toast_proto:SetLeavesColor(...)
		for i = 1, #self.Leaves do
			self:SetLeafColor(i, ...)
		end
	end

	function toast_proto:SetLeafPoint(...)
		self.Leaves:SetPoint(...)
	end

	function toast_proto:SetDragonShown(...)
		self.Dragon:SetShown(...)
	end

	function toast_proto:SetDragonColor(...)
		self.Dragon:SetVertexColor(...)
	end

	function toast_proto:CanShowDragon()
		return self.Dragon.isEnabled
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

	function toast_proto:SetFadeOutDelay(...)
		self.AnimOut.Anim1:SetStartDelay(...)
	end
end

local function toastAnimIn_OnFinished(self)
	local toast = self:GetParent()
	if toast.data.show_arrows then
		toast:ShowArrows()

		toast.data.show_arrows = false
	end
end

local function toastAnimOut_OnFinished(self)
	local toast = self:GetParent()
	toast:GetAnchor():DequeueToast(toast)
end

-- a copy of PixelUtil.SetRoundLayoutToNearestPixelRecursively with SetTexelSnappingBias
local function setRoundLayoutToNearestPixelRecursively(frame)
	frame:SetRoundLayoutToNearestPixel(true)

	for _, region in next, {frame:GetRegions()} do
		region:SetRoundLayoutToNearestPixel(true)

		if region.SetTexelSnappingBias then
			region:SetTexelSnappingBias(0)
		end
	end

	for _, child in next, {frame:GetChildren()} do
		setRoundLayoutToNearestPixelRecursively(child)
	end
end

local anchorFuncCache = {}

local num = 0
local function constructBaseToast()
	num = num + 1

	local toast = Mixin(CreateFrame("Button", "LSToast" .. num, UIParent), toast_proto)
	toast:SetFlattensRenderLayers(true)
	toast:SetSize(224, 48)
	toast:Hide()

	local bg = toast:CreateTexture(nil, "BACKGROUND", nil, -2)
	bg:SetAllPoints()
	toast.Background = bg

	local border = addon.Border:Create(toast, "BACKGROUND", 1)
	toast.Border = border

	local title = toast:CreateFontString(nil, "ARTWORK")
	title:SetPoint("TOPLEFT", 50, -2)
	title:SetPoint("TOPRIGHT", -2, -2)
	title:SetHeight(14)
	title:SetJustifyH("CENTER")
	title:SetJustifyV("MIDDLE")
	title:SetWordWrap(false)
	toast.Title = title

	-- 172, 14
	local titleBG = toast:CreateTexture(nil, "BACKGROUND", nil, 0)
	titleBG:SetPoint("TOPLEFT", 48, 0)
	titleBG:SetPoint("TOPRIGHT", 0, 0)
	titleBG:SetHeight(17)
	toast.TitleBackground = titleBG

	local text = addon.AnimatedText:Create(toast, "ARTWORK")
	text:SetPoint("BOTTOMLEFT", 50, 2)
	text:SetPoint("BOTTOMRIGHT", -2, 2)
	text:SetHeight(28)
	text:SetMaxLines(2)
	text:SetJustifyH("CENTER")
	text:SetJustifyV("MIDDLE")
	text:SetWordWrap(true)
	toast.Text = text

	-- 172, 28
	local textBG = toast:CreateTexture(nil, "BACKGROUND", nil, 0)
	textBG:SetPoint("BOTTOMLEFT", 48, 0)
	textBG:SetPoint("BOTTOMRIGHT", 0, 0)
	textBG:SetHeight(31)
	-- textBG:SetTexture("Interface/AddOns/ls_Toasts/assets/text-bg")
	-- textBG:SetTexCoord(1 / 256, 173 / 256, 1 / 64, 45 / 64)
	-- textBG:SetVertexColor(0, 0, 0)
	toast.TextBackground = textBG

	toast.Leaves = addon.Leaves:Create(toast)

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

	local iconBorder = addon.Border:Create(iconParent, "BACKGROUND", 5)
	toast.IconBorder = iconBorder

	toast.Dragon = addon.Dragon:Create(iconParent, toast)

	local iconText1 = addon.AnimatedText:Create(iconParent, "ARTWORK")
	iconText1:SetPoint("BOTTOMRIGHT", -1, 1)
	iconText1:SetJustifyH("RIGHT")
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
	iconText2:SetJustifyH("RIGHT")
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
	iconText3:SetJustifyH("LEFT")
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
	glow:SetPoint("CENTER", toast, "CENTER", 0, 0)
	glow:SetTexture("Interface/AchievementFrame/UI-Achievement-Alert-Glow")
	glow:SetTexCoord(5 / 512, 395 / 512, 5 / 256, 167 / 256)
	glow:SetSize(318, 152)
	glow:SetBlendMode("ADD")
	glow:SetAlpha(0)
	toast.Glow = glow

	local shine = glowParent:CreateTexture(nil, "OVERLAY", nil, 1)
	shine:SetSize(66, 52)
	shine:SetPoint("BOTTOMLEFT", toast, "BOTTOMLEFT", 0, -2)
	shine:SetTexture("Interface/AchievementFrame/UI-Achievement-Alert-Glow")
	shine:SetTexCoord(403 / 512, 465 / 512, 14 / 256, 62 / 256)
	shine:SetBlendMode("ADD")
	shine:SetAlpha(0)
	toast.Shine = shine

	-- .AnimInFull, .AnimInReduced, .AnimOut
	do
		local ag = toast:CreateAnimationGroup()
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
		anim:SetOffset(158, 0) -- 224 (toast width) - 66 (shine width)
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
		ag:SetToFinalAlpha(true)
		toast.AnimInReduced = ag

		anim = ag:CreateAnimation("Alpha")
		anim:SetOrder(1)
		anim:SetFromAlpha(0)
		anim:SetToAlpha(1)
		anim:SetDuration(0.15)
		ag.Anim1 = anim

		ag = toast:CreateAnimationGroup()
		toast.AnimOut = ag

		anim = ag:CreateAnimation("Alpha")
		anim:SetOrder(1)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
		anim:SetDuration(1.2)
		ag.Anim1 = anim
	end

	toast.Slots = addon.Slots:Create(toast)

	setRoundLayoutToNearestPixelRecursively(toast)

	return toast
end

local function constructToast(anchor)
	local toast = constructBaseToast()
	toast:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	toast:SetScript("OnShow", toast.OnShow)
	toast:SetScript("OnClick", toast.OnClick)
	toast:SetScript("OnEnter", toast.OnEnter)
	toast:SetScript("OnLeave", toast.OnLeave)

	toast.AnimInFull:SetScript("OnFinished", toastAnimIn_OnFinished)
	toast.AnimInReduced:SetScript("OnFinished", toastAnimIn_OnFinished)
	toast.AnimOut:SetScript("OnFinished", toastAnimOut_OnFinished)

	toast.data = {
		init_show = true,
	}

	if not anchorFuncCache[anchor] then
		anchorFuncCache[anchor] = function()
			return anchor
		end
	end

	toast.GetAnchor = anchorFuncCache[anchor]

	P.CallbackHandler:Fire("ToastCreated", toast)

	return toast
end

local function recycleToast(toast)
	toast:ClearAllPoints()
	toast:Hide()
	toast:SetScript("OnClick", toast.OnClick)
	toast:SetScript("OnEnter", toast.OnEnter)

	toast:HideArrows()
	toast:StopFadeIn()
	toast:StopFadeOut()
	toast:SetLeavesShown(false)
	toast:SetDragonShown(false)
	toast:SetIconOffset(0, 0)
	toast:SetIconSize(42, 42)
	toast:SetIconBorderShown(true)
	toast:ResetBottomIconText()
	toast:ResetMiddleIconText()
	toast:ResetTopIconText()
	toast:ResetText()
	toast:SetTitle("")
	toast:ResetSlots()

	t_wipe(toast.data)

	toast.data.init_show = true

	P.CallbackHandler:Fire("ToastRecycled", toast)
end

--[[
toast's lifecycle:
- constructToast
- toast:Spawn
- anchor:QueueToast
- anchor:RefreshQueue
- anchor:DequeueToast
- anchor:ReleaseToast
- recycleToast
]]

local toast_pool_proto = {}
do
	function toast_pool_proto:EnumerateInactive()
		return pairs(self.inactiveObjects)
	end
end

function addon.Toast:CreatePool(anchor)
	local pool = Mixin(CreateUnsecuredObjectPool(
			function()
				return constructToast(anchor)
			end,
			function(_, toast, isNew)
				if isNew then return end

				recycleToast(toast)
			end
		),
		toast_pool_proto
	)

	return pool
end

function addon.Toast:GetDummy()
	return constructBaseToast()
end

function addon.Toast:Find(toastEvent, dataType, dataValue)
	if dataType and dataValue then
		for _, anchor in next, addon.Anchor:GetActive() do
			local toast, isQueued = anchor:FindToast(toastEvent, dataType, dataValue)
			if toast then
				return toast, isQueued
			end
		end
	end
end

function addon.Toast:Get(toastType, toastEvent, dataType, dataValue)
	local toast, isQueued = addon.Toast:Find(toastEvent, dataType, dataValue)
	local isNew = false

	if not toast then
		local anchorID = addon:GetAnchorIDForType(toastType)
		local anchor = addon.Anchor:Get(anchorID)
		toast = anchor:AcquireToast()

		isNew = true
	end

	return toast, isNew, isQueued
end
