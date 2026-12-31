local _, addon = ...
local E, C, D, L = addon.E, addon.C, addon.D, addon.L
addon.Fonts = {}

-- Lua
local _G = getfenv(0)
local m_round = _G.math.round
local next = _G.next
local t_insert = _G.table.insert

-- Mine
local LSM = LibStub("LibSharedMedia-3.0")

local alphabets = {"roman", "korean", "simplifiedchinese", "traditionalchinese", "russian"}

local defaultAlphabet = "roman"
local locale = GetLocale()
if locale == "koKR" then
	defaultAlphabet = "korean"
elseif locale == "zhCN" then
	defaultAlphabet = "simplifiedchinese"
elseif locale == "zhTW" then
	defaultAlphabet = "traditionalchinese"
elseif locale == "ruRU" then
	defaultAlphabet = "russian"
end

local fontKeys = {"title", "text", "icon_text",}
local fontData = {}
local fontCache = {}

local function setUpFontFamily(family, info)
	local newSize = info.size
	local newFlags = (info.outline and "OUTLINE" or "") .. (C.db.profile.font.slug and ", SLUG" or "")
	local newShadow = info.shadow

	for _, alphabet in next, alphabets do
		local alphabetFont = family:GetFontObjectForAlphabet(alphabet)
		if alphabetFont then
			alphabetFont:SetFont(
				fontData[alphabet].isDefault and LSM:Fetch("font", info.asset) or fontData[alphabet].file,
				newSize + fontData[alphabet].sizeDelta,
				newFlags
			)

			alphabetFont:SetShadowColor(0, 0, 0, 1)
			if newShadow then
				alphabetFont:SetShadowOffset(1, -1)
			else
				alphabetFont:SetShadowOffset(0, 0)
			end
		end
	end

	return family
end

local num = 0
function addon.Fonts:Create(skinID, skinData)
	if fontCache[skinID] then
		return
	end

	-- ! don't use font:CopyFontObject(sourceFont)
	local members = {}
	for _, alphabet in next, alphabets do
		local alphabetFont = GameFontNormal:GetFontObjectForAlphabet(alphabet)
		if alphabetFont then
			local file, size, flags = alphabetFont:GetFont()
			t_insert(members, {
				alphabet = alphabet,
				file = file,
				height = size,
				flags = flags,
			})

			fontData[alphabet] = {
				file = file,
				size = m_round(size),
				isDefault = alphabet == defaultAlphabet,
			}
		end
	end

	-- each alphabet has unique size, preserve it
	local defaultSize = fontData[defaultAlphabet].size
	for _, data in next, fontData do
		if not data.isDefault then
			data.sizeDelta = data.size - defaultSize
		else
			data.sizeDelta = 0
		end
	end

	fontCache[skinID] = {}

	skinData = skinData or addon.Skin:GetData(skinID)

	for _, key in next, fontKeys do
		num = num + 1

		fontCache[skinID][key] = setUpFontFamily(CreateFontFamily("LSToastsFont" .. num, members), skinData[key])
	end
end

function addon.Fonts:UpdateAll(skinID, skinData)
	skinData = skinData or addon.Skin:GetData(skinID)

	for _, key in next, fontKeys do
		setUpFontFamily(fontCache[skinID][key], skinData[key])
	end
end

do
	local function updateFontFamily(skinID, skinData, key)
		skinData = skinData or addon.Skin:GetData(skinID)

		setUpFontFamily(fontCache[skinID][key], skinData[key])
	end

	function addon.Fonts:UpdateTitleFont(skinID, skinData)
		updateFontFamily(skinID, skinData, fontKeys[1])
	end

	function addon.Fonts:UpdateTextFont(skinID, skinData)
		updateFontFamily(skinID, skinData, fontKeys[2])
	end

	function addon.Fonts:UpdateIconFont(skinID, skinData)
		updateFontFamily(skinID, skinData, fontKeys[3])
	end
end

do
	local function getFontFamily(skinID, key)
		return fontCache[skinID][key]
	end

	function addon.Fonts:GetTitleFont(skinID)
		return getFontFamily(skinID, fontKeys[1])
	end

	function addon.Fonts:GetTextFont(skinID)
		return getFontFamily(skinID, fontKeys[2])
	end

	function addon.Fonts:GetIconFont(skinID)
		return getFontFamily(skinID, fontKeys[3])
	end
end
