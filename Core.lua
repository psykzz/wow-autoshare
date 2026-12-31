local _, addon = ...;
local AS = addon.AS;

AS.SharedQuestAnnouncements = {};

function AS.AnnounceSharedQuest(questID)
	if not questID or not AS.IsInGroup() then
		return;
	end

	local sendAddonMessage = C_ChatInfo and C_ChatInfo.SendAddonMessage or SendAddonMessage;
	if not sendAddonMessage then
		return;
	end

	local isRaid = (IsInRaid and IsInRaid()) or (GetNumRaidMembers and GetNumRaidMembers() > 0);
	sendAddonMessage(AS.Prefix, tostring(questID), isRaid and "RAID" or "PARTY");
end

function AS.ShareQuestModern(questID)
	if not questID then
		return false;
	end
	if not (C_QuestLog and C_QuestLog.IsPushableQuest and C_QuestLog.SetSelectedQuest and QuestLogPushQuest) then
		return false;
	end
	if not C_QuestLog.IsPushableQuest(questID) then
		return false;
	end

	local previousQuest = C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest();
	C_QuestLog.SetSelectedQuest(questID);
	AS.AnnounceSharedQuest(questID);
	QuestLogPushQuest();
	if previousQuest and previousQuest > 0 and C_QuestLog.SetSelectedQuest then
		C_QuestLog.SetSelectedQuest(previousQuest);
	end
	return true;
end

function AS.ShareQuestLegacy(questIndex, questID)
	if (not questIndex or questIndex == 0) and questID then
		if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
			questIndex = C_QuestLog.GetLogIndexForQuestID(questID);
		elseif GetQuestLogIndexByID then
			questIndex = GetQuestLogIndexByID(questID);
		end
	end
	if not questIndex or questIndex == 0 then
		return false;
	end
	if not (SelectQuestLogEntry and GetQuestLogPushable and QuestLogPushQuest) then
		return false;
	end

	local previousIndex = GetQuestLogSelection and GetQuestLogSelection();
	SelectQuestLogEntry(questIndex);
	local canPush = GetQuestLogPushable();
	if canPush then
		AS.AnnounceSharedQuest(questID);
		QuestLogPushQuest();
	end
	if previousIndex and previousIndex > 0 and SelectQuestLogEntry then
		SelectQuestLogEntry(previousIndex);
	end
	return canPush;
end

local buildInterface = GetBuildInfo and select(4, GetBuildInfo());
AS.IsForever = (buildInterface == 16001) or (WOW_PROJECT_CAMELOT and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT);
AS.IsRetail = (WOW_PROJECT_ID and WOW_PROJECT_MAINLINE and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE);
AS.IsClassic = not (AS.IsRetail or AS.IsForever);

local hasModernAPI = C_QuestLog and C_QuestLog.IsPushableQuest and C_QuestLog.SetSelectedQuest and QuestLogPushQuest;
local hasLegacyAPI = SelectQuestLogEntry and GetQuestLogPushable and QuestLogPushQuest;
if not hasModernAPI and not hasLegacyAPI then
	AS.SendMessage(AS.Blue .. AS.Name .. ": quest sharing APIs are unavailable on this client." .. AS.EndColor);
end

function AS.HandleQuestAccepted(arg1, arg2)
	if not AS.IsSharingEnabled() or not AS.IsInGroup() then
		return;
	end

	local questIndex, questID;
	if type(arg2) == "number" and arg2 > 0 then
		questIndex = arg1;
		questID = arg2;
	elseif type(arg1) == "number" and arg1 > 0 then
		questID = arg1;
		questIndex = arg1;
	end

	if questID and not AS.IsQuestTypeEnabled(questIndex, questID) then
		return;
	end
	if questID then
		if AS.QuestsReceivedFromPlayer[questID] then
			AS.QuestsReceivedFromPlayer[questID] = nil;
			return;
		end

		local now = GetTime and GetTime() or 0;
		if AS.QuestAcceptConfirm.acceptedAt
			and now - AS.QuestAcceptConfirm.acceptedAt >= 0
			and now - AS.QuestAcceptConfirm.acceptedAt < AS.AcceptConfirmTimeout
			and ((AS.QuestAcceptConfirm.questID and AS.QuestAcceptConfirm.questID == questID)
				or (AS.QuestAcceptConfirm.questTitle
					and AS.GetQuestTitle(questID) == AS.QuestAcceptConfirm.questTitle)) then
			AS.QuestAcceptConfirm = {};
			return;
		end

		local expiresAt = AS.SharedQuestAnnouncements[questID];
		AS.SharedQuestAnnouncements[questID] = nil;
		if expiresAt and expiresAt > GetTime() then
			return;
		end
	end

	if AS.IsClassic then
		if not AS.ShareQuestLegacy(questIndex, questID) and questID then
			AS.ShareQuestModern(questID);
		end
	else
		if not (questID and AS.ShareQuestModern(questID)) then
			AS.ShareQuestLegacy(questIndex, questID);
		end
	end
end
