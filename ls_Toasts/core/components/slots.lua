local _, addon = ...
local E, C, D, L = addon.E, addon.C, addon.D, addon.L
addon.Slots = {}

-- Lua
local _G = getfenv(0)
local t_wipe = _G.table.wipe

-- Mine
local MAX_SLOTS = 5

local slots_proto = {}
do
	function slots_proto:Add(type, texture, count, link)
		self.used = self.used + 1

		local slot = self[self.used]
		if slot then
			slot.Icon:SetTexture(texture)

			slot.data.type = type
			slot.data.texture = texture
			slot.data.count = count
			slot.data.link = link

			slot:Show()
		end
	end

	function slots_proto:Reset()
		for i = 1, self.used do
			self[i]:Hide()

			t_wipe(self[i].data)
		end

		self.used = 0
	end

	function slots_proto:SetIconTexCoord(...)
		for i = 1, MAX_SLOTS do
			self[i].Icon:SetTexCoord(...)
		end
	end

	function slots_proto:SetBorderTexture(...)
		for i = 1, MAX_SLOTS do
			self[i].Border:SetTexture(...)
		end
	end

	function slots_proto:SetBorderVertexColor(...)
		for i = 1, MAX_SLOTS do
			self[i].Border:SetVertexColor(...)
		end
	end

	function slots_proto:SetBorderSize(...)
		for i = 1, MAX_SLOTS do
			self[i].Border:SetSize(...)
		end
	end

	function slots_proto:SetBorderOffset(...)
		for i = 1, MAX_SLOTS do
			self[i].Border:SetOffset(...)
		end
	end
end

local slot_proto = {}
do

	local CURRENCY_TEMPLATE = "%s |T%s:0:0:0:0:64:64:4:60:4:60|t"

	function slot_proto:OnEnter()
		self:GetParent().AnimOut:Stop()
		self:GetParent():SetAlpha(1)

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

		if self.data.type == "item" then
			addon.Tooltip:ShowHyperlink(self.data.link)
		elseif self.data.type == "xp" then
			addon.Tooltip:ShowCommonReceivedTooltip(_G.PVP_REWARD_XP_FORMAT:format(self.data.count))
		elseif self.data.type == "money" then
			addon.Tooltip:ShowCommonReceivedTooltip(GetMoneyString(self.data.count, true))
		elseif self.data.type == "currency" then
			addon.Tooltip:ShowCommonReceivedTooltip(CURRENCY_TEMPLATE:format(FormatLargeNumber(self.data.count), self.data.texture))
		end
	end

	function slot_proto:OnLeave()
		self:GetParent().AnimOut:Play()

		GameTooltip:Hide()
	end
end

function addon.Slots:Create(parent)
	local slots = Mixin({used = 0}, slots_proto)

	for i = 1, MAX_SLOTS do
		local slot = Mixin(CreateFrame("Frame", nil, parent), slot_proto)
		slot:SetFlattensRenderLayers(true)
		slot:SetFrameLevel(parent:GetFrameLevel() + 3)
		slot:SetSize(18, 18)
		slot:Hide()
		slot:SetScript("OnEnter", slot.OnEnter)
		slot:SetScript("OnLeave", slot.OnLeave)
		slots[i] = slot

		local slotIcon = slot:CreateTexture(nil, "BACKGROUND", nil, 1)
		slotIcon:SetAllPoints()
		slot.Icon = slotIcon

		local slotBorder = addon.Border:Create(slot, "BACKGROUND", 2)
		slot.Border = slotBorder

		if i == 1 then
			slot:SetPoint("TOPRIGHT", -4, 9)
		else
			slot:SetPoint("RIGHT", slots[i - 1], "LEFT", -4 , 0)
		end

		slot.data = {}
	end

	return slots
end
