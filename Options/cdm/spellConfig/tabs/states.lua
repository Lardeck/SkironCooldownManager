local SCM = select(2, ...)
local Options = SCM.Options
local CDMOptions = Options.CDM
local States = SCM.States
local CONSTANTS = SCM.Constants.GENERAL
local STANCES_BY_CLASS = SCM.Constants.CHARACTER.STANCES
local AceGUI = LibStub("AceGUI-3.0")

local effectOptions = {
	visibility = {
		name = "Visibility",
		defaultValue = "show",
	},
	desaturate = {
		name = "Desaturate",
		defaultEnabled = true,
	},
	glow = {
		name = "Glow Settings",
		subregionType = "glow",
	},
	border = {
		name = "Border Settings",
		subregionType = "border",
	},
	cooldown = {
		name = "Cooldown Swipe",
	},
}

local function SetDefaultRuleValues(rule, effectKey, iconConfig)
	local option = effectOptions[effectKey]

	if effectKey == "visibility" then
		rule.value = rule.value or option.defaultValue
	elseif effectKey == "desaturate" then
		if rule.enabled == nil then
			rule.enabled = option.defaultEnabled
		end
	elseif effectKey == "cooldown" then
		if rule.drawEdge == nil then
			rule.drawEdge = false
		end
		if rule.drawSwipe == nil then
			rule.drawSwipe = true
		end
		if rule.reverse == nil then
			rule.reverse = false
		end
		rule.edgeColor = rule.edgeColor or { r = 1, g = 0.7, b = 0, a = 1 }
		rule.swipeColor = rule.swipeColor or { r = 0, g = 0, b = 0, a = 0.7 }
	elseif effectKey == "glow" and not rule.subregion then
		rule.subregion = CONSTANTS.GLOBAL_GLOW_SUBREGION
	elseif option.subregionType and not rule.subregion then
		local subregions = iconConfig.subregionOptions and iconConfig.subregionOptions[option.subregionType]
		if subregions and subregions[1] then
			rule.subregion = 1
		end
	end
end

local function GetSortedStatesForIcon(buttonData, isBuffBar)
	if buttonData.isBuffIcon then
		return CONSTANTS.STATES_SORTED.buffIcon
	end

	local iconType = buttonData.iconType
	if not isBuffBar and buttonData.isCustom and iconType == "spell" then
		return CONSTANTS.STATES_SORTED.custom
	end

	return isBuffBar and CONSTANTS.STATES_SORTED.buffBar or CONSTANTS.STATES_SORTED[iconType] or CONSTANTS.STATES_SORTED.spell
end

local function GetUsedRuleChoices(rules, currentRule)
	local usedChoices = {}
	if not rules then
		return usedChoices
	end

	for _, rule in ipairs(rules) do
		if rule ~= currentRule and rule.state then
			local choice = rule.state == "stance" and rule.formID or rule.state
			usedChoices[choice] = true
		end
	end

	return usedChoices
end

local function GetRuleChoices(rules, currentRule, buttonData, isBuffBar)
	local usedChoices = GetUsedRuleChoices(rules, currentRule)
	local states, statesSorted = {}, {}
	local forms, formsSorted = {}, {}
	local selectedState = currentRule and currentRule.state
	local selectedFormID = selectedState == "stance" and currentRule.formID

	for _, stateKey in ipairs(GetSortedStatesForIcon(buttonData, isBuffBar)) do
		if stateKey == selectedState or not usedChoices[stateKey] then
			states[stateKey] = CONSTANTS.STATES[stateKey]
			tinsert(statesSorted, stateKey)
		end
	end

	local stances = STANCES_BY_CLASS[SCM.Utils.GetClass()]
	if stances then
		for _, stance in ipairs(stances) do
			local formID = stance.formID
			if formID == selectedFormID or not usedChoices[formID] then
				forms[formID] = stance.label
				tinsert(formsSorted, formID)
			end
		end
	end

	if selectedFormID and not forms[selectedFormID] then
		forms[selectedFormID] = "Unavailable Stance/Form (" .. selectedFormID .. ")"
		tinsert(formsSorted, selectedFormID)
	end

	if selectedState == "stance" or formsSorted[1] then
		states.stance = CONSTANTS.STATES.stance
		tinsert(statesSorted, "stance")
	end

	return states, statesSorted, forms, formsSorted
end

local function GetSubregionList(iconConfig, subregionType)
	local subregionOptions = iconConfig.subregionOptions and iconConfig.subregionOptions[subregionType]
	local subregions, subregionsSorted = {}, {}

	if subregionType == "glow" then
		subregions[CONSTANTS.GLOBAL_GLOW_SUBREGION] = "Global Glow"
		tinsert(subregionsSorted, CONSTANTS.GLOBAL_GLOW_SUBREGION)
	end

	if subregionOptions then
		for index, subregionData in ipairs(subregionOptions) do
			local name = (CONSTANTS.SUBREGIONS[subregionData.type] or "Subregion") .. " " .. index
			if subregionData.type == "glow" and subregionData.glowType then
				name = (CONSTANTS.GLOW_TYPES[subregionData.glowType] or subregionData.glowType) .. " " .. name
			end

			subregions[index] = name
			tinsert(subregionsSorted, index)
		end
	end

	return subregions, subregionsSorted
end

local function UpdateColorTable(color, r, g, b, a)
	color.r = r
	color.g = g
	color.b = b
	color.a = a
end

local function AddRuleValueControl(effectTabGroup, effectKey, iconConfig, rule, applyConfigUpdate, iconSettingsTabs, controlWidth)
	local option = effectOptions[effectKey]
	SetDefaultRuleValues(rule, effectKey, iconConfig)

	if effectKey == "visibility" then
		local valueDropdown = AceGUI:Create("Dropdown")
		valueDropdown:SetLabel("Value")
		valueDropdown:SetRelativeWidth(controlWidth)
		valueDropdown:SetList(CONSTANTS.VISIBILITY, CONSTANTS.VISIBILITY_SORTED)
		valueDropdown:SetValue(rule.value)
		valueDropdown:SetCallback("OnValueChanged", function(_, _, value)
			rule.value = value
			applyConfigUpdate()
			iconSettingsTabs:SelectByPath("state", effectKey)
		end)
		effectTabGroup:AddChild(valueDropdown)
	elseif effectKey == "desaturate" then
		local enabled = AceGUI:Create("CheckBox")
		enabled:SetLabel("Enabled")
		enabled:SetRelativeWidth(controlWidth)
		enabled:SetValue(rule.enabled)
		enabled:SetCallback("OnValueChanged", function(_, _, value)
			rule.enabled = value and true or false
			applyConfigUpdate()
		end)
		effectTabGroup:AddChild(enabled)
	elseif effectKey == "cooldown" then
		local drawSwipe = AceGUI:Create("CheckBox")
		drawSwipe:SetLabel("Draw Swipe")
		drawSwipe:SetRelativeWidth(0.25)
		drawSwipe:SetValue(rule.drawSwipe)
		drawSwipe:SetCallback("OnValueChanged", function(_, _, value)
			rule.drawSwipe = value and true or false
			applyConfigUpdate()
		end)
		effectTabGroup:AddChild(drawSwipe)

		local swipeColor = AceGUI:Create("ColorPicker")
		swipeColor:SetLabel("Swipe Color")
		swipeColor:SetRelativeWidth(controlWidth)
		swipeColor:SetHasAlpha(true)
		swipeColor:SetColor(rule.swipeColor.r, rule.swipeColor.g, rule.swipeColor.b, rule.swipeColor.a)
		swipeColor:SetCallback("OnValueChanged", function(_, _, r, g, b, a)
			UpdateColorTable(rule.swipeColor, r, g, b, a)
			applyConfigUpdate()
		end)
		effectTabGroup:AddChild(swipeColor)

		local drawEdge = AceGUI:Create("CheckBox")
		drawEdge:SetLabel("Draw Edge")
		drawEdge:SetRelativeWidth(0.25)
		drawEdge:SetValue(rule.drawEdge)
		drawEdge:SetCallback("OnValueChanged", function(_, _, value)
			rule.drawEdge = value and true or false
			applyConfigUpdate()
		end)
		effectTabGroup:AddChild(drawEdge)

		local reverse = AceGUI:Create("CheckBox")
		reverse:SetLabel("Reverse")
		reverse:SetRelativeWidth(0.25)
		reverse:SetValue(rule.reverse)
		reverse:SetCallback("OnValueChanged", function(_, _, value)
			rule.reverse = value and true or false
			applyConfigUpdate()
		end)
		effectTabGroup:AddChild(reverse)

		local edgeColor = AceGUI:Create("ColorPicker")
		edgeColor:SetLabel("Edge Color")
		edgeColor:SetRelativeWidth(0.25)
		edgeColor:SetHasAlpha(true)
		edgeColor:SetColor(rule.edgeColor.r, rule.edgeColor.g, rule.edgeColor.b, rule.edgeColor.a)
		edgeColor:SetCallback("OnValueChanged", function(_, _, r, g, b, a)
			UpdateColorTable(rule.edgeColor, r, g, b, a)
			applyConfigUpdate()
		end)
		effectTabGroup:AddChild(edgeColor)
	elseif option.subregionType then
		local subregionDropdown = AceGUI:Create("Dropdown")
		subregionDropdown:SetLabel(option.name)
		subregionDropdown:SetRelativeWidth(controlWidth)
		subregionDropdown:SetList(GetSubregionList(iconConfig, option.subregionType))
		subregionDropdown:SetValue(rule.subregion)
		subregionDropdown:SetCallback("OnValueChanged", function(_, _, value)
			rule.subregion = value
			applyConfigUpdate()
		end)
		effectTabGroup:AddChild(subregionDropdown)

		local subregionTargetDropdown = AceGUI:Create("Dropdown")
		subregionTargetDropdown:SetLabel("Target")
		subregionTargetDropdown:SetRelativeWidth(controlWidth)
		subregionTargetDropdown:SetList(CONSTANTS.SUBREGION_TARGETS, CONSTANTS.SUBREGION_TARGETS_SORTED)
		subregionTargetDropdown:SetValue(rule.subregionTargetType or "self")
		effectTabGroup:AddChild(subregionTargetDropdown)

		local targetEditBox = AceGUI:Create("EditBox")
		targetEditBox:SetLabel("Frame")
		targetEditBox:SetRelativeWidth(0.66)
		targetEditBox:SetText(rule.subregionTargetCustom or "")
		targetEditBox:SetDisabled((rule.subregionTargetType or "self") ~= "custom")
		effectTabGroup:AddChild(targetEditBox)
		Options.AddAnchorParentAutocomplete(targetEditBox, function(value)
			rule.subregionTargetCustom = value
			applyConfigUpdate()
		end)

		subregionTargetDropdown:SetCallback("OnValueChanged", function(_, _, value)
			rule.subregionTargetType = value
			targetEditBox:SetDisabled(value ~= "custom")
			applyConfigUpdate()
		end)
	end
end

local function AddEffectRule(iconSettingsTabs, stateType, container, rules, buttonData, iconConfig, rule, ruleIndex, applyConfigUpdate, isBuffBar)
	local isStance = rule.state == "stance"
	local controlWidth = isStance and 0.25 or 0.33
	local states, statesSorted, forms, formsSorted = GetRuleChoices(rules, rule, buttonData, isBuffBar)
	local stateDropdown = AceGUI:Create("Dropdown")
	stateDropdown:SetLabel("State")
	stateDropdown:SetRelativeWidth(controlWidth)
	stateDropdown:SetList(states, statesSorted)
	stateDropdown:SetValue(rule.state)
	stateDropdown:SetCallback("OnValueChanged", function(_, _, value)
		if value == rule.state then
			return
		end

		rule.state = value
		rule.formID = value == "stance" and formsSorted[1] or nil
		applyConfigUpdate()
		iconSettingsTabs:SelectByPath("state", stateType)
	end)
	container:AddChild(stateDropdown)

	if isStance then
		local formDropdown = AceGUI:Create("Dropdown")
		formDropdown:SetLabel(CONSTANTS.STATES.stance)
		formDropdown:SetRelativeWidth(controlWidth)
		formDropdown:SetList(forms, formsSorted)
		formDropdown:SetValue(rule.formID)
		formDropdown:SetCallback("OnValueChanged", function(_, _, value)
			rule.formID = value
			applyConfigUpdate()
			iconSettingsTabs:SelectByPath("state", stateType)
		end)
		container:AddChild(formDropdown)
	end

	AddRuleValueControl(container, stateType, iconConfig, rule, applyConfigUpdate, iconSettingsTabs, controlWidth)

	local elseIf = AceGUI:Create("CheckBox")
	elseIf:SetLabel("Else If")
	elseIf:SetRelativeWidth(stateType == "cooldown" and 0.25 or controlWidth)
	elseIf:SetValue(rule.elseIf)
	elseIf:SetDisabled(ruleIndex == 1)
	elseIf:SetCallback("OnValueChanged", function(_, _, value)
		rule.elseIf = value or nil
		applyConfigUpdate()
	end)
	container:AddChild(elseIf)

	local moveUp = AceGUI:Create("Button")
	moveUp:SetText("Move Up")
	moveUp:SetRelativeWidth(0.33)
	moveUp:SetDisabled(ruleIndex == 1)
	moveUp:SetCallback("OnClick", function()
		local previousRule = rules[ruleIndex - 1]
		rules[ruleIndex - 1] = rule
		rules[ruleIndex] = previousRule
		rules[1].elseIf = nil
		applyConfigUpdate()
		iconSettingsTabs:SelectByPath("state", stateType)
	end)
	container:AddChild(moveUp)

	local moveDown = AceGUI:Create("Button")
	moveDown:SetText("Move Down")
	moveDown:SetRelativeWidth(0.33)
	moveDown:SetDisabled(ruleIndex == #rules)
	moveDown:SetCallback("OnClick", function()
		local nextRule = rules[ruleIndex + 1]
		rules[ruleIndex + 1] = rule
		rules[ruleIndex] = nextRule
		rules[1].elseIf = nil
		applyConfigUpdate()
		iconSettingsTabs:SelectByPath("state", stateType)
	end)
	container:AddChild(moveDown)

	local remove = AceGUI:Create("Button")
	remove:SetText("Remove")
	remove:SetRelativeWidth(0.33)
	remove:SetCallback("OnClick", function()
		tremove(rules, ruleIndex)
		if rules[1] then
			rules[1].elseIf = nil
		end

		States.PruneEffectRules(iconConfig, stateType)
		applyConfigUpdate()
		iconSettingsTabs:SelectByPath("state", stateType)
	end)
	container:AddChild(remove)

	if stateType == "visibility" and not buttonData.isCustom and (isBuffBar or buttonData.isBuffIcon) and rule.value == "show" and (rule.state == "always" or rule.state == "inactive") then
		local optionKey = isBuffBar and "disableBuffBarHideWhenInactive" or "hideBuffsWhenInactive"
		if not SCM.db.profile.options[optionKey] then
			local category = isBuffBar and "Buff Bars" or "Buff Icons"
			local warning = AceGUI:Create("Label")
			warning:SetFullWidth(true)
			warning:SetText(string.format("|cffffcc00This buff will still hide while inactive. Enable 'Disable \"Hide When Inactive\" (%s)' under Global Settings > Auras.|r", category))
			container:AddChild(warning)
		end
	end
end

local function AddEffectOptions(iconSettingsTabs, stateType, container, buttonData, iconConfig, applyConfigUpdate, isBuffBar)
	local effectConfig = iconConfig.effectRules and iconConfig.effectRules[stateType]
	local rules = effectConfig and effectConfig.rules

	if rules and #rules > 0 then
		for ruleIndex, rule in ipairs(rules) do
			if ruleIndex > 1 then
				local separator = AceGUI:Create("Heading")
				separator:SetText("")
				separator:SetRelativeWidth(1)
				container:AddChild(separator)
			end
			AddEffectRule(iconSettingsTabs, stateType, container, rules, buttonData, iconConfig, rule, ruleIndex, applyConfigUpdate, isBuffBar)
		end

		local separator = AceGUI:Create("Heading")
		separator:SetText("")
		separator:SetRelativeWidth(1)
		container:AddChild(separator)
	end

	local _, availableStates, _, availableForms = GetRuleChoices(rules, nil, buttonData, isBuffBar)
	local ruleState = availableStates[1]
	local addRule = AceGUI:Create("Button")
	addRule:SetText("Add Rule")
	addRule:SetRelativeWidth(0.33)
	addRule:SetDisabled(not ruleState)
	addRule:SetCallback("OnClick", function()
		if not ruleState then
			return
		end

		iconConfig.effectRules = iconConfig.effectRules or {}

		local targetEffectConfig = iconConfig.effectRules[stateType]
		if not targetEffectConfig then
			targetEffectConfig = {
				rules = {},
			}
			iconConfig.effectRules[stateType] = targetEffectConfig
		end

		local targetRules = targetEffectConfig.rules
		if not targetRules then
			targetRules = {}
			targetEffectConfig.rules = targetRules
		end

		local rule = {
			state = ruleState,
			formID = ruleState == "stance" and availableForms[1] or nil,
		}

		SetDefaultRuleValues(rule, stateType, iconConfig)
		tinsert(targetRules, rule)
		applyConfigUpdate()
		iconSettingsTabs:SelectByPath("state", stateType)
	end)
	container:AddChild(addRule)
end

function CDMOptions.CreateStateTabSettings(iconSettingsTabs, buttonFrame, buttonData, iconConfig, anchorIndex, mode, isGlobal, isBuffBar, stateType)
	if not effectOptions[stateType] then
		return
	end

	local function ApplyConfigUpdate()
		CDMOptions.ApplyIconConfigUpdate(buttonFrame, buttonData, anchorIndex, mode, isGlobal, isBuffBar, true)
	end

	local rootGroup = AceGUI:Create("SimpleGroup")
	rootGroup:SetLayout("fill")
	rootGroup:SetFullWidth(true)
	rootGroup:SetFullHeight(true)
	iconSettingsTabs:AddChild(rootGroup)

	local scrollFrame = AceGUI:Create("ScrollFrame")
	scrollFrame:SetLayout("flow")
	scrollFrame:SetFullWidth(true)
	scrollFrame:SetFullHeight(true)
	rootGroup:AddChild(scrollFrame)

	AddEffectOptions(iconSettingsTabs, stateType, scrollFrame, buttonData, iconConfig, ApplyConfigUpdate, isBuffBar)
end
