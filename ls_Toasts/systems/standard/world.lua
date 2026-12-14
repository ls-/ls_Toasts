local _, addon = ...
local E, L, C = addon.E, addon.L, addon.C

-- Lua
local _G = getfenv(0)
local ipairs = _G.ipairs
local next = _G.next

-- Mine
local function Toast_SetUp(event, isUpdate, questID, name, moneyReward, xpReward, currencyRewards, itemReward)
	local toast, isNew, isQueued = E:GetToast(nil, "quest_id", questID)
	if isUpdate and isNew then
		toast:Release()

		return
	end

	if isNew then
		local info = C_QuestLog.GetQuestTagInfo(questID)
		if not info then
			toast:Release()

			return
		end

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

		if currencyRewards then
			for _, currencyReward in ipairs(currencyRewards) do
				-- this shouldn't ever happen, but...
				local texture = currencyReward.texture or "Interface\\Icons\\INV_Box_02"

				toast.Slots:Add("currency", texture, currencyReward.totalRewardAmount)
			end
		end

		if info.worldQuestType == Enum.QuestTagType.PvP then
			toast.Icon:SetTexture("Interface\\Icons\\achievement_arena_2v2_1")
		elseif info.worldQuestType == Enum.QuestTagType.PetBattle then
			toast.Icon:SetTexture("Interface\\Icons\\INV_Pet_BattlePetTraining")
		elseif info.worldQuestType == Enum.QuestTagType.Profession then
			toast.Icon:SetTexture(C_TradeSkillUI.GetTradeSkillTexture(info.tradeskillLineID))
		elseif info.worldQuestType == Enum.QuestTagType.Dungeon or info.worldQuestType == Enum.QuestTagType.Raid then
			toast.Icon:SetTexture("Interface\\Icons\\INV_Misc_Bone_Skull_02")
		else
			toast.Icon:SetTexture("Interface\\Icons\\Achievement_Quests_Completed_TwilightHighlands")
		end

		if info.quality and info.quality >= C.db.profile.colors.threshold then
			local color = WORLD_QUEST_QUALITY_COLORS[info.quality] or WORLD_QUEST_QUALITY_COLORS[1]

			if C.db.profile.colors.border then
				toast.Border:SetVertexColor(color.r, color.g, color.b)
			end

			if C.db.profile.colors.icon_border then
				toast.IconBorder:SetVertexColor(color.r, color.g, color.b)
			end
		end

		toast:SetBackground("worldquest")
		toast.Title:SetText(L["WORLD_QUEST_COMPLETED"])
		toast.Text:SetText(name)
		toast.IconBorder:Show()

		toast._data.event = event
		toast._data.quest_id = questID
		toast._data.sound_file = C.db.profile.types.world.sfx and 73277 -- SOUNDKIT.UI_WORLDQUEST_COMPLETE
		toast._data.vfx = C.db.profile.types.world.vfx

		toast:Spawn(addon:GetAnchorIDForType("world"), C.db.profile.types.world.dnd)
	else
		if itemReward then
			local _, _, _, _, texture = C_Item.GetItemInfoInstant(itemReward)
			texture = texture or "Interface\\Icons\\INV_Box_02"

			toast.Slots:Add("item", texture, 1, itemReward)
		end

		if not isQueued then
			toast.AnimOut:Stop()
			toast.AnimOut:Play()
		end
	end
end

local function QUEST_TURNED_IN(questID)
	if C_QuestInfoSystem.GetQuestShouldToastCompletion(questID) then
		if not HaveQuestRewardData(questID) then
			C_TaskQuest.RequestPreloadRewardData(questID)
			C_Timer.After(0.5, function() QUEST_TURNED_IN(questID) end)

			return
		end

		Toast_SetUp("QUEST_TURNED_IN", false, questID, C_TaskQuest.GetQuestInfoByQuestID(questID), GetQuestLogRewardMoney(questID), GetQuestLogRewardXP(questID), C_QuestInfoSystem.GetQuestRewardCurrencies(questID))
	end
end

local function QUEST_LOOT_RECEIVED(questID, itemLink)
	--- QUEST_LOOT_RECEIVED may fire before QUEST_TURNED_IN
	if not E:FindToast(nil, "quest_id", questID) then
		if not HaveQuestRewardData(questID) then
			C_TaskQuest.RequestPreloadRewardData(questID)
			C_Timer.After(0.5, function() QUEST_LOOT_RECEIVED(questID, itemLink) end)

			return
		end

		QUEST_TURNED_IN(questID)
	end

	Toast_SetUp("QUEST_LOOT_RECIEVED", true, questID, nil, nil, nil, nil, itemLink)
end

local function Enable()
	if C.db.profile.types.world.enabled then
		E:RegisterEvent("QUEST_TURNED_IN", QUEST_TURNED_IN)
		E:RegisterEvent("QUEST_LOOT_RECEIVED", QUEST_LOOT_RECEIVED)
	end
end

local function Disable()
	E:UnregisterEvent("QUEST_TURNED_IN")
	E:UnregisterEvent("QUEST_LOOT_RECEIVED")
end

local function Test()
	-- reward, Blood of Sargeras
	local _, link = C_Item.GetItemInfo(124124)
	if link then
		-- world quest, may not work
		local quests = C_TaskQuest.GetQuestsOnMap(1014)
		if not quests or #quests == 0 then
			quests = C_TaskQuest.GetQuestsOnMap(1015)
			if not quests or #quests == 0 then
				quests = C_TaskQuest.GetQuestsOnMap(1017)
				if not quests or #quests == 0 then
					quests = C_TaskQuest.GetQuestsOnMap(1018)
					if not quests or #quests == 0 then
						quests = C_TaskQuest.GetQuestsOnMap(1021)
						if not quests or #quests == 0 then
							quests = C_TaskQuest.GetQuestsOnMap(1024)
							if not quests or #quests == 0 then
								quests = C_TaskQuest.GetQuestsOnMap(1033)
								if not quests or #quests == 0 then
									quests = C_TaskQuest.GetQuestsOnMap(1096)
								end
							end
						end
					end
				end
			end
		end

		if quests then
			for _, quest in next, quests do
				if HaveQuestData(quest.questID) then
					if C_QuestLog.IsWorldQuest(quest.questID) then
						Toast_SetUp("WORLD_TEST", false, quest.questID, C_TaskQuest.GetQuestInfoByQuestID(quest.questID), 123456, 123456, C_QuestInfoSystem.GetQuestRewardCurrencies(quest.questID))
						Toast_SetUp("WORLD_TEST", true, quest.questID, "scenario", nil, nil, nil, link)

						return
					end
				end
			end
		end
	end
end

E:RegisterOptions("world", {
	enabled = true,
	dnd = false,
	sfx = true,
	vfx = true,
}, {
	name = L["TYPE_WORLD_QUEST"],
	get = function(info)
		return C.db.profile.types.world[info[#info]]
	end,
	set = function(info, value)
		C.db.profile.types.world[info[#info]] = value
	end,
	args = {
		enabled = {
			order = 1,
			type = "toggle",
			name = L["ENABLE"],
			set = function(_, value)
				C.db.profile.types.world.enabled = value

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

E:RegisterSystem("world", Enable, Disable, Test)
