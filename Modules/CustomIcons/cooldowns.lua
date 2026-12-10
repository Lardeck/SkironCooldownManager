local SCM = select(2, ...)

local CustomIcons = SCM.CustomIcons
local LoadConditions = SCM.LoadConditions
local Cooldowns = SCM.Cooldowns
local GCD_SPELL_ID = SCM.Constants.COOLDOWN.GCD_SPELL_ID
local Icons = SCM.Icons
local States = SCM.States
local Utils = SCM.Utils
local ToGlobalGroup = Utils.ToGlobalGroup
local CustomItemFrames = CustomIcons.ItemFrames
local CustomSpellFrames = CustomIcons.SpellFrames

local spellCooldownWatcherPool
local watchedSpellCooldowns = {}
local readySpellIDs = {}
local retrySpellIDs = {}
local isRetryScheduled = false

-- Before anyone criticizes this, I mostly use this for hidden icons that only show while ready which don't trigger events while hidden!!!
local function ResetSpellCooldownWatcher(_, watcher)
	watcher.SCMSpellID = nil
	watcher:Clear()
	watcher:Hide()
end

local function GetSpellCooldownWatcherPool()
	if not spellCooldownWatcherPool then
		spellCooldownWatcherPool = CreateFramePool("Cooldown", UIParent, nil, ResetSpellCooldownWatcher)
	end

	return spellCooldownWatcherPool
end

local function UnwatchSpellCooldown(spellID)
	if not spellID then
		return
	end

	retrySpellIDs[spellID] = nil
	local watcher = watchedSpellCooldowns[spellID]
	if not watcher then
		return
	end

	watchedSpellCooldowns[spellID] = nil
	GetSpellCooldownWatcherPool():Release(watcher)
end

local function ResetRetrySpellCooldowns()
	isRetryScheduled = false

	if not next(retrySpellIDs) then
		return
	end

	for spellID in pairs(retrySpellIDs) do
		readySpellIDs[spellID] = true
	end

	Cooldowns.UpdateCustomCooldowns(readySpellIDs)
	wipe(readySpellIDs)
	wipe(retrySpellIDs)
end

local function OnWatchedSpellCooldownDone(self)
	local spellID = self.SCMSpellID
	if not spellID then
		return
	end

	UnwatchSpellCooldown(spellID)

	if Cooldowns.GetSpellCooldownDuration(spellID) then
		retrySpellIDs[spellID] = true
		if not isRetryScheduled then
			isRetryScheduled = true
			C_Timer.After(0.05, ResetRetrySpellCooldowns)
		end
		return
	end

	readySpellIDs[spellID] = true
	Cooldowns.UpdateCustomCooldowns(readySpellIDs)
	wipe(readySpellIDs)
end

local function GetSpellCooldownWatcher(spellID)
	local watcher = watchedSpellCooldowns[spellID]
	if watcher then
		return watcher
	end

	watcher = GetSpellCooldownWatcherPool():Acquire()
	if not watcher.SCMWatcherInitialized then
		watcher:SetSize(1, 1)
		watcher:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT")
		watcher:SetAlpha(0)
		watcher:SetDrawBling(false)
		watcher:SetHideCountdownNumbers(true)
		watcher:SetScript("OnCooldownDone", OnWatchedSpellCooldownDone)
		watcher.SCMWatcherInitialized = true
	end

	watcher.SCMSpellID = spellID
	watchedSpellCooldowns[spellID] = watcher
	return watcher
end

local function WatchSpellCooldown(spellID, durationObject)
	retrySpellIDs[spellID] = nil

	local watcher = GetSpellCooldownWatcher(spellID)
	watcher:Show()
	watcher:Clear()
	watcher:SetCooldownFromDurationObject(durationObject)
end

function Cooldowns.OnCustomIconCooldownDone(self)
	local parent = self.SCMParent or self:GetParent()
	if not parent or parent.SCMReleased or not parent.SCMConfig then
		return
	end

	if parent.SCMIconType == "item" or parent.SCMIconType == "slot" then
		local wasVisible = parent.SCMShouldBeVisible
		Cooldowns.UpdateItemCooldownState(parent)
		if parent.SCMShouldBeVisible ~= wasVisible then
			SCM:ApplyAnchorGroupCDManagerConfig(parent.SCMGroup, parent.SCMGlobal)
		end
		return
	end

	if parent.Icon and not States.HasEffectRules(parent.SCMConfig, "desaturate") then
		parent.Icon.SCMDesaturated = nil
		parent.Icon:SetDesaturated(false)
	end

	if parent.UpdateCooldown then
		parent.isOnGCD = nil
		parent.UpdateCooldown(parent, parent.SCMIconType, parent.SCMConfig)
	end

	if parent.UpdateCharges then
		parent.UpdateCharges(parent, parent.spellID)
	end

	if parent and parent.SCMGroup then
		SCM:ApplyAnchorGroupCDManagerConfig(parent.SCMGroup, parent.SCMGlobal)
	end
end

local function UpdateCustomIconGCD(frame, config, isOnGCD, spellID)
	if isOnGCD and config.showGCD then
		frame.GCDCooldown:Show()

		local durationSpellID = spellID and not Cooldowns.IsGlobalCooldownActive() and spellID or GCD_SPELL_ID
		local duration = C_Spell.GetSpellCooldownDuration(durationSpellID)
		if duration then
			frame.GCDCooldown:SetCooldownFromDurationObject(duration)
		else
			frame.GCDCooldown:SetCooldownDuration(1.5)
		end
	else
		frame.GCDCooldown:Clear()
		frame.GCDCooldown:Hide()
	end
end

function Cooldowns.UpdateCustomIconCooldown(frame, iconType, config)
	frame.SCMIsChargeCooldown = nil
	local now = GetTime()
	local customTimerStart, customTimerDuration = CustomIcons.GetActiveCustomTimer(frame, iconType, config, now)
	if customTimerStart then
		frame.Cooldown:SetCooldown(customTimerStart, customTimerDuration)
		frame.Cooldown:SetReverse(true)
		if not States.HasEffectRules(config, "desaturate") then
			frame.Icon:SetDesaturated(false)
		end
		UpdateCustomIconGCD(frame, config, false)
		return true
	end

	if iconType == "spell" then
		local isOnCooldown = false
		local isChargeCooldown = false
		local spellID = config.spellID
		local durationObject, isZero, isOnGCD = Cooldowns.GetSpellCooldownDuration(spellID)
		if durationObject then
			WatchSpellCooldown(spellID, durationObject)

			frame.Cooldown:Clear()
			frame.Cooldown:SetCooldownFromDurationObject(durationObject)
			if not States.HasEffectRules(config, "desaturate") then
				frame.Icon:SetDesaturated(true)
				frame.Icon:SetDesaturation(C_CurveUtil.EvaluateColorValueFromBoolean(isZero, 0, 1))
			end
			isOnCooldown = true
		else
			UnwatchSpellCooldown(spellID)
		end

		local spellCharges = not isOnCooldown and C_Spell.GetSpellCharges(spellID)
		if spellCharges and spellCharges.isActive and not spellCharges.isOnGCD then
			frame.Cooldown:Clear()
			frame.Cooldown:SetCooldownFromDurationObject(C_Spell.GetSpellChargeDuration(spellID, true))
			if not States.HasEffectRules(config, "desaturate") then
				frame.Icon:SetDesaturated(false)
			end
			isOnCooldown = true
			isChargeCooldown = true
		end

		frame.SCMIsChargeCooldown = isChargeCooldown or nil

		if not isOnCooldown then
			frame.Cooldown:Clear()
			if not States.HasEffectRules(config, "desaturate") then
				frame.Icon.SCMDesaturated = nil
				frame.Icon:SetDesaturated(false)
			end
		end

		UpdateCustomIconGCD(frame, config, not isOnCooldown and (isOnGCD or (spellCharges and spellCharges.isOnGCD)), spellID)

		return isOnCooldown, isChargeCooldown
	end

	if iconType == "item" or iconType == "slot" then
		local startTime, duration, modRate
		if iconType == "slot" then
			startTime, duration = GetInventoryItemCooldown("player", config.slotID)
		else
			local enabled
			startTime, duration, enabled, modRate = C_Item.GetItemCooldown(frame.SCMItemID)
		end

		local expirationTime = startTime and duration > 0 and startTime + duration / (modRate or 1) or 0
		local isOnGCD = expirationTime > now and Cooldowns.IsGlobalCooldown(startTime, duration)
		local isOnCooldown = expirationTime > now and not isOnGCD
		if not isOnCooldown then
			expirationTime = 0
		end

		if frame.SCMCooldownExpirationTime ~= expirationTime then
			frame.isOnCooldown = isOnCooldown
			frame.SCMCooldownExpirationTime = expirationTime
			local isPendingItemCooldown = isOnCooldown and iconType == "item" and duration < 0.1
			if isOnCooldown and not isPendingItemCooldown then
				frame.Cooldown:SetCooldown(startTime, duration, modRate or 1)
			else
				frame.Cooldown:Clear()
			end
			if isPendingItemCooldown then
				frame.Icon:SetVertexColor(CooldownViewerConstants.ITEM_NOT_USABLE_COLOR:GetRGBA())
			else
				local color = iconType == "item" and frame.SCMItemCount == 0 and 0.4 or 1
				frame.Icon:SetVertexColor(color, color, color)
			end
			if not States.HasEffectRules(config, "desaturate") then
				frame.Icon:SetDesaturated(isOnCooldown and not isPendingItemCooldown)
			end
		end
		UpdateCustomIconGCD(frame, config, isOnGCD or (config.showGCD and not isOnCooldown and Cooldowns.IsGlobalCooldownActive()))
		return isOnCooldown
	end

	frame.isOnCooldown = false
	frame.Cooldown:Clear()
	frame.Icon:SetVertexColor(1, 1, 1)
	if not States.HasEffectRules(config, "desaturate") then
		frame.Icon:SetDesaturated(false)
	end
	UpdateCustomIconGCD(frame, config, config.showGCD and Cooldowns.IsGlobalCooldownActive())
end

function Cooldowns.GetCustomIconCooldownState(iconType, hasCount, isOnCooldown, isChargeCooldown)
	if iconType == "item" and not hasCount then
		return "noitem"
	end

	return isOnCooldown and not isChargeCooldown and "cooldown" or "ready"
end

function Cooldowns.UpdateItemCooldownState(frame)
	local config = frame.SCMConfig
	if not LoadConditions.ShouldLoad(config) then
		return
	end

	local iconType = frame.SCMIconType
	if iconType == "item" and not frame.SCMItemCount then
		frame.SCMItemCount = C_Item.GetItemCount(frame.SCMItemID, false, true)
	end
	local isOnCooldown = Cooldowns.UpdateCustomIconCooldown(frame, iconType, config)
	local hasCount = iconType ~= "item" or frame.SCMItemCount > 0
	local cooldownState = Cooldowns.GetCustomIconCooldownState(iconType, hasCount, isOnCooldown)
	local state = frame.SCMState
	if not state or state.CooldownState ~= cooldownState then
		States.SetCooldownState(frame, cooldownState, true)
	end

	local shouldShow = SCM.isOptionsOpen or frame.SCMState.Visibility
	if frame.SCMShouldBeVisible ~= shouldShow then
		Icons.SetChildVisibilityState(frame, shouldShow, true)
	end
end

function Cooldowns.UpdateItemCooldowns(scopedGroups)
	for _, frame in pairs(CustomItemFrames) do
		if frame.SCMIconType == "item" or frame.SCMIconType == "slot" then
			local wasVisible = frame.SCMShouldBeVisible
			Cooldowns.UpdateItemCooldownState(frame)
			if frame.SCMShouldBeVisible ~= wasVisible then
				local group = frame.SCMGlobal and ToGlobalGroup(frame.SCMGroup) or frame.SCMGroup
				scopedGroups[group] = true
			end
		end
	end
end

function Cooldowns.UpdateSpellGCD(scopedGroups)
	for _, frame in pairs(CustomSpellFrames) do
		local config = frame.SCMConfig
		local group = frame.SCMGlobal and ToGlobalGroup(frame.SCMGroup) or frame.SCMGroup
		-- Scoped icons are refreshed by the layout pass.
		if config.showGCD and not scopedGroups[group] then
			local iconType = frame.SCMIconType
			local isOnCooldown, isChargeCooldown = Cooldowns.UpdateCustomIconCooldown(frame, iconType, config)
			if frame.SCMState and frame.SCMState.CooldownState ~= Cooldowns.GetCustomIconCooldownState(iconType, nil, isOnCooldown, isChargeCooldown) then
				scopedGroups[group] = true
			end
		end
	end
end
