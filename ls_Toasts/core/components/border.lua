local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L
addon.Border = {}

-- Lua
local _G = getfenv(0)
local next = _G.next
local type = _G.type
local unpack = _G.unpack

-- Mine
-- it's here to make sure that Blizz borders work with 0 offset as they should
local BLIZZ_OFFSET = 12

local sections = {"TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT", "TOP", "BOTTOM", "LEFT", "RIGHT"}
local objectToWidget = {}

local function onSizeChanged(self, w, h)
	local border = objectToWidget[self]
	local offset = border.offset

	local tile = (w + 2 * offset) / 16
	border.TOP:SetTexCoord(0.25, tile, 0.375, tile, 0.25, 0, 0.375, 0)
	border.BOTTOM:SetTexCoord(0.375, tile, 0.5, tile, 0.375, 0, 0.5, 0)

	tile = (h + 2 * offset) / 16
	border.LEFT:SetTexCoord(0, 0.125, 0, tile)
	border.RIGHT:SetTexCoord(0.125, 0.25, 0, tile)

	border.TOPLEFT:SetPoint("BOTTOMRIGHT", border.parent, "TOPLEFT", -offset, offset)
	border.TOPRIGHT:SetPoint("BOTTOMLEFT", border.parent, "TOPRIGHT", offset, offset)
	border.BOTTOMLEFT:SetPoint("TOPRIGHT", border.parent, "BOTTOMLEFT", -offset, -offset)
	border.BOTTOMRIGHT:SetPoint("TOPLEFT", border.parent, "BOTTOMRIGHT", offset, -offset)

	local size = border.size
	if size then
		border.TOPLEFT:SetSize(size, size)
		border.TOPRIGHT:SetSize(size, size)
		border.BOTTOMLEFT:SetSize(size, size)
		border.BOTTOMRIGHT:SetSize(size, size)

		border.TOP:SetHeight(size)
		border.BOTTOM:SetHeight(size)

		border.LEFT:SetWidth(size)
		border.RIGHT:SetWidth(size)
	end
end

local border_proto = {}

function border_proto:SetOffset(offset)
	offset = offset - BLIZZ_OFFSET
	self.offset = offset
	self.TOPLEFT:SetPoint("BOTTOMRIGHT", self.parent, "TOPLEFT", -offset, offset)
	self.TOPRIGHT:SetPoint("BOTTOMLEFT", self.parent, "TOPRIGHT", offset, offset)
	self.BOTTOMLEFT:SetPoint("TOPRIGHT", self.parent, "BOTTOMLEFT", -offset, -offset)
	self.BOTTOMRIGHT:SetPoint("TOPLEFT", self.parent, "BOTTOMRIGHT", offset, -offset)
end

function border_proto:SetTexture(texture)
	if type(texture) == "table" then
		for _, v in next, sections do
			self[v]:SetColorTexture(unpack(texture))
		end
	else
		for i, v in next, sections do
			if i > 4 then
				self[v]:SetTexture(texture, "REPEAT", "REPEAT")
			else
				self[v]:SetTexture(texture)
			end
		end
	end
end

function border_proto:SetSize(size)
	self.size = size
	onSizeChanged(self.parent, self.parent:GetWidth(), self.parent:GetHeight())
end

function border_proto:Hide()
	for _, v in next, sections do
		self[v]:Hide()
	end
end

function border_proto:Show()
	for _, v in next, sections do
		self[v]:Show()
	end
end

function border_proto:SetShown(isShown)
	for _, v in next, sections do
		self[v]:SetShown(isShown)
	end
end

function border_proto:GetVertexColor()
	return self.TOPLEFT:GetVertexColor()
end

function border_proto:SetVertexColor(r, g, b, a)
	for _, v in next, sections do
		self[v]:SetVertexColor(r, g, b, a)
	end
end

function border_proto:SetAlpha(a)
	for _, v in next, sections do
		self[v]:SetAlpha(a)
	end
end

function border_proto:GetDebugName()
	return self.parent:GetDebugName() .. "Border"
end

function addon.Border:Create(parent, drawLayer, drawSubLevel)
	local border = Mixin({parent = parent}, border_proto)

	for _, v in next, sections do
		border[v] = parent:CreateTexture(nil, drawLayer or "OVERLAY", nil, drawSubLevel or 1)
	end

	border.TOPLEFT:SetTexCoord(0.5, 0.625, 0, 1)
	border.TOPRIGHT:SetTexCoord(0.625, 0.75, 0, 1)
	border.BOTTOMLEFT:SetTexCoord(0.75, 0.875, 0, 1)
	border.BOTTOMRIGHT:SetTexCoord(0.875, 1, 0, 1)

	border.TOP:SetPoint("TOPLEFT", border.TOPLEFT, "TOPRIGHT", 0, 0)
	border.TOP:SetPoint("TOPRIGHT", border.TOPRIGHT, "TOPLEFT", 0, 0)

	border.BOTTOM:SetPoint("BOTTOMLEFT", border.BOTTOMLEFT, "BOTTOMRIGHT", 0, 0)
	border.BOTTOM:SetPoint("BOTTOMRIGHT", border.BOTTOMRIGHT, "BOTTOMLEFT", 0, 0)

	border.LEFT:SetPoint("TOPLEFT", border.TOPLEFT, "BOTTOMLEFT", 0, 0)
	border.LEFT:SetPoint("BOTTOMLEFT", border.BOTTOMLEFT, "TOPLEFT", 0, 0)

	border.RIGHT:SetPoint("TOPRIGHT", border.TOPRIGHT, "BOTTOMRIGHT", 0, 0)
	border.RIGHT:SetPoint("BOTTOMRIGHT", border.BOTTOMRIGHT, "TOPRIGHT", 0, 0)

	parent:HookScript("OnSizeChanged", onSizeChanged)
	objectToWidget[parent] = border

	border:SetOffset(-8)
	border:SetSize(16)

	return border
end
