local _, addon = ...;
local AS = addon.AS;

AS.Name = "Auto Quest Sharing";
AS.Blue = "|c000099ff";
AS.EndColor = "|r";
AS.Prefix = "AutoShare";
AS.AnnouncementTimeout = 60;
AS.AcceptConfirmTimeout = 10;

AS.Defaults = {
	enabled = true,
	disableInGroups = false,
	disableInRaids = false,
	disableAtMaxLevel = false,
	shareNormal = true,
	shareDaily = true,
	shareWeekly = true,
};

AutoShareDB = type(AutoShareDB) == "table" and AutoShareDB or {};

function AS.ApplyDefaults(database)
	if type(database) ~= "table" then
		database = {};
	end
	for key, defaultValue in pairs(AS.Defaults) do
		if type(database[key]) ~= "boolean" then
			database[key] = defaultValue;
		end
	end
	return database;
end

AutoShareDB = AS.ApplyDefaults(AutoShareDB);

AS.Events = {
	PLAYER_ENTERING_WORLD = "PLAYER_ENTERING_WORLD",
	ADDON_LOADED = "ADDON_LOADED",
	QUEST_ACCEPTED = "QUEST_ACCEPTED",
	QUEST_DETAIL = "QUEST_DETAIL",
	QUEST_ACCEPT_CONFIRM = "QUEST_ACCEPT_CONFIRM",
	CHAT_MSG_ADDON = "CHAT_MSG_ADDON",
};

function AS.SendMessage(message)
	if print then
		print(tostring(message));
	elseif DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
		DEFAULT_CHAT_FRAME:AddMessage(tostring(message));
	end
end

function AS.IsInGroup()
	if IsInGroup then
		return IsInGroup();
	end
	if GetNumGroupMembers then
		return GetNumGroupMembers() > 0;
	end

	local partyMembers = GetNumPartyMembers and GetNumPartyMembers() or 0;
	local raidMembers = GetNumRaidMembers and GetNumRaidMembers() or 0;
	return partyMembers > 0 or raidMembers > 0;
end

function AS.IsSecret(value)
	return issecretvalue and issecretvalue(value);
end

function AS.IsMaxLevel()
	local level = UnitLevel and UnitLevel("player");
	if AS.IsSecret(level) or type(level) ~= "number" then
		return false;
	end

	local maxLevel;
	if GetMaxLevelForPlayerExpansion then
		maxLevel = GetMaxLevelForPlayerExpansion();
	elseif GetMaxLevelForLatestExpansion then
		maxLevel = GetMaxLevelForLatestExpansion();
	elseif MAX_PLAYER_LEVEL then
		maxLevel = MAX_PLAYER_LEVEL;
	end
	if AS.IsSecret(maxLevel) or type(maxLevel) ~= "number" then
		return false;
	end
	return level >= maxLevel;
end

function AS.IsSharingEnabled()
	if not (AutoShareDB and AutoShareDB.enabled) then
		return false;
	end
	if AutoShareDB.disableAtMaxLevel and AS.IsMaxLevel() then
		return false;
	end
	if IsInRaid and IsInRaid() then
		return not AutoShareDB.disableInRaids;
	end
	if AS.IsInGroup() then
		return not AutoShareDB.disableInGroups;
	end
	return true;
end

function AS.GetQuestFrequency(questIndex, questID)
	if C_QuestLog and C_QuestLog.GetQuestFrequency then
		local frequency = C_QuestLog.GetQuestFrequency(questID);
		if not AS.IsSecret(frequency) and type(frequency) == "number" then
			if Enum and Enum.QuestFrequency then
				if frequency == Enum.QuestFrequency.Daily then
					return "daily";
				elseif frequency == Enum.QuestFrequency.Weekly then
					return "weekly";
				end
			elseif frequency == 1 then
				return "daily";
			elseif frequency == 2 then
				return "weekly";
			end
		end
	end

	if questIndex and questIndex > 0 and SelectQuestLogEntry then
		local previousIndex = GetQuestLogSelection and GetQuestLogSelection();
		SelectQuestLogEntry(questIndex);
		if QuestIsWeekly and QuestIsWeekly() then
			if previousIndex and previousIndex > 0 then
				SelectQuestLogEntry(previousIndex);
			end
			return "weekly";
		elseif QuestIsDaily and QuestIsDaily() then
			if previousIndex and previousIndex > 0 then
				SelectQuestLogEntry(previousIndex);
			end
			return "daily";
		end
		if previousIndex and previousIndex > 0 then
			SelectQuestLogEntry(previousIndex);
		end
	end
	return "normal";
end

function AS.IsQuestTypeEnabled(questIndex, questID)
	local questFrequency = AS.GetQuestFrequency(questIndex, questID);
	if questFrequency == "daily" then
		return AutoShareDB.shareDaily;
	elseif questFrequency == "weekly" then
		return AutoShareDB.shareWeekly;
	end
	return AutoShareDB.shareNormal;
end

function AS.GetQuestTitle(questID)
	if C_QuestLog and C_QuestLog.GetTitleForQuestID then
		return C_QuestLog.GetTitleForQuestID(questID);
	end

	local questIndex;
	if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
		questIndex = C_QuestLog.GetLogIndexForQuestID(questID);
	elseif GetQuestLogIndexByID then
		questIndex = GetQuestLogIndexByID(questID);
	end
	if questIndex and questIndex > 0 and GetQuestLogTitle then
		return GetQuestLogTitle(questIndex);
	end
end
