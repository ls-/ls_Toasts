local _, addon = ...
local E, C = addon.E, addon.C

-- Lua
local _G = getfenv(0)

-- Mine
addon.Skin:Register("elv", {
	name = "ElvUI",
	border = {
		asset = "LS: Toasts Solid",
		size = 1,
		offset = 12,
		color = {0, 0, 0},
	},
	title_bg = {
		asset = "",
	},
	text_bg = {
		asset = "",
	},
	leaves = {
		{
			point = {
				y = 1,
			},
			color = { 0, 0, 0},
		},
		{
			point = {
				y = 1,
				x = 1,
			},
			color = { 0, 0, 0},
		},
		{
			point = {
				x = 0,
				y = -1,
			},
			color = { 0, 0, 0},
		},
	},
	dragon = {
		offset_x = 0,
	},
	icon_border = {
		asset = "LS: Toasts Solid",
		size = 1,
		offset = 12,
		color = {0, 0, 0},
	},
	slots = {
		point = {
			p = "BOTTOMRIGHT",
			y = -9,
			x = 0,
		},
		spacing = 2,
	},
	slots_border = {
		asset = "LS: Toasts Solid",
		size = 1,
		offset = 12,
		color = {0, 0, 0},
	},
	bg = {
		default = {
			asset = "Interface/Buttons/WHITE8X8",
			color = {0.06, 0.06, 0.06, 0.8},
		},
	},
})
