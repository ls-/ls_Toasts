local _, addon = ...
local E, P, C, D, L = addon.E, addon.P, addon.C, addon.D, addon.L
addon.Skin = {}

-- Lua
local _G = getfenv(0)
local error = _G.error
local next = _G.next
local s_format = _G.string.format
local t_insert = _G.table.insert
local t_sort = _G.table.sort
local t_wipe = _G.table.wipe
local type = _G.type
local unpack = _G.unpack

-- Mine
local skins = {}
local skinList = {}
local handleOnLogin = {}

function addon.Skin:Register(id, data)
	if type(id) ~= "string" then
		error(s_format("Invalid argument #1 to 'addon.Skin:Register' method, expected a string, got a '%s'", type(id)), 2)
		return
	elseif skins[id] then
		error(s_format("Invalid argument #1 to 'addon.Skin:Register' method, '%s' id is already taken", id), 2)
		return
	elseif type(data) ~= "table" then
		error(s_format("Invalid argument #2 to 'addon.Skin:Register' method, expected a table, got a '%s'", type(data)), 2)
		return
	elseif type(data.name) ~= "string" then
		error(s_format("Invalid skin name, expected a string, got a '%s'", type(data.name)), 2)
		return
	end

	local template = data.template or "default"
	if id ~= "default" then
		if skins[template] then
			P:UpdateTable(skins[template], data)
		else
			error(s_format("Invalid template reference, skin '%s' doesn't exist", template), 2)

			return
		end
	end

	data.id = id

	skins[id] = data
	skinList[id] = data.name

	if IsLoggedIn() then
		addon.Fonts:Create(id, data)
	else
		handleOnLogin[id] = true
	end
end

function addon.Skin:RegisterAllCustom()
	for id, data in next, C.db.profile.skins do
		addon.Skin:Register(id, data)
	end
end

function addon.Skin:DiffAllCustom()
	for _, data in next, C.db.profile.skins do
		addon:DiffTable(data, skins.default)
	end
end

function addon.Skin:ProcessOnLogin()
	for id in next, handleOnLogin do
		addon.Fonts:Create(id, skins[id])
	end

	t_wipe(handleOnLogin)
end

function addon.Skin:DeleteCustom(id)
	if C.db.profile.skins[id] then
		skins[id] = nil
		skinList[id] = nil
		C.db.profile.skins[id] = nil

		addon.Anchor:CheckSkins(id)
	end
end

function addon.Skin:GetName(id)
	return skinList[id]
end

do
	local t = {}

	function addon.Skin:GetList(ignoredID)
		t_wipe(t)

		for id in next, skinList do
			if not ignoredID or id ~= ignoredID then
				if C.db.profile.skins[id] then
					t[id] = skins[id].name
				else
					t[id] = CONTEXT_FEEDBACK_COLOR:WrapTextInColorCode(skins[id].name)
				end
			end
		end

		return t
	end
end

do
	local t = {}

	local function sorter(a, b)
		local isADefault, isBDefault = C.db.profile.skins[a] and 1 or 0, C.db.profile.skins[b] and 1 or 0
		if isADefault ~= isBDefault then
			return isADefault < isBDefault
		else
			return skins[a].name < skins[b].name
		end
	end

	function addon.Skin:GetOrder(ignoredID)
		t_wipe(t)

		for id in next, skinList do
			if not ignoredID or id ~= ignoredID then
				t_insert(t, id)
			end
		end

		t_sort(t, sorter)

		return t
	end
end

function addon.Skin:GetData(id)
	return skins[id] or skins["default"]
end

function addon.Skin:GetDataCopy(id)
	return addon:CopyTable(skins[id] or skins["default"])
end

function addon.Skin:Apply(toast, skin)
	-- .Border
	local border = toast.Border
	border:SetTexture(LibStub("LibSharedMedia-3.0"):Fetch("border", skin.border.asset))
	border:SetSize(skin.border.size)
	border:SetOffset(skin.border.offset)
	border:SetVertexColor(unpack(skin.border.color))

	-- .Background
	toast:SetBackgroundTexture(skin.bg.default.asset, skin.bg.default.tile_h, skin.bg.default.tile_v)
	toast:SetBackgroundColor(unpack(skin.bg.default.color))

	-- .Title
	local title = toast.Title
	title:SetFontObject(addon.Fonts:GetTitleFont(skin.id))
	title:SetTextColor(unpack(skin.title.color))
	title:SetJustifyH(skin.title.alignment_h)

	toast:SetTitleBackgroundTexture(skin.title_bg.asset, skin.title_bg.tile_h, skin.title_bg.tile_v)
	toast:SetTitleBackgroundColor(unpack(skin.title_bg.color))

	-- .Text
	local text = toast.Text
	text:SetFontObject(addon.Fonts:GetTextFont(skin.id))
	text:SetTextColor(unpack(skin.text.color))
	text:SetJustifyH(skin.text.alignment_h)

	-- .TextBackground
	toast:SetTextBackgroundTexture(skin.text_bg.asset, skin.text_bg.tile_h, skin.text_bg.tile_v)
	toast:SetTextBackgroundColor(unpack(skin.text_bg.color))

	-- .Leaves
	toast:SetLeavesColor(unpack(skin.border.color))

	for i = 1, #toast.Leaves do
		toast:SetLeafPoint(i, skin.leaves[i].point.x, skin.leaves[i].point.y)
		toast:SetLeafColor(i, skin.leaves[i].color[1], skin.leaves[i].color[2], skin.leaves[i].color[3], skin.leaves[i].color[4])
	end

	toast.Leaves.isEnabled = skin.leaves.enabled

	-- .Dragon
	local dragon = toast.Dragon
	dragon:SetOffsetX(skin.dragon.offset_x)
	dragon:SetVertexColor(unpack(skin.dragon.color))
	dragon.isEnabled = skin.dragon.enabled

	-- .Icon
	toast.Icon:SetTexCoord(unpack(skin.icon.tex_coords))

	-- .IconBorder
	local iconBorder = toast.IconBorder
	iconBorder:SetTexture(LibStub("LibSharedMedia-3.0"):Fetch("border", skin.icon_border.asset))
	iconBorder:SetVertexColor(unpack(skin.icon_border.color))
	iconBorder:SetSize(skin.icon_border.size)
	iconBorder:SetOffset(skin.icon_border.offset)

	-- .IconText1
	local iconText1 = toast.IconText1
	iconText1:SetFontObject(addon.Fonts:GetIconFont(skin.id))
	iconText1:SetTextColor(unpack(skin.icon_text.color))

	-- .IconText2
	local iconText2 = toast.IconText2
	iconText2:SetFontObject(addon.Fonts:GetIconFont(skin.id))
	iconText2:SetTextColor(unpack(skin.icon_text.color))

	-- .IconText3
	local iconText3 = toast.IconText3
	iconText3:SetFontObject(addon.Fonts:GetIconFont(skin.id))
	iconText3:SetTextColor(unpack(skin.icon_text.color))

	-- .Slots
	local slots = toast.Slots
	slots:SetBorderTexture(LibStub("LibSharedMedia-3.0"):Fetch("border", skin.slots_border.asset))
	slots:SetBorderSize(skin.slots_border.size)
	slots:SetBorderOffset(skin.slots_border.offset)
	slots:SetBorderVertexColor(unpack(skin.slots_border.color))
	slots:SetPoint(skin.slots.point.p, skin.slots.point.x, skin.slots.point.y)
	slots:SetSpacing(skin.slots.spacing)
end

function addon.Skin:Set(toast, id)
	local skin = skins[id] or skins["default"]

	self:Apply(toast, skin)

	P.CallbackHandler:Fire("SkinSet", toast, id)
end

function addon.Skin:Reset(toast, id)
	local skin = skins[id] or skins["default"]

	-- .Border
	toast.Border:SetVertexColor(unpack(skin.border.color))

	-- .Background
	toast:SetBackgroundColor(unpack(skin.bg.default.color))

	-- .Title
	toast.Title:SetTextColor(unpack(skin.title.color))

	-- .Text
	toast.Text:SetTextColor(unpack(skin.text.color))

	-- .Leaves
	for i = 1, #toast.Leaves do
		toast:SetLeafColor(i, skin.leaves[i].color[1], skin.leaves[i].color[2], skin.leaves[i].color[3], skin.leaves[i].color[4])
	end

	-- .Dragon
	toast:SetDragonColor(unpack(skin.dragon.color))

	-- .Icon
	toast.Icon:SetTexCoord(unpack(skin.icon.tex_coords))

	-- .IconBorder
	toast.IconBorder:SetVertexColor(unpack(skin.icon_border.color))

	-- .IconText1
	toast.IconText1:SetTextColor(unpack(skin.icon_text.color))

	-- .IconText2
	toast.IconText2:SetTextColor(unpack(skin.icon_text.color))

	-- .IconText3
	toast.IconText3:SetTextColor(unpack(skin.icon_text.color))

	P.CallbackHandler:Fire("SkinReset", toast, id)
end
