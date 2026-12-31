local _, addon = ...
local E, C = addon.E, addon.C

-- Lua
local _G = getfenv(0)

-- Mine
addon.Skin:Register("beautycase", {
	name = "Beautycase",
	border = {
		asset = "LS: Toasts Beautycase",
		offset = 8,
	},
	leaves = {
		{
			point = {
				y = 4,
			},
		},
		{
			point = {
				x = 4,
				y = 4,
			},
		},
		{
			point = {
				y = -4,
			},
		},
	},
	dragon = {
		offset_x = 3,
	},
	icon_border = {
		asset = "LS: Toasts Beautycase",
		size = 6,
		offset = 10,
	},
	slots = {
		point = {
			y = 6,
		},
	},
	slots_border = {
		asset = "LS: Toasts Beautycase",
		size = 6,
		offset = 10,
	},
})
