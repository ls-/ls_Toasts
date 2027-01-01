local _, addon = ...
local E, C = addon.E, addon.C

-- Lua
local _G = getfenv(0)

-- Mine
addon.Skin:Register("default", {
	name = "Default",
	border = {
		asset = "LS: Toasts Thick",
		size = 16,
		offset = 0,
		color = {1, 1, 1},
	},
	title = {
		-- asset = nil,
		size = 12,
		flags = "",
		shadow = true,
		outline = false,
		alignment_h = "CENTER",
		color = {1, 0.82, 0},
	},
	title_bg = {
		asset = "Interface/AddOns/ls_Toasts/assets/title-bg-default.png",
		tile_h = false,
		tile_v = false,
		color = {0, 0, 0},
	},
	text = {
		-- asset = nil,
		size = 12,
		flags = "",
		shadow = true,
		outline = false,
		alignment_h = "CENTER",
		color = {1, 1, 1},
	},
	text_bg = {
		asset = "Interface/AddOns/ls_Toasts/assets/text-bg-default.png",
		tile_h = false,
		tile_v = false,
		color = {0, 0, 0},
	},
	leaves = {
		enabled = true,
		{
			point = {
				x = 0,
				y = 2,
			},
			color = {1, 1, 1, 1},
		},
		{
			point = {
				x = 2,
				y = 2,
			},
			color = {1, 1, 1, 1},
		},
		{
			point = {
				x = 0,
				y = -2,
			},
			color = {1, 1, 1, 1},
		},
	},
	dragon = {
		enabled = true,
		offset_x = 1,
		color = {
			ITEM_QUALITY_COLORS[5].r,
			ITEM_QUALITY_COLORS[5].g,
			ITEM_QUALITY_COLORS[5].b,
		},
	},
	icon = {
		tex_coords = {5 / 64, 59 / 64, 5 / 64, 59 / 64},
	},
	icon_border = {
		asset = "LS: Toasts Thin",
		size = 16,
		offset = 8,
		color = {1, 1, 1},
	},
	icon_text = {
		-- asset = nil,
		size = 12,
		flags = "OUTLINE",
		outline = true,
		shadow = false,
		color = {1, 1, 1},
	},
	slots = {
		point = {p = "TOPRIGHT", x = -6, y = 5},
		spacing = 4,
	},
	slots_border = {
		asset = "LS: Toasts Thin",
		size = 16,
		offset = 8,
		color = {1, 1, 1},
	},
	bg = { -- I'll keep it this way instead of bg_default in case I decide to re-add optional backgrounds in the future
		default = {
			asset = "Interface/AddOns/ls_Toasts/assets/toast-bg-default.png",
			tile_h = false,
			tile_v = false,
			color = {1, 1, 1, 1},
		},
	},
})

addon.Skin:Register("default-twotone", {
	name = "Default (Two Tone)",
	template = "default",
	title = {
		color = {0.15, 0.15, 0.15},
	},
	title_bg = {
		asset = "Interface/AddOns/ls_Toasts/assets/title-bg-twotone.png",
		color = {1, 1, 1}
	},
	text_bg = {
		asset = "Interface/AddOns/ls_Toasts/assets/text-bg-twotone.png",
		color = {1, 1, 1}
	},
})
