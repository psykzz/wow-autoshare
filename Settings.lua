local _, addon = ...;
local AS = addon.AS;

local function registerModernSettings()
	local category, layout = Settings.RegisterVerticalLayoutCategory("AutoShare");

	local function registerCheckbox(key, label, tooltip)
		local setting = Settings.RegisterProxySetting(
			category,
			"AUTOSHARE_" .. string.upper(key),
			Settings.VarType.Boolean,
			label,
			AS.Defaults[key],
			function()
				return AutoShareDB[key];
			end,
			function(value)
				AutoShareDB[key] = value;
			end
		);
		Settings.CreateCheckbox(category, setting, tooltip);
	end

	registerCheckbox("enabled", "Enable AutoShare", "Automatically share newly accepted shareable quests.");
	registerCheckbox("disableInGroups", "Disable in groups", "Do not share quests while in a party.");
	registerCheckbox("disableInRaids", "Disable in raids", "Do not share quests while in a raid.");
	registerCheckbox("disableAtMaxLevel", "Disable at max level", "Do not share quests when your character is at the maximum level.");

	if layout and CreateSettingsListSectionHeaderInitializer then
		layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Quest types"));
	end
	registerCheckbox("shareNormal", "Share normal quests", "Share quests with normal repeat frequency.");
	registerCheckbox("shareDaily", "Share daily quests", "Share quests marked as daily.");
	registerCheckbox("shareWeekly", "Share weekly quests", "Share quests marked as weekly.");

	Settings.RegisterAddOnCategory(category);
end

local function registerLegacySettings()
	local panel = CreateFrame("Frame");
	panel.name = "AutoShare";

	local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge");
	title:SetPoint("TOPLEFT", 16, -16);
	title:SetText("AutoShare");

	local function createCheckbox(key, label, tooltip, offsetY)
		local checkbox = CreateFrame("CheckButton", "AS_Options_" .. key, panel, "InterfaceOptionsCheckButtonTemplate");
		checkbox:SetPoint("TOPLEFT", 16, offsetY);
		checkbox.Text:SetText(label);
		checkbox.tooltipText = tooltip;
		checkbox:SetChecked(AutoShareDB[key]);
		checkbox:SetScript("OnClick", function(self)
			AutoShareDB[key] = self:GetChecked() and true or false;
		end);
		return checkbox;
	end

	createCheckbox("enabled", "Enable AutoShare", "Automatically share newly accepted shareable quests.", -48);
	createCheckbox("disableInGroups", "Disable in groups", "Do not share quests while in a party.", -78);
	createCheckbox("disableInRaids", "Disable in raids", "Do not share quests while in a raid.", -108);
	createCheckbox("disableAtMaxLevel", "Disable at max level", "Do not share quests at maximum level.", -138);
	createCheckbox("shareNormal", "Share normal quests", "Share quests with normal repeat frequency.", -178);
	createCheckbox("shareDaily", "Share daily quests", "Share quests marked as daily.", -208);
	createCheckbox("shareWeekly", "Share weekly quests", "Share quests marked as weekly.", -238);

	InterfaceOptions_AddCategory(panel);
end

function AS.RegisterSettings()
	if Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnCategory
		and Settings.RegisterProxySetting and Settings.CreateCheckbox then
		registerModernSettings();
	elseif InterfaceOptions_AddCategory then
		registerLegacySettings();
	end
end
