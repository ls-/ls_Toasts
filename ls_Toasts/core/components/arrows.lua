local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L
addon.Arrows = {}

-- Lua
local _G = getfenv(0)

-- Mine
local ARROWS = {
	[1] = {delay = 0,	x = 0},
	[2] = {delay = 0.1,	x = -8},
	[3] = {delay = 0.2,	x = 16},
	[4] = {delay = 0.3,	x = 8},
	[5] = {delay = 0.4,	x = -16},
}

local arrows_proto = {}
do
	function arrows_proto:Play()
		self.AnimGroup:Play()
	end

	function arrows_proto:Stop()
		self.AnimGroup:Stop()

		-- jic
		for i = 1, 5 do
			self[i]:SetAlpha(0)
		end
	end

	function arrows_proto:SetTextureByQuality(quality)
		local kit = LOOTUPGRADEFRAME_QUALITY_TEXTURES[quality] or LOOTUPGRADEFRAME_QUALITY_TEXTURES[2]

		for i = 1, 5 do
			self[i]:SetAtlas(kit.arrow, true)
		end
	end
end

function addon.Arrows:Create(parent)
	local arrows = Mixin({}, arrows_proto)

	local ag = parent:CreateAnimationGroup()
	ag:SetToFinalAlpha(true)
	arrows.AnimGroup = ag

	for i = 1, 5 do
		local arrow = parent:CreateTexture(nil, "ARTWORK", "LootUpgradeFrame_ArrowTemplate")
		arrow:ClearAllPoints()
		arrow:SetPoint("CENTER", parent, "BOTTOM", ARROWS[i].x, 0)
		arrow:SetAlpha(0)
		arrows[i] = arrow

		local anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(arrow)
		anim:SetOrder(1)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
		anim:SetDuration(0)

		anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(arrow)
		anim:SetSmoothing("IN")
		anim:SetOrder(2)
		anim:SetFromAlpha(0)
		anim:SetToAlpha(1)
		anim:SetStartDelay(ARROWS[i].delay)
		anim:SetDuration(0.25)

		anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(arrow)
		anim:SetSmoothing("OUT")
		anim:SetOrder(2)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
		anim:SetStartDelay(ARROWS[i].delay + 0.3)
		anim:SetDuration(0.25)

		anim = ag:CreateAnimation("Translation")
		anim:SetTarget(arrow)
		anim:SetOrder(2)
		anim:SetOffset(0, 60)
		anim:SetStartDelay(ARROWS[i].delay)
		anim:SetDuration(0.5)

		anim = ag:CreateAnimation("Alpha")
		anim:SetTarget(arrow)
		anim:SetDuration(0)
		anim:SetOrder(3)
		anim:SetFromAlpha(1)
		anim:SetToAlpha(0)
	end

	return arrows
end
