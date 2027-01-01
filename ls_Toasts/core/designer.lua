local _, addon = ...
local E, P, C, D, L = addon.E, addon.P, addon.C, addon.D, addon.L
addon.SkinDesigner = {}

-- Lua
local _G = getfenv(0)
local t_insert = _G.table.insert
local t_wipe = _G.table.wipe
local unpack = _G.unpack
local m_round = _G.math.round

-- Mine
local STRATAS = {
	BACKGROUND = "BACKGROUND",
	LOW = "LOW",
	MEDIUM = "MEDIUM",
	HIGH = "HIGH",
	DIALOG = "DIALOG",
}

local STRATAS_SORTING ={"BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG"}

local H_ALIGNMENTS = {
	LEFT = _G.HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_ICON_DIRECTION_LEFT,
	CENTER = L["CENTER"],
	RIGHT = _G.HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_ICON_DIRECTION_RIGHT,
}

local H_ALIGNMENTS_SORTING = {"LEFT", "CENTER", "RIGHT"}

local function isValidAsset(v)
	return v == "" or v == 0 or C_UIFileAsset.IsKnownFile(v)
end

local currentID = "default"
local wip = {}

local function loadSkin(id, data)
	addon:CopyTable(data, t_wipe(wip))

	currentID = id

	wip.id = "wip"
end

local function isDefaultSkin()
	return not C.db.profile.skins[currentID]
end

local showNewPopup
do
	local name = ""
	local id = nil

	local popup = CreateFrame("Frame", nil, UIParent)
	popup:Hide()
	popup:SetPoint("CENTER", UIParent, "CENTER")
	popup:SetSize(384, 128)
	popup:EnableMouse(true)
	popup:SetFrameStrata("TOOLTIP")
	popup:SetFixedFrameStrata(true)
	popup:SetFrameLevel(100)
	popup:SetFixedFrameLevel(true)
	popup:EnableKeyboard(true)

	local border = CreateFrame("Frame", nil, popup, "DialogBorderTranslucentTemplate")
	border:SetAllPoints(popup)

	local label = popup:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	label:SetHeight(16)
	label:SetPoint("TOP", 0, -14)
	label:SetText("Enter a Skin Name.")
	label:SetJustifyH("CENTER")

	local editBox = CreateFrame("EditBox", nil, popup, "InputBoxTemplate")
	editBox:SetHeight(32)
	editBox:SetPoint("TOP", label, "BOTTOM", 0, -4)
	editBox:SetPoint("LEFT", 22, 0)
	editBox:SetPoint("RIGHT", -16, 0)
	editBox:EnableKeyboard(true)
	editBox:SetScript("OnTextChanged", function(self, isUserInput)
		if isUserInput then
			name = self:GetText():gsub("%s+", " ")
			self:SetText(name)

			id = name:lower():gsub("[^%w%s-]", ""):trim():gsub("%s+", "-")

			popup.NewButton:SetEnabled(not (#id == 0 or C.db.profile.skins[id]))
		end
	end)
	editBox:SetScript("OnEscapePressed", function()
		popup:Hide()
	end)
	editBox:SetScript("OnEnterPressed", function()
		popup.NewButton:Click()
	end)

	local button = CreateFrame("Button", nil, popup, "UIPanelButtonNoTooltipTemplate")
	button:SetText(_G.NEW)
	button:SetSize(90, 22)
	button:SetPoint("BOTTOMRIGHT", popup, "BOTTOM", -2, 16)
	button:Disable()
	button:SetScript("OnClick", function()
		local data = addon.Skin:GetDataCopy(currentID)
		data.name = name:trim()
		data.template = "default" -- it's safer this way

		C.db.profile.skins[id] = data

		addon.Skin:Register(id, data)

		loadSkin(id, data)

		addon.SkinDesigner:UpdatePreview()

		popup:Hide()

		LibStub("AceConfigDialog-3.0"):SelectGroup("ls_Toasts", "designer")
	end)
	popup.NewButton = button

	button = CreateFrame("Button", nil, popup, "UIPanelButtonNoTooltipTemplate")
	button:SetText(_G.CLOSE)
	button:SetSize(90, 22)
	button:SetPoint("BOTTOMLEFT", popup, "BOTTOM", 2, 16)
	button:SetScript("OnClick", function()
		popup:Hide()
	end)
	popup.CloseButton = button

	popup:SetScript("OnHide", function()
		name = ""
		id = nil

		popup.NewButton:Disable()
	end)
	popup:SetScript("OnShow", function()
		editBox:SetText(addon.Skin:GetName(currentID) .. " Copy")
		editBox:SetFocus()
	end)

	function showNewPopup()
		popup:Show()
	end
end

-- these might need widgetSubName if I ever decide to add alt bgs
local function saveChanges(widgetName)
	addon:UpdateTable(wip[widgetName], C.db.profile.skins[currentID][widgetName])
end

local function copyFrom(skinID, widgetName)
	local data = addon.Skin:GetData(skinID)

	addon:UpdateTable(data[widgetName], wip[widgetName])
	addon:UpdateTable(wip[widgetName], C.db.profile.skins[currentID][widgetName])
end

function addon.SkinDesigner:GetOptionsTable(order)
	-- just load the default skin, it's simpler this way
	loadSkin(currentID, addon.Skin:GetData(currentID))

	-- and cache the fonts
	addon.Fonts:Create("wip", wip)

	local optionsTable = {
		order = order,
		type = "group",
		name = _G.APPEARANCE_LABEL,
		childGroups = "tab",
		args = {
			strata = {
				order = 1,
				type = "select",
				name = L["STRATA"],
				values = STRATAS,
				sorting = STRATAS_SORTING,
				get = function()
					return C.db.profile.strata
				end,
				set = function(_, value)
					C.db.profile.strata = value

					addon.Anchor:RefreshStrata()
				end,
			},
			slug = {
				order = 2,
				type = "toggle",
				name = "Slug",
				desc = L["SLUG_DESC"],
				get = function()
					return C.db.profile.font.slug
				end,
				set = function(_, value)
					C.db.profile.font.slug = value

					addon.Fonts:UpdateAll("wip", wip)
					addon.Fonts:UpdateAll(currentID)

					addon.SkinDesigner:UpdatePreview()
				end,
			},
			spacer_1 = {
				order = 10,
				type = "description",
				name = " ",
			},
			colors = {
				order = 11,
				type = "group",
				inline = true,
				name = L["USE_RARITY_COLORS"],
				get = function(info)
					return C.db.profile.colors[info[#info]]
				end,
				set = function(info, value)
					C.db.profile.colors[info[#info]] = value

					addon.SkinDesigner:UpdatePreview()
				end,
				args = {
					threshold = {
						order = 1,
						type = "select",
						name = L["RARITY_THRESHOLD"],
						values = {
							[0] = ITEM_QUALITY_COLORS[0].hex .. _G.ITEM_QUALITY0_DESC .. "|r",
							[1] = ITEM_QUALITY_COLORS[1].hex .. _G.ITEM_QUALITY1_DESC .. "|r",
							[2] = ITEM_QUALITY_COLORS[2].hex .. _G.ITEM_QUALITY2_DESC .. "|r",
							[3] = ITEM_QUALITY_COLORS[3].hex .. _G.ITEM_QUALITY3_DESC .. "|r",
							[4] = ITEM_QUALITY_COLORS[4].hex .. _G.ITEM_QUALITY4_DESC .. "|r",
							[5] = ITEM_QUALITY_COLORS[5].hex .. _G.ITEM_QUALITY5_DESC .. "|r",
						},
					},
					spacer_1 = {
						order = 10,
						type = "description",
						name = " ",
					},
					border = {
						order = 11,
						type = "toggle",
						name = L["BORDER"],
					},
					icon_border = {
						order = 12,
						type = "toggle",
						name = L["ICON_BORDER"],
					},
					name = {
						order = 13,
						type = "toggle",
						name = L["TEXT"],
					},
					dragon = {
						order = 14,
						type = "toggle",
						name = L["DRAGON"],
					},
					leaves = {
						order = 15,
						type = "toggle",
						name = L["ORNAMENTS"],
					},
				},
			},
			spacer_2 = {
				order = 20,
				type = "description",
				name = " ",
			},
			info = {
				order = 21,
				type = "description",
				name = L["DESIGNER_USAGE_INFO"]:format(_G.MAINMENU_BUTTON, _G.HUD_EDIT_MODE_MENU),
				fontSize = "medium",
			},
			spacer_3 = {
				order = 30,
				type = "description",
				name = " ",
			},
			selector = {
				order = 31,
				type = "select",
				name = L["SKIN"],
				values = function()
					return addon.Skin:GetList()
				end,
				sorting = function()
					return addon.Skin:GetOrder()
				end,
				get = function()
					return currentID
				end,
				set = function(_, value)
					loadSkin(value, addon.Skin:GetData(value))

					addon.SkinDesigner:UpdatePreview()
				end,
			},
			copy = {
				order = 32,
				type = "execute",
				name = L["COPY"],
				func = showNewPopup,
			},
			delete = {
				order = 33,
				type = "execute",
				name = L["DELETE"],
				func = function()
					addon.Skin:DeleteCustom(currentID)

					loadSkin("default", addon.Skin:GetData("default"))

					addon.SkinDesigner:UpdatePreview()
				end,
				confirm = function()
					return _G.ARE_YOU_SURE_GLOBAL
				end,
				disabled = isDefaultSkin,
			},
			preview = {
				order = 34,
				type = "execute",
				name = _G.PREVIEW,
				func = function()
					addon.SkinDesigner:ShowPreview()
				end,
			},
			border = {
				order = 101,
				type = "group",
				name = _G.EMBLEM_BORDER,
				-- inline = true,
				get = function(info)
					return wip.border[info[#info]]
				end,
				set = function(info, value)
					if wip.border[info[#info]] ~= value then
						wip.border[info[#info]] = value

						saveChanges("border")

						addon.SkinDesigner:UpdatePreview()
					end
				end,
				disabled = isDefaultSkin,
				args = {
					copy = {
						order = 1,
						type = "select",
						name = L["IMPORT"],
						values = function()
							return addon.Skin:GetList(currentID)
						end,
						sorting = function()
							return addon.Skin:GetOrder(currentID)
						end,
						set = function(_, value)
							copyFrom(value, "border")

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					spacer_1 = {
						order = 2,
						type = "description",
						name = " ",
					},
					asset = {
						order = 3,
						type = "select",
						name = L["TEXTURE"],
						width = 1.25,
						dialogControl = "LSM30_Border",
						values = LibStub("LibSharedMedia-3.0"):HashTable("border"),
						get = function()
							return LibStub("LibSharedMedia-3.0"):IsValid("border", wip.border.asset) and wip.border.asset or LibStub("LibSharedMedia-3.0"):GetDefault("border")
						end,
					},
					size = {
						order = 4,
						type = "range",
						name = L["SIZE"],
						min = 1, max = 32, step = 1,
					},
					offset = {
						order = 5,
						type = "range",
						name = _G.HUD_EDIT_MODE_SETTING_PERSONAL_RESOURCE_DISPLAY_PADDING,
						min = -16, max = 16, step = 1,
					},
					color = {
						order = 6,
						type = "color",
						name = L["DEFAULT_COLOR"],
						get = function()
							return unpack(wip.border.color)
						end,
						set = function(_, r, g, b)
							local color = wip.border.color
							if color[1] ~= r or color[2] ~= g or color[3] ~= b then
								color[1], color[2], color[3] = r, g, b

								saveChanges("border")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
					},
				},
			},
			bg = {
				order = 102,
				type = "group",
				name = _G.HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_BACKGROUND,
				-- inline = true,
				get = function(info)
					return wip.bg.default[info[#info]]
				end,
				set = function(info, value)
					if wip.bg.default[info[#info]] ~= value then
						wip.bg.default[info[#info]] = value

						saveChanges("bg")

						addon.SkinDesigner:UpdatePreview()
					end
				end,
				disabled = isDefaultSkin,
				args = {
					copy = {
						order = 1,
						type = "select",
						name = L["IMPORT"],
						values = function()
							return addon.Skin:GetList(currentID)
						end,
						sorting = function()
							return addon.Skin:GetOrder(currentID)
						end,
						set = function(_, value)
							copyFrom(value, "bg")

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					spacer_1 = {
						order = 2,
						type = "description",
						name = " ",
					},
					asset = {
						order = 3,
						type = "input",
						name = L["TEXTURE"],
						width = "full",
						validate = function(_, value)
							value = value:gsub("\92+", "\47"):trim()

							return isValidAsset(value)
						end,
						get = function()
							return wip.bg.default.asset:gsub("\92+", "\47")
						end,
						set = function(_, value)
							wip.bg.default.asset = value:gsub("\92+", "\47"):trim()

							saveChanges("bg")

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					tile_h = {
						order = 4,
						type = "toggle",
						name = L["TILING_H"],
					},
					tile_v = {
						order = 5,
						type = "toggle",
						name = L["TILING_V"],
					},
					color = {
						order = 6,
						type = "color",
						name = L["DEFAULT_COLOR"],
						hasAlpha = true,
						get = function()
							return unpack(wip.bg.default.color)
						end,
						set = function(_, r, g, b, a)
							local color = wip.bg.default.color
							if color[1] ~= r or color[2] ~= g or color[3] ~= b or color[4] ~= a then
								color[1], color[2], color[3], color[4] = r, g, b, a

								saveChanges("bg")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
					},
				},
			},
			title = {
				order = 103,
				type = "group",
				name = _G.PHOTO_SHARING_PREVIEW_EDITBOX_TITLE_LABEL,
				-- inline = true,
				get = function(info)
					return wip.title[info[#info]]
				end,
				set = function(info, value)
					if wip.title[info[#info]] ~= value then
						wip.title[info[#info]] = value

						saveChanges("title")

						addon.Fonts:UpdateTitleFont("wip", wip)
						addon.Fonts:UpdateTitleFont(currentID)

						addon.SkinDesigner:UpdatePreview()
					end
				end,
				disabled = isDefaultSkin,
				args = {
					copy = {
						order = 1,
						type = "select",
						name = L["IMPORT"],
						values = function()
							return addon.Skin:GetList(currentID)
						end,
						sorting = function()
							return addon.Skin:GetOrder(currentID)
						end,
						set = function(_, value)
							copyFrom(value, "title")
							copyFrom(value, "title_bg")

							addon.Fonts:UpdateTitleFont("wip", wip)
							addon.Fonts:UpdateTitleFont(currentID)

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					spacer_1 = {
						order = 2,
						type = "description",
						name = " ",
					},
					asset = {
						order = 3,
						type = "select",
						name = L["FONT"],
						dialogControl = "LSM30_Font",
						values = LibStub("LibSharedMedia-3.0"):HashTable("font"),
						get = function()
							return LibStub("LibSharedMedia-3.0"):IsValid("font", wip.title.asset) and wip.title.asset or LibStub("LibSharedMedia-3.0"):GetDefault("font")
						end,
					},
					alignment_h = {
						order = 4,
						type = "select",
						name = L["H_ALIGNMENT"],
						values = H_ALIGNMENTS,
						sorting = H_ALIGNMENTS_SORTING,
					},
					size = {
						order = 5,
						type = "range",
						name = L["SIZE"],
						min = 8, max = 18, step = 1,
					},
					outline = {
						order = 6,
						type = "toggle",
						name = L["TEXT_OUTLINE"],
					},
					shadow = {
						order = 7,
						type = "toggle",
						name = L["TEXT_SHADOW"],
					},
					color = {
						order = 8,
						type = "color",
						name = L["DEFAULT_COLOR"],
						get = function()
							return unpack(wip.title.color)
						end,
						set = function(_, r, g, b)
							local color = wip.title.color
							if color[1] ~= r or color[2] ~= g or color[3] ~= b then
								color[1], color[2], color[3] = r, g, b

								saveChanges("title")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
					},
					bg = {
						order = 9,
						type = "group",
						name = _G.HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_BACKGROUND,
						inline = true,
						get = function(info)
							return wip.title_bg[info[#info]]
						end,
						set = function(info, value)
							if wip.title_bg[info[#info]] ~= value then
								wip.title_bg[info[#info]] = value

								saveChanges("title_bg")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
						args = {
							asset = {
								order = 1,
								type = "input",
								name = L["TEXTURE"],
								width = "full",
								validate = function(_, value)
									value = value:gsub("\92+", "\47"):trim()

									return isValidAsset(value)
								end,
								get = function()
									return wip.title_bg.asset:gsub("\92+", "\47")
								end,
								set = function(_, value)
									wip.title_bg.asset = value:gsub("\92+", "\47"):trim()

									saveChanges("title_bg")

									addon.SkinDesigner:UpdatePreview()
								end,
							},
							tile_h = {
								order = 2,
								type = "toggle",
								name = L["TILING_H"],
							},
							tile_v = {
								order = 3,
								type = "toggle",
								name = L["TILING_V"],
							},
							color = {
								order = 4,
								type = "color",
								name = L["DEFAULT_COLOR"],
								get = function()
									return unpack(wip.title_bg.color)
								end,
								set = function(_, r, g, b)
									local color = wip.title_bg.color
									if color[1] ~= r or color[2] ~= g or color[3] ~= b then
										color[1], color[2], color[3] = r, g, b

										saveChanges("title_bg")

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
				},
			},
			text = {
				order = 104,
				type = "group",
				name = L["TEXT"],
				-- inline = true,
				get = function(info)
					return wip.text[info[#info]]
				end,
				set = function(info, value)
					if wip.text[info[#info]] ~= value then
						wip.text[info[#info]] = value

						saveChanges("text")

						addon.Fonts:UpdateTextFont("wip", wip)
						addon.Fonts:UpdateTextFont(currentID)

						addon.SkinDesigner:UpdatePreview()
					end
				end,
				disabled = isDefaultSkin,
				args = {
					copy = {
						order = 1,
						type = "select",
						name = L["IMPORT"],
						values = function()
							return addon.Skin:GetList(currentID)
						end,
						sorting = function()
							return addon.Skin:GetOrder(currentID)
						end,
						set = function(_, value)
							copyFrom(value, "text")
							copyFrom(value, "text_bg")

							addon.Fonts:UpdateTextFont("wip", wip)
							addon.Fonts:UpdateTextFont(currentID)

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					spacer_1 = {
						order = 2,
						type = "description",
						name = " ",
					},
					asset = {
						order = 3,
						type = "select",
						name = L["FONT"],
						dialogControl = "LSM30_Font",
						values = LibStub("LibSharedMedia-3.0"):HashTable("font"),
						get = function()
							return LibStub("LibSharedMedia-3.0"):IsValid("font", wip.text.asset) and wip.text.asset or LibStub("LibSharedMedia-3.0"):GetDefault("font")
						end,
					},
					alignment_h = {
						order = 4,
						type = "select",
						name = L["H_ALIGNMENT"],
						values = H_ALIGNMENTS,
						sorting = H_ALIGNMENTS_SORTING,
					},
					size = {
						order = 5,
						type = "range",
						name = L["SIZE"],
						min = 8, max = 18, step = 1,
					},
					outline = {
						order = 6,
						type = "toggle",
						name = L["TEXT_OUTLINE"],
					},
					shadow = {
						order = 7,
						type = "toggle",
						name = L["TEXT_SHADOW"],
					},
					color = {
						order = 8,
						type = "color",
						name = L["DEFAULT_COLOR"],
						get = function()
							return unpack(wip.text.color)
						end,
						set = function(_, r, g, b)
							local color = wip.text.color
							if color[1] ~= r or color[2] ~= g or color[3] ~= b then
								color[1], color[2], color[3] = r, g, b

								saveChanges("text")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
					},
					bg = {
						order = 9,
						type = "group",
						name = _G.HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_BACKGROUND,
						inline = true,
						get = function(info)
							return wip.text_bg[info[#info]]
						end,
						set = function(info, value)
							if wip.text_bg[info[#info]] ~= value then
								wip.text_bg[info[#info]] = value

								saveChanges("text_bg")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
						args = {
							asset = {
								order = 1,
								type = "input",
								name = L["TEXTURE"],
								width = "full",
								validate = function(_, value)
									value = value:gsub("\92+", "\47"):trim()

									return isValidAsset(value)
								end,
								get = function()
									return wip.text_bg.asset:gsub("\92+", "\47")
								end,
								set = function(_, value)
									wip.text_bg.asset = value:gsub("\92+", "\47"):trim()

									saveChanges("text_bg")

									addon.SkinDesigner:UpdatePreview()
								end,
							},
							tile_h = {
								order = 2,
								type = "toggle",
								name = L["TILING_H"],
							},
							tile_v = {
								order = 3,
								type = "toggle",
								name = L["TILING_V"],
							},
							color = {
								order = 4,
								type = "color",
								name = L["DEFAULT_COLOR"],
								get = function()
									return unpack(wip.text_bg.color)
								end,
								set = function(_, r, g, b)
									local color = wip.text_bg.color
									if color[1] ~= r or color[2] ~= g or color[3] ~= b then
										color[1], color[2], color[3] = r, g, b

										saveChanges("text_bg")

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
				},
			},
			icon = {
				order = 105,
				type = "group",
				name = _G.EMBLEM_SYMBOL,
				-- inline = true,
				disabled = isDefaultSkin,
				args = {
					copy = {
						order = 1,
						type = "select",
						name = L["IMPORT"],
						values = function()
							return addon.Skin:GetList(currentID)
						end,
						sorting = function()
							return addon.Skin:GetOrder(currentID)
						end,
						set = function(_, value)
							copyFrom(value, "icon_border")
							copyFrom(value, "icon_text")

							addon.Fonts:UpdateIconFont("wip", wip)
							addon.Fonts:UpdateIconFont(currentID)

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					spacer_1 = {
						order = 2,
						type = "description",
						name = " ",
					},
					border = {
						order = 3,
						type = "group",
						name = _G.EMBLEM_BORDER,
						inline = true,
						get = function(info)
							return wip.icon_border[info[#info]]
						end,
						set = function(info, value)
							if wip.icon_border[info[#info]] ~= value then
								wip.icon_border[info[#info]] = value

								saveChanges("icon_border")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
						args = {
							asset = {
								order = 1,
								type = "select",
								name = L["TEXTURE"],
								width = 1.25,
								dialogControl = "LSM30_Border",
								values = LibStub("LibSharedMedia-3.0"):HashTable("border"),
								get = function()
									return LibStub("LibSharedMedia-3.0"):IsValid("border", wip.icon_border.asset) and wip.icon_border.asset or LibStub("LibSharedMedia-3.0"):GetDefault("border")
								end,
							},
							size = {
								order = 2,
								type = "range",
								name = L["SIZE"],
								min = 1, max = 32, step = 1,
							},
							offset = {
								order = 3,
								type = "range",
								name = _G.HUD_EDIT_MODE_SETTING_PERSONAL_RESOURCE_DISPLAY_PADDING,
								min = -16, max = 16, step = 1,
							},
							color = {
								order = 4,
								type = "color",
								name = L["DEFAULT_COLOR"],
								get = function()
									return unpack(wip.icon_border.color)
								end,
								set = function(_, r, g, b)
									local color = wip.icon_border.color
									if color[1] ~= r or color[2] ~= g or color[3] ~= b then
										color[1], color[2], color[3] = r, g, b

										saveChanges("icon_border")

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
					text = {
						order = 4,
						type = "group",
						name = L["TEXT"],
						inline = true,
						get = function(info)
							return wip.icon_text[info[#info]]
						end,
						set = function(info, value)
							if wip.icon_text[info[#info]] ~= value then
								wip.icon_text[info[#info]] = value

								saveChanges("icon_text")

								addon.Fonts:UpdateIconFont("wip", wip)
								addon.Fonts:UpdateIconFont(currentID)

							addon.SkinDesigner:UpdatePreview()
							end
						end,
						disabled = isDefaultSkin,
						args = {
							asset = {
								order = 1,
								type = "select",
								name = L["FONT"],
								dialogControl = "LSM30_Font",
								values = LibStub("LibSharedMedia-3.0"):HashTable("font"),
								get = function()
									return LibStub("LibSharedMedia-3.0"):IsValid("font", wip.icon_text.asset) and wip.icon_text.asset or LibStub("LibSharedMedia-3.0"):GetDefault("font")
								end,
							},
							size = {
								order = 2,
								type = "range",
								name = L["SIZE"],
								min = 8, max = 18, step = 1,
							},
							outline = {
								order = 3,
								type = "toggle",
								name = L["TEXT_OUTLINE"],
							},
							shadow = {
								order = 4,
								type = "toggle",
								name = L["TEXT_SHADOW"],
							},
							color = {
								order = 5,
								type = "color",
								name = L["DEFAULT_COLOR"],
								get = function()
									return unpack(wip.icon_text.color)
								end,
								set = function(_, r, g, b)
									local color = wip.icon_text.color
									if color[1] ~= r or color[2] ~= g or color[3] ~= b then
										color[1], color[2], color[3] = r, g, b

										saveChanges("icon_text")

										addon.Fonts:UpdateIconFont("wip", wip)
										addon.Fonts:UpdateIconFont(currentID)

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
				},
			},
			dragon = {
				order = 106,
				type = "group",
				name = L["DRAGON"],
				-- inline = true,
				get = function(info)
					return wip.dragon[info[#info]]
				end,
				set = function(info, value)
					if wip.dragon[info[#info]] ~= value then
						wip.dragon[info[#info]] = value

						saveChanges("dragon")

						addon.SkinDesigner:UpdatePreview()
					end
				end,
				disabled = isDefaultSkin,
				args = {
					copy = {
						order = 1,
						type = "select",
						name = L["IMPORT"],
						values = function()
							return addon.Skin:GetList(currentID)
						end,
						sorting = function()
							return addon.Skin:GetOrder(currentID)
						end,
						set = function(_, value)
							copyFrom(value, "dragon")

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					spacer_1 = {
						order = 2,
						type = "description",
						name = " ",
					},
					enabled = {
						order = 3,
						type = "toggle",
						name = _G.SHOW,
					},
					offset_x = {
						order = 4,
						type = "range",
						name = L["OFFSET_X"],
						min = 0, max = 10, step = 1,
					},
					color = {
						order = 5,
						type = "color",
						name = L["DEFAULT_COLOR"],
						get = function()
							return unpack(wip.dragon.color)
						end,
						set = function(_, r, g, b)
							local color = wip.dragon.color
							if color[1] ~= r or color[2] ~= g or color[3] ~= b then
								color[1], color[2], color[3] = r, g, b

								saveChanges("dragon")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
					},
				},
			},
			ornaments = {
				order = 107,
				type = "group",
				name = L["ORNAMENTS"],
				-- inline = true,
				get = function(info)
					return wip.leaves[info[#info]]
				end,
				set = function(info, value)
					if wip.leaves[info[#info]] ~= value then
						wip.leaves[info[#info]] = value

						saveChanges("leaves")

						addon.SkinDesigner:UpdatePreview()
					end
				end,
				disabled = isDefaultSkin,
				args = {
					copy = {
						order = 1,
						type = "select",
						name = L["IMPORT"],
						values = function()
							return addon.Skin:GetList(currentID)
						end,
						sorting = function()
							return addon.Skin:GetOrder(currentID)
						end,
						set = function(_, value)
							copyFrom(value, "leaves")

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					spacer_1 = {
						order = 2,
						type = "description",
						name = " ",
					},
					enabled = {
						order = 3,
						type = "toggle",
						name = _G.SHOW,
					},
					topleft = {
						order = 4,
						type = "group",
						name = "#1",
						inline = true,
						get = function(info)
							return wip.leaves[1].point[info[#info]]
						end,
						set = function(info, value)
							if wip.leaves[1].point[info[#info]] ~= value then
								wip.leaves[1].point[info[#info]] = value

								saveChanges("leaves")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
						args = {
							x = {
								order = 1,
								type = "range",
								name = L["OFFSET_X"],
								min = 0, max = 32, step = 1,
							},
							y = {
								order = 2,
								type = "range",
								name = L["OFFSET_Y"],
								min = 0, max = 16, step = 1,
							},
							color = {
								order = 3,
								type = "color",
								name = L["DEFAULT_COLOR"],
								hasAlpha = true,
								get = function()
									return unpack(wip.leaves[1].color)
								end,
								set = function(_, r, g, b, a)
									local color = wip.leaves[1].color
									if color[1] ~= r or color[2] ~= g or color[3] ~= b or color[4] ~= a then
										color[1], color[2], color[3], color[4] = r, g, b, a

										saveChanges("leaves")

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
					topright = {
						order = 5,
						type = "group",
						name = "#2",
						inline = true,
						get = function(info)
							return wip.leaves[2].point[info[#info]]
						end,
						set = function(info, value)
							if wip.leaves[2].point[info[#info]] ~= value then
								wip.leaves[2].point[info[#info]] = value

								saveChanges("leaves")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
						args = {
							x = {
								order = 1,
								type = "range",
								name = L["OFFSET_X"],
								min = 0, max = 16, step = 1,
							},
							y = {
								order = 2,
								type = "range",
								name = L["OFFSET_Y"],
								min = 0, max = 16, step = 1,
							},
							color = {
								order = 3,
								type = "color",
								name = L["DEFAULT_COLOR"],
								hasAlpha = true,
								get = function()
									return unpack(wip.leaves[2].color)
								end,
								set = function(_, r, g, b, a)
									local color = wip.leaves[2].color
									if color[1] ~= r or color[2] ~= g or color[3] ~= b or color[4] ~= a then
										color[1], color[2], color[3], color[4] = r, g, b, a

										saveChanges("leaves")

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
					bottomright = {
						order = 6,
						type = "group",
						name = "#3",
						inline = true,
						get = function(info)
							return wip.leaves[3].point[info[#info]]
						end,
						set = function(info, value)
							if wip.leaves[3].point[info[#info]] ~= value then
								wip.leaves[3].point[info[#info]] = value

								saveChanges("leaves")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
						args = {
							x = {
								order = 1,
								type = "range",
								name = L["OFFSET_X"],
								min = -32, max = 32, step = 1,
							},
							y = {
								order = 2,
								type = "range",
								name = L["OFFSET_Y"],
								min = -16, max = 0, step = 1,
							},
							color = {
								order = 3,
								type = "color",
								name = L["DEFAULT_COLOR"],
								hasAlpha = true,
								get = function()
									return unpack(wip.leaves[3].color)
								end,
								set = function(_, r, g, b, a)
									local color = wip.leaves[3].color
									if color[1] ~= r or color[2] ~= g or color[3] ~= b or color[4] ~= a then
										color[1], color[2], color[3], color[4] = r, g, b, a

										saveChanges("leaves")

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
				},
			},
			slots = {
				order = 108,
				type = "group",
				name = L["SLOTS"],
				disabled = isDefaultSkin,
				args = {
					copy = {
						order = 1,
						type = "select",
						name = L["IMPORT"],
						values = function()
							return addon.Skin:GetList(currentID)
						end,
						sorting = function()
							return addon.Skin:GetOrder(currentID)
						end,
						set = function(_, value)
							copyFrom(value, "slots")
							copyFrom(value, "slots_border")

							addon.SkinDesigner:UpdatePreview()
						end,
					},
					spacer_1 = {
						order = 2,
						type = "description",
						name = " ",
					},
					border = {
						order = 3,
						type = "group",
						name = _G.EMBLEM_BORDER,
						inline = true,
						get = function(info)
							return wip.slots_border[info[#info]]
						end,
						set = function(info, value)
							if wip.slots_border[info[#info]] ~= value then
								wip.slots_border[info[#info]] = value

								saveChanges("slots_border")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
						args = {
							asset = {
								order = 1,
								type = "select",
								name = L["NAME"],
								width = 1.25,
								dialogControl = "LSM30_Border",
								values = LibStub("LibSharedMedia-3.0"):HashTable("border"),
								get = function()
									return LibStub("LibSharedMedia-3.0"):IsValid("border", wip.slots_border.asset) and wip.slots_border.asset or LibStub("LibSharedMedia-3.0"):GetDefault("border")
								end,
							},
							size = {
								order = 2,
								type = "range",
								name = L["SIZE"],
								min = 1, max = 32, step = 1,
							},
							offset = {
								order = 3,
								type = "range",
								name = _G.HUD_EDIT_MODE_SETTING_PERSONAL_RESOURCE_DISPLAY_PADDING,
								min = -16, max = 16, step = 1,
							},
							color = {
								order = 4,
								type = "color",
								name = L["DEFAULT_COLOR"],
								get = function()
									return unpack(wip.slots_border.color)
								end,
								set = function(_, r, g, b)
									local color = wip.slots_border.color
									if color[1] ~= r or color[2] ~= g or color[3] ~= b then
										color[1], color[2], color[3] = r, g, b

										saveChanges("slots_border")

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
					position = {
						order = 4,
						type = "group",
						name = L["POSITION"],
						inline = true,
						get = function(info)
							return wip.slots.point[info[#info]]
						end,
						set = function(info, value)
							if wip.slots.point[info[#info]] ~= value then
								wip.slots.point[info[#info]] = value

								saveChanges("slots")

								addon.SkinDesigner:UpdatePreview()
							end
						end,
						args = {
							p = {
								order = 1,
								type = "select",
								name = L["POSITION"],
								values = {
									TOPRIGHT = "TOPRIGHT",
									BOTTOMRIGHT = "BOTTOMRIGHT",
								},
							},
							x = {
								order = 2,
								type = "range",
								name = L["OFFSET_X"],
								min = -24, max = 24, step = 1,
							},
							y = {
								order = 3,
								type = "range",
								name = L["OFFSET_Y"],
								min = -24, max = 24, step = 1,
							},
							spacing = {
								order = 4,
								type = "range",
								name = L["SPACING"],
								min = 0, max = 8, step = 1,
								get = function(info)
									return wip.slots[info[#info]]
								end,
								set = function(info, value)
									if wip.slots[info[#info]] ~= value then
										wip.slots[info[#info]] = value

										saveChanges("slots")

										addon.SkinDesigner:UpdatePreview()
									end
								end,
							},
						},
					},
				},
			},
		},
	}

	return optionsTable
end

do
	local frame = nil
	local toast = nil

	function addon.SkinDesigner:ShowPreview()
		if not frame then
			frame = CreateFrame("Frame", "LSToastsSkinPreview", UIParent, "DefaultPanelFlatTemplate")
			frame:SetSize(641, 255)
			frame:SetFrameStrata("TOOLTIP")
			frame:SetPoint("TOPLEFT", 512, -512)
			frame:SetTitle("Preview")
			frame:EnableMouse(true)
			frame:SetMovable(true)
			frame:RegisterForDrag("LeftButton")
			frame:SetScript("OnDragStart", frame.StartMoving)
			frame:SetScript("OnDragStop", function()
				local p, _, _, x, y = frame:GetPoint(1)
				frame:SetPoint(p, m_round(x), m_round(y))
				frame:StopMovingOrSizing()
			end)
			frame:Show()

			t_insert(UISpecialFrames, frame:GetName())

			frame.CloseButton = CreateFrame("Button", nil, frame, "UIPanelCloseButtonDefaultAnchors")

			toast = addon.Toast:GetDummy()
			toast:SetParent(frame)
			toast:SetPoint("CENTER", 0, -6)
			toast:Show()

			local function handler(_, value)
				toast:SetScale(m_round(value, 2))
			end

			local slider = CreateFrame("Frame", nil, frame, "MinimalSliderWithSteppersTemplate")
			slider:SetPoint("BOTTOMRIGHT", -48, 2)

			local callbackHandler = EventUtil.CreateCallbackHandleContainer()
			callbackHandler:RegisterCallback(slider, MinimalSliderWithSteppersMixin.Event.OnValueChanged, handler, self)

			slider:Init(2, 1, 2, 100, {
				[MinimalSliderWithSteppersMixin.Label.Right] = function(value)
					return m_round(value, 2)
				end,
			})

			handler(nil, 2)

			local checkbox = CreateFrame("CheckButton", nil, frame, "CheckboxWithLabelTemplate")
			checkbox:SetPoint("BOTTOMLEFT", 11, 8)
			checkbox:SetScript("OnClick", function(self)
				frame.Bg:SetShown(self:GetChecked())
			end)
			checkbox:SetChecked(true)

			checkbox.Text:SetText(_G.HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_BACKGROUND)
		end

		frame:Show()

		self:UpdatePreview()
	end

	function addon.SkinDesigner:UpdatePreview()
		if not (frame and frame:IsShown()) then return end

		addon.Skin:Apply(toast, wip)

		local name, link, quality, _, _, _, _, _, _, icon = C_Item.GetItemInfo(19019)
		if not name then
			C_Timer.After(0.5, function()
				addon.SkinDesigner:UpdatePreview()
			end)

			return
		end

		if toast:CanShowDragon() then
			toast:SetDragonShown(true)
		else
			toast:SetDragonShown(false)
		end

		if toast:CanShowLeaves() then
			toast:SetLeavesShown(true)
		else
			toast:SetLeavesShown(false)
		end

		local color = ITEM_QUALITY_COLORS[quality] or ITEM_QUALITY_COLORS[1]

		if quality >= C.db.profile.colors.threshold then
			if C.db.profile.colors.name then
				name = color.hex .. name .. "|r"
			end

			if C.db.profile.colors.border then
				toast:SetBorderColor(color.r, color.g, color.b)
			end

			if C.db.profile.colors.dragon then
				toast:SetDragonColor(color.r, color.g, color.b)
			end

			if C.db.profile.colors.leaves then
				toast:SetLeavesColor(color.r, color.g, color.b)
			end

			if C.db.profile.colors.icon_border then
				toast:SetIconBorderColor(color.r, color.g, color.b)
			end
		end

		local iLevel = E:GetItemLevel(link)
		if iLevel > 0 then
			name = ("[|cnIQ%d:%d|r] %s"):format(quality or 1, iLevel, name)
		end

		toast.Slots:DisableScripts()

		toast:ResetSlots()
		toast:AddSlot("xp", "Interface/Icons/xp_icon", 12345)
		toast:AddSlot("money", "Interface/Icons/INV_Misc_Coin_02", 1)
		toast:AddSlot("money", "Interface/Icons/INV_Misc_Coin_04", 1)
		toast:AddSlot("money", "Interface/Icons/INV_Misc_Coin_06", 1)
		toast:SetTitle(L["ITEM_LEGENDARY"])
		toast:SetText(name)
		toast:SetIconTexture(icon)
		toast:SetBottomIconText("1")
		toast:SetMiddleIconText("+1")
		toast:SetTopIconText("69|A:lootroll-icon-transmog:0:0:0:0|a ")
	end
end
