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

	function leaves_proto:SetVertexColor(...)
		for i = 1, 3 do
			self[i]:SetVertexColor(...)
		end
	end
end

function addon.Leaves:Create(parent)
	local leaves = Mixin({}, leaves_proto)

	local leafTL = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
	leafTL:SetTexture("Interface\\AddOns\\ls_Toasts\\assets\\toast-overlay-leaves")
	leafTL:SetTexCoord(1 / 512, 213 / 512, 1 / 128, 81 / 128)
	leafTL:SetSize(212 / 2, 80 / 2)
	leafTL:Hide()
	t_insert(leaves, leafTL)

	local leafTR = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
	leafTR:SetTexture("Interface\\AddOns\\ls_Toasts\\assets\\toast-overlay-leaves")
	leafTR:SetTexCoord(213 / 512, 301 / 512, 1 / 128, 61 / 128)
	leafTR:SetSize(88 / 2, 60 / 2)
	leafTR:Hide()
	t_insert(leaves, leafTR)

	local leafBR = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
	leafBR:SetTexture("Interface\\AddOns\\ls_Toasts\\assets\\toast-overlay-leaves")
	leafBR:SetTexCoord(301 / 512, 365 / 512, 1 / 128, 37 / 128)
	leafBR:SetSize(64 / 2, 36 / 2)
	leafBR:Hide()
	t_insert(leaves, leafBR)

	return leaves
end
