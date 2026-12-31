local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L
addon.Dragon = {}

-- Lua
local _G = getfenv(0)
local t_insert = _G.table.insert

-- Mine
local dragon_proto = {}
do
	function dragon_proto:SetShown(...)
		for i = 1, 2 do
			self[i]:SetShown(...)
		end
	end

	function dragon_proto:SetVertexColor(...)
		for i = 1, 2 do
			self[i]:SetVertexColor(...)
		end
	end

	function dragon_proto:SetOffsetX(x)
		self[1]:SetPoint("TOPLEFT", -36 - x, 20)
	end
end

function addon.Dragon:Create(topParent, bottomParent)
	local dragon = Mixin({}, dragon_proto)

	local bottom = bottomParent:CreateTexture(nil, "BACKGROUND", nil, -3)
	bottom:SetTexture("Interface/AddOns/ls_Toasts/assets/dragon-bottom.png")
	bottom:SetSize(98, 86)
	bottom:Hide()
	t_insert(dragon, bottom)

	local top = topParent:CreateTexture(nil, "OVERLAY", nil, 1)
	top:SetTexture("Interface/AddOns/ls_Toasts/assets/dragon-top.png")
	top:SetSnapToPixelGrid(false)
	top:SetTexelSnappingBias(0)
	top:SetAllPoints(bottom)
	top:Hide()
	t_insert(dragon, top)

	return dragon
end
