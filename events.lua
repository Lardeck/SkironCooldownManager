local addonName, SCM = ...
local eventFrame
local registeredEvents = {}

local SCMLDB = LibStub("LibDataBroker-1.1"):NewDataObject(addonName, {
	type = "data source",
	text = addonName,
	icon = "Interface/AddOns/SkironCooldownManager/Media/Logo.png",
	OnClick = function(_, button)
		if button == "LeftButton" then
			SCM:ToggleOptions()
		end
	end,
})

function SCM:RegisterEvent(event)
	if not registeredEvents[event] then
		registeredEvents[event] = true
		eventFrame:RegisterEvent(event)
	end
end

function SCM:UnregisterEvent(event)
	if registeredEvents[event] then
		registeredEvents[event] = nil
		eventFrame:UnregisterEvent(event)
	end
end

function SCM:PLAYER_ENTERING_WORLD(isInitialLogin, isReload)
	if isInitialLogin or isReload then
		SCM.build = select(4, GetBuildInfo())
		SCM.options = SCM.db.profile.options

		SCM.PrepareCooldownViewerData()
		SCM:InitializeAllAnchorFrames()
		SCM:ApplyOptions()
		SCM:ApplyGroupLootAnchor()

		SCM:SetHooks()
		SCM.RefreshCooldownViewerLayout()

		eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
		eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
		eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
		eventFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
		eventFrame:RegisterEvent("SPELL_UPDATE_CHARGES")
		eventFrame:RegisterEvent("SPELL_UPDATE_USES")
		eventFrame:RegisterEvent("SPELL_UPDATE_USABLE")
		eventFrame:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
		eventFrame:RegisterEvent("SPELL_RANGE_CHECK_UPDATE")
		eventFrame:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW")
		eventFrame:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE")
		eventFrame:RegisterEvent("COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED")
		eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
		eventFrame:RegisterEvent("TRAIT_CONFIG_UPDATED")
		eventFrame:RegisterEvent("LEARNED_SPELL_IN_SKILL_LINE")
		eventFrame:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED")
		eventFrame:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
		eventFrame:RegisterEvent("UI_SCALE_CHANGED")
		eventFrame:RegisterEvent("DISPLAY_SIZE_CHANGED")
		eventFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
		eventFrame:RegisterEvent("CVAR_UPDATE")
		eventFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")

		if SCM.isForever then
			eventFrame:RegisterUnitEvent("PLAYER_SPECIALIZATION_CHANGED", "player")
		else
			eventFrame:RegisterEvent("PLAYER_PVP_TALENT_UPDATE")
		end

		SCM.initialized = true
		SCM.InCombatLockdown = InCombatLockdown()
		SCM.Callbacks:Fire("SCM_Ready")
		SCM.CheckForDisabledCooldowns()

		LibStub("LibDBIcon-1.0"):Register(addonName, SCMLDB, SCM.options.minimapButton)
	elseif self.isInInstance ~= IsInInstance() then
		SCM.RefreshCooldownViewerData(false, true)
	end

	self.isInInstance = IsInInstance()
	self.refreshEquipmentSlotIcons = true
end

function SCM:BAG_UPDATE_DELAYED()
	if SCM.CustomIcons.UpdateItemCountText() then
		SCM:ApplyAnchorGroupByIconType("item")
	end

	if self.refreshEquipmentSlotIcons and not self.InCombatLockdown then
		self.refreshEquipmentSlotIcons = nil
		C_Timer.After(0, function()
			SCM.CustomIcons.CreateIcons(SCM.customConfig.slotConfig, false, "slot")
			SCM.CustomIcons.CreateIcons(SCM.globalCustomConfig.slotConfig, true, "slot")
			SCM:ApplyAnchorGroupByIconType("slot")
		end)
	end
end

function SCM:ITEM_DATA_LOAD_RESULT(itemID, success)
	local requestedItemIDs = SCM.Cache.customIconRequests.requestedItemIDs
	if not requestedItemIDs or not requestedItemIDs[itemID] then
		return
	end
	requestedItemIDs[itemID] = nil
	if not next(requestedItemIDs) then
		SCM:UnregisterEvent("ITEM_DATA_LOAD_RESULT")
	end

	if success then
		SCM.CustomIcons.CreateItemIcon(itemID)
	end
end

function SCM:ACTIONBAR_SLOT_CHANGED(actionSlot)
	local actionType, itemID = GetActionInfo(actionSlot)
	if actionType ~= "item" or not itemID then
		return
	end

	SCM.CustomIcons.UpdateItemCountForItemID(itemID)
end

function SCM:UNIT_SPELLCAST_SUCCEEDED(_, _, spellID)
	SCM:ApplySuccessfulCastBySpellID(spellID)
end

local isSpellCooldownUpdateThrottled = false
local isAllSpellCooldownsPending = false
local pendingSpellCooldownIDs = {}

local function OnSpellCooldownUpdateThrottleTick()
	isSpellCooldownUpdateThrottled = false

	local pendingSpellIDs = isAllSpellCooldownsPending and SCM.Cache.cachedCustomSpellEntriesBySpellID or pendingSpellCooldownIDs
	isAllSpellCooldownsPending = false
	SCM:UpdateCustomCooldowns(pendingSpellIDs)
	wipe(pendingSpellCooldownIDs)
end

local function QueueCooldownUpdate()
	if isSpellCooldownUpdateThrottled then
		return
	end

	isSpellCooldownUpdateThrottled = true
	C_Timer.After(0.1, OnSpellCooldownUpdateThrottleTick)
end

function SCM:SPELL_UPDATE_COOLDOWN(spellID, baseSpellID)
	if spellID then
		pendingSpellCooldownIDs[spellID] = true
		if baseSpellID then
			pendingSpellCooldownIDs[baseSpellID] = true
		end
	else
		isAllSpellCooldownsPending = true
	end
	QueueCooldownUpdate()
end

function SCM:SPELL_UPDATE_USABLE()
	SCM.CustomIcons.UpdateSpellUsability()
	SCM.States.UpdateSpellUsability()
end

function SCM:UPDATE_SHAPESHIFT_FORM()
	self:RequestLayoutUpdate(SCM.States, SCM.States.UpdateStance)
end

function SCM:SPELL_RANGE_CHECK_UPDATE(spellID, isInRange, checksRange)
	SCM.CustomIcons.UpdateSpellRange(spellID, isInRange, checksRange)
end

function SCM:SPELL_UPDATE_CHARGES()
	SCM:ApplyAnchorGroupByIconTypes(false, nil, "spell")
end

function SCM:SPELL_UPDATE_USES(spellID, baseSpellID)
	SCM.CustomIcons.UpdateSpellUses(spellID, baseSpellID)
end

function SCM:SPELL_ACTIVATION_OVERLAY_GLOW_SHOW(spellID, ...)
	SCM.CustomIcons.UpdateSpellGlow(spellID, "SHOW")
end

function SCM:SPELL_ACTIVATION_OVERLAY_GLOW_HIDE(spellID)
	SCM.CustomIcons.UpdateSpellGlow(spellID, "HIDE")
end

function SCM:PLAYER_EQUIPMENT_CHANGED()
	if self.initialized and self.InCombatLockdown then
		self.refreshEquipmentSlotIcons = true
		return
	end

	self.refreshEquipmentSlotIcons = nil
	SCM:CreateAllCustomIcons("slot")
	SCM:ApplyAnchorGroupByIconType("slot")
end

function SCM:PLAYER_EQUIPED_SPELLS_CHANGED()
	C_Timer.After(1, function()
		SCM:CreateAllCustomIcons("slot")
		SCM:ApplyAnchorGroupByIconType("slot")
	end)

	eventFrame:UnregisterEvent("PLAYER_EQUIPED_SPELLS_CHANGED")
end

local spellRefreshPending

local function RefreshSpells()
	if not spellRefreshPending or SCM.InCombatLockdown then
		return
	end

	spellRefreshPending = nil
	SCM.RefreshCooldownViewerData(true)
end

local function QueueSpellRefresh()
	if spellRefreshPending then
		return
	end

	spellRefreshPending = true
	if not SCM.InCombatLockdown then
		C_Timer.After(0.5, RefreshSpells)
	end
end

function SCM:PLAYER_REGEN_DISABLED()
	self.InCombatLockdown = true
end
function SCM:PLAYER_REGEN_ENABLED()
	self.InCombatLockdown = nil
	SCM.CustomIcons.ApplyPendingVisibilityDrivers()

	if not self.appliedOptions then
		spellRefreshPending = nil
		self:ApplyOptions()
		SCM.RefreshCooldownViewerData()
		return
	end

	if spellRefreshPending then
		self.refreshEquipmentSlotIcons = nil
		RefreshSpells()
	elseif self.refreshEquipmentSlotIcons then
		self:PLAYER_EQUIPMENT_CHANGED()
	end
	QueueCooldownUpdate()

	if self.SCMRefreshMatchedBuffBarWidths then
		self.SCMRefreshMatchedBuffBarWidths = nil
		self:ApplyBuffBarCDManagerConfig()
	end
end

function SCM:EDIT_MODE_LAYOUTS_UPDATED()
	if not self.appliedOptions then
		self:ApplyOptions()
	end
	SCM.RefreshCooldownViewerData(false, true)
end

SCM.TRAIT_CONFIG_UPDATED = QueueSpellRefresh
SCM.PLAYER_PVP_TALENT_UPDATE = QueueSpellRefresh
SCM.LEARNED_SPELL_IN_SKILL_LINE = QueueSpellRefresh

function SCM:ACTIVE_PLAYER_SPECIALIZATION_CHANGED()
	C_Timer.After(0.5, function()
		SCM:RunLayoutBatch(SCM.ResetCooldownViewer, SCM)
	end)
end

function SCM:PLAYER_SPECIALIZATION_CHANGED()
	C_Timer.After(0.5, function()
		SCM:RunLayoutBatch(SCM.ResetCooldownViewer, SCM)
	end)
end

local function RefreshPixelPerfectLayout()
	SCM:InvalidatePixelPerfectCache()
	SCM:ApplyAllCDManagerConfigs()
end

function SCM:UI_SCALE_CHANGED()
	RefreshPixelPerfectLayout()
end

function SCM:DISPLAY_SIZE_CHANGED()
	RefreshPixelPerfectLayout()
end

function SCM:CVAR_UPDATE(cvarName)
	if cvarName == "uiScale" then
		RefreshPixelPerfectLayout()
	elseif cvarName == "cursorSizePreferred" and SCM_Cursor then
		SCM_Cursor:UpdateSize()
	end
end

function SCM:COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED(baseSpellID, overrideSpellID)
	local cooldown = C_Spell.GetSpellCooldown(baseSpellID)
	if not (cooldown and cooldown.isActive) then
		cooldown = nil
	end

	SCM.Cooldowns.UpdateRegularChildrenForSpellOverride(baseSpellID, overrideSpellID, cooldown)
end

function SCM:SPELL_DATA_LOAD_RESULT(spellID, success)
	local requestedSpellIDs = SCM.Cache.customIconRequests.requestedSpellIDs
	if not requestedSpellIDs or not requestedSpellIDs[spellID] then
		return
	end
	requestedSpellIDs[spellID] = nil
	if not next(requestedSpellIDs) then
		SCM:UnregisterEvent("SPELL_DATA_LOAD_RESULT")
	end

	if success then
		SCM.CustomIcons.CreateSpellIcon(spellID)
	end
end

function SCM.InitializeEventFrame()
	eventFrame = CreateFrame("Frame")
	eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
	eventFrame:SetScript("OnEvent", function(_, event, ...)
		local handler = SCM[event]
		if handler then
			handler(SCM, ...)
		end
	end)
end
