local _, addon = ...;
local AS = addon.AS;

AS.QuestsReceivedFromPlayer = {};
AS.QuestAcceptConfirm = {};

local function handleQuestDetail()
	AS.QuestsReceivedFromPlayer = {};
	AS.QuestAcceptConfirm = {};

	if not (GetQuestID and UnitIsPlayer) then
		return;
	end

	local questID = GetQuestID();
	if questID and questID > 0 and UnitIsPlayer("npc") then
		AS.QuestsReceivedFromPlayer[questID] = true;
	end
end

local function handleQuestAcceptConfirm(arg1, arg2, arg3)
	local questTitle = type(arg2) == "string" and arg2 or nil;
	local questID = type(arg3) == "number" and arg3 or nil;

	AS.QuestAcceptConfirm.questID = questID;
	AS.QuestAcceptConfirm.questTitle = questTitle;
	AS.QuestAcceptConfirm.acceptedAt = GetTime and GetTime() or 0;
end

local function onEvent(self, event, ...)
	if event == AS.Events.PLAYER_ENTERING_WORLD then
		local isInitialLogin = ...;
		if isInitialLogin then
			AS.SendMessage(AS.Blue .. AS.Name .. " by PsyKzz." .. AS.EndColor);
			AS.SendMessage(AS.Blue .. AS.Name .. " loaded." .. AS.EndColor);
		end
		self:UnregisterEvent(event);
	elseif event == AS.Events.ADDON_LOADED then
		local addonName = ...;
		if addonName ~= "AutoShare" then
			return;
		end
		AutoShareDB = AS.ApplyDefaults(AutoShareDB);
		AS.RegisterSettings();
		self:UnregisterEvent(event);
	elseif event == AS.Events.QUEST_ACCEPTED then
		AS.HandleQuestAccepted(...);
	elseif event == AS.Events.QUEST_DETAIL then
		handleQuestDetail();
	elseif event == AS.Events.QUEST_ACCEPT_CONFIRM then
		handleQuestAcceptConfirm(...);
	elseif event == AS.Events.CHAT_MSG_ADDON then
		local prefix, message, channel = ...;
		if prefix == AS.Prefix and (channel == "PARTY" or channel == "RAID") then
			local questID = tonumber(message);
			if questID and questID > 0 then
				AS.SharedQuestAnnouncements[questID] = GetTime() + AS.AnnouncementTimeout;
			end
		end
	end
end

local registerAddonMessagePrefix = C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix or RegisterAddonMessagePrefix;
if registerAddonMessagePrefix then
	registerAddonMessagePrefix(AS.Prefix);
end

local frame = CreateFrame("Frame", "AS_Frame");
for _, eventName in pairs(AS.Events) do
	frame:RegisterEvent(eventName);
end
frame:SetScript("OnEvent", onEvent);
