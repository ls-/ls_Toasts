local _, addon = ...
local E, L, C = addon.E, addon.L, addon.C

-- Lua
local _G = getfenv(0)

-- Mine
local function Toast_SetUp(event, name, subTypeID, textureFile, moneyReward, xpReward, numItemRewards, isScenario, isScenarioBonusComplete)
	local toast = E:GetToast()
	local soundFile

	if moneyReward and moneyReward > 0 then
		local texture = "Interface\\Icons\\INV_Misc_Coin_02"
		if moneyReward < 100 then
			texture = "Interface\\Icons\\INV_Misc_Coin_06"
		elseif moneyReward < 10000 then
			texture = "Interface\\Icons\\INV_Misc_Coin_04"
		end

		toast.Slots:Add("money", texture, moneyReward)
	end

	if xpReward and xpReward > 0 and not IsXPUserDisabled() and not GameRulesUtil.IsPlayerAtEffectiveMaxLevel() then
		toast.Slots:Add("xp", "Interface\\Icons\\xp_icon", xpReward)
	end

	for i = 1, numItemRewards or 0 do
		local link = GetLFGCompletionRewardItemLink(i)
		if link then
			local _, _, _, _, texture = C_Item.GetItemInfoInstant(link)
			texture = texture or "Interface\\Icons\\INV_Box_02"

			toast.Slots:Add("item", texture, 1, link)
		end
	end

	if isScenario then
		if isScenarioBonusComplete then
			toast.IconText3:SetText("|A:recipetoast-icon-star:0:0:0:0|a")
			toast.IconText3BG:Show()
		end

		toast.Title:SetText(L["SCENARIO_COMPLETED"])

		soundFile = 31754 -- SOUNDKIT.UI_SCENARIO_ENDING
	else
		if subTypeID == LFG_SUBTYPEID_HEROIC then
			toast.IconText3:SetText("|A:ui-hud-minimap-guildbanner-heroic-large:0:0:0:0|a")
			toast.IconText3BG:Show()
		end

		toast.Title:SetText(L["DUNGEON_COMPLETED"])

		soundFile = 17316 -- SOUNDKIT.LFG_REWARDS
	end

	toast:SetBackground("dungeon")
	toast.Text:SetText(name)
	toast.Icon:SetTexture(textureFile or "Interface\\LFGFrame\\LFGIcon-Dungeon")
	toast.IconBorder:Show()

	toast._data.event = event
	toast._data.sound_file = C.db.profile.types.instance.sfx and soundFile
	toast._data.vfx = C.db.profile.types.instance.vfx

	toast:Spawn(addon:GetAnchorIDForType("instance"), C.db.profile.types.instance.dnd)
end

local function LFG_COMPLETION_REWARD()
	if C_Scenario.IsInScenario() and not C_Scenario.TreatScenarioAsDungeon() then
		local _, _, _, _, hasBonusStep, isBonusStepComplete, _, _, _, scenarioType = C_Scenario.GetInfo()

		if scenarioType ~= LE_SCENARIO_TYPE_LEGION_INVASION then
			local name, _, subTypeID, textureFile, moneyBase, moneyVar, experienceBase, experienceVar, numStrangers, numItemRewards = GetLFGCompletionReward()

			Toast_SetUp("LFG_COMPLETION_REWARD", name, subTypeID, textureFile, moneyBase + moneyVar * numStrangers, experienceBase + experienceVar * numStrangers, numItemRewards, true, hasBonusStep and isBonusStepComplete)
		end
	else
		local name, _, subTypeID, textureFile, moneyBase, moneyVar, experienceBase, experienceVar, numStrangers, numItemRewards = GetLFGCompletionReward()

		Toast_SetUp("LFG_COMPLETION_REWARD", name, subTypeID, textureFile, moneyBase + moneyVar * numStrangers, experienceBase + experienceVar * numStrangers, numItemRewards)
	end
end

local function Enable()
	if C.db.profile.types.instance.enabled then
		E:RegisterEvent("LFG_COMPLETION_REWARD", LFG_COMPLETION_REWARD)
	end
end

local function Disable()
	E:UnregisterEvent("LFG_COMPLETION_REWARD", LFG_COMPLETION_REWARD)
end

local function Test()
	-- heroic, Well of Eternity
	local name, _, subTypeID = GetLFGDungeonInfo(437)
	local data = C_LFGInfo.GetDungeonInfo(437)
	if name then
		Toast_SetUp("INSTANCE_TEST", name, subTypeID, data.iconID, 123456, 123456, 0)
	end

	-- scenario, Crypt of Forgotten Kings
	name, _, subTypeID = GetLFGDungeonInfo(504)
	data = C_LFGInfo.GetDungeonInfo(504)
	if name then
		Toast_SetUp("INSTANCE_TEST", name, subTypeID, data.iconID, 123456, 123456, 0, true, true)
	end
end

E:RegisterOptions("instance", {
	enabled = true,
	dnd = false,
	sfx = true,
	vfx = true,
}, {
	name = L["TYPE_DUNGEON"],
	get = function(info)
		return C.db.profile.types.instance[info[#info]]
	end,
	set = function(info, value)
		C.db.profile.types.instance[info[#info]] = value
	end,
	args = {
		enabled = {
			order = 1,
			type = "toggle",
			name = L["ENABLE"],
			set = function(_, value)
				C.db.profile.types.instance.enabled = value

				if value then
					Enable()
				else
					Disable()
				end
			end,
		},
		dnd = {
			order = 2,
			type = "toggle",
			name = L["DND"],
			desc = L["DND_DESC"],
		},
		sfx = {
			order = 3,
			type = "toggle",
			name = L["SFX"],
		},
		vfx = {
			order = 4,
			type = "toggle",
			name = L["VFX"],
		},
		test = {
			type = "execute",
			order = 99,
			width = "full",
			name = L["TEST"],
			func = Test,
		},
	},
})

E:RegisterSystem("instance", Enable, Disable, Test)
