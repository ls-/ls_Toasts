local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L
addon.Leaves = {}

-- Lua
local _G = getfenv(0)
local t_insert = _G.table.insert

-- Mine
local leaves_proto = {}
do
	function leaves_proto:SetShown(...)
		for i = 1, 3 do
			self[i]:SetShown(...)
		end
	end

	function leaves_proto:SetVertexColor(i, ...)
		self[i]:SetVertexColor(...)
	end

	do
		local points = {
			[1] = {p = "TOPLEFT", x = 3, y = 15},
			[2] = {p = "TOPRIGHT", x = 9, y = 10},
			[3] = {p = "BOTTOMRIGHT", x = -40, y = -10},
		}

		function leaves_proto:SetPoint(i, x, y)
			local point = points[i]
			self[i]:ClearAllPoints()
			self[i]:SetPoint(point.p, point.x + x, point.y + y)
		end
	end
end

function addon.Leaves:Create(parent)
	local leaves = Mixin({}, leaves_proto)

	local leafTL = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
	leafTL:SetTexture("Interface/AddOns/ls_Toasts/assets/ornament-topleft.png")
	leafTL:SetSize(214 / 2, 80 / 2)
	leafTL:Hide()
	t_insert(leaves, leafTL)

	local leafTR = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
	leafTR:SetTexture("Interface/AddOns/ls_Toasts/assets/ornament-topright.png")
	leafTR:SetSize(90 / 2, 64 / 2)
	leafTR:Hide()
	t_insert(leaves, leafTR)

	local leafBR = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
	leafBR:SetTexture("Interface/AddOns/ls_Toasts/assets/ornament-bottomright.png")
	leafBR:SetSize(64 / 2, 38 / 2)
	leafBR:Hide()
	t_insert(leaves, leafBR)

	return leaves
end
