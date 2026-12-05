local SCM = select(2, ...)
local Options = SCM.Options
local CDMOptions = Options.CDM
local AceGUI = LibStub("AceGUI-3.0")

local function AddIconColorOptions(iconSettingsTabs, iconSettings, scrollFrame, buttonFrame, buttonData, buttonConfig, anchorIndex, mode, isGlobal, isBuffBar)
	if buttonData.isCustom and buttonData.iconType == "spell" then
		local colorOptions = AceGUI:Create("InlineGroup")
		colorOptions:SetLayout("flow")
		colorOptions:SetFullWidth(true)
		iconSettingsTabs:AddChild(colorOptions)

		local function AddColorOption(label, key)
			local option = AceGUI:Create("CheckBox")
			option:SetLabel(label)
			option:SetRelativeWidth(0.5)
			option:SetValue(buttonConfig[key])
			option:SetCallback("OnValueChanged", function(_, _, value)
				buttonConfig[key] = value or nil
				if key == "showOutOfRange" then
					C_Spell.EnableSpellRangeCheck(buttonData.spellID, value)
				end
				CDMOptions.ApplyIconConfigUpdate(buttonFrame, buttonData, anchorIndex, mode, isGlobal, isBuffBar)
			end)
			colorOptions:AddChild(option)
		end

		AddColorOption("Show Not Usable", "showNotUsable")
		AddColorOption("Show Out Of Resources", "showOutOfResources")
		AddColorOption("Show Out Of Range", "showOutOfRange")
	else
		CDMOptions.ShowIconSettingsMessage(iconSettingsTabs, iconSettingsTabs, "|TInterface\\common\\help-i:40:40:0:0|tNothing to see here yet.")
	end
end

local function AddIconTextOptions(iconSettingsTabs, iconSettings, scrollFrame, buttonFrame, buttonData, buttonConfig, anchorIndex, mode, isGlobal, isBuffBar)
	if buttonData.isCustom and (buttonData.iconType == "item" or buttonData.iconType == "spell") then
		local textOptions = AceGUI:Create("InlineGroup")
		textOptions:SetLayout("flow")
		textOptions:SetFullWidth(true)
		textOptions:SetTitle("Text")
		iconSettingsTabs:AddChild(textOptions)

		if buttonData.iconType == "item" then
			local showCraftQuality = AceGUI:Create("CheckBox")
			showCraftQuality:SetLabel("Show Craft Quality")
			showCraftQuality:SetRelativeWidth(0.5)
			showCraftQuality:SetValue(buttonConfig.showCraftQuality)
			showCraftQuality:SetCallback("OnValueChanged", function(self, event, value)
				buttonConfig.showCraftQuality = value or nil
				CDMOptions.ApplyIconConfigUpdate(buttonFrame, buttonData, anchorIndex, mode, isGlobal, isBuffBar)
			end)
			textOptions:AddChild(showCraftQuality)

			local hideStackText = AceGUI:Create("CheckBox")
			hideStackText:SetLabel("Hide Count")
			hideStackText:SetRelativeWidth(0.5)
			hideStackText:SetValue(buttonConfig.hideStackText)
			hideStackText:SetCallback("OnValueChanged", function(self, event, value)
				buttonConfig.hideStackText = value or nil
				CDMOptions.ApplyIconConfigUpdate(buttonFrame, buttonData, anchorIndex, mode, isGlobal, isBuffBar)
			end)
			textOptions:AddChild(hideStackText)
		elseif buttonData.iconType == "spell" then
			local forceShowCharges = AceGUI:Create("CheckBox")
			forceShowCharges:SetLabel("Force Show Charges")
			forceShowCharges:SetRelativeWidth(0.5)
			forceShowCharges:SetValue(buttonConfig.forceShowCharges)
			forceShowCharges:SetCallback("OnValueChanged", function(self, event, value)
				buttonConfig.forceShowCharges = value
				CDMOptions.ApplyIconConfigUpdate(buttonFrame, buttonData, anchorIndex, mode, isGlobal, isBuffBar)
			end)
			textOptions:AddChild(forceShowCharges)
		end
	end
end

function CDMOptions.CreateDisplayTabSettings(iconSettingsTabs, iconSettings, scrollFrame, buttonFrame, buttonData, iconConfig, anchorIndex, mode, isGlobal, isBuffBar)
	AddIconColorOptions(iconSettingsTabs, iconSettings, scrollFrame, buttonFrame, buttonData, iconConfig, anchorIndex, mode, isGlobal, isBuffBar)
	AddIconTextOptions(iconSettingsTabs, iconSettings, scrollFrame, buttonFrame, buttonData, iconConfig, anchorIndex, mode, isGlobal, isBuffBar)
end
