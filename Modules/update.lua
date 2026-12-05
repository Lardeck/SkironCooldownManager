local SCM = select(2, ...)

local CDM = SCM.CDM
local Cooldowns = SCM.Cooldowns
local UPDATE_SCOPE = CDM.UPDATE_SCOPE
local OrderCDManagerSpells = CDM.OrderSpells
local Utils = SCM.Utils
local ToGlobalGroup = Utils.ToGlobalGroup
local ToBuffBarGroup = Utils.ToBuffBarGroup

function SCM:ApplyEssentialCDManagerConfig(forceLayout)
	if C_CVar.GetCVar("cooldownViewerEnabled") == "1" and SCM.currentConfig then
		OrderCDManagerSpells(UPDATE_SCOPE.ESSENTIAL, nil, nil, nil, forceLayout)
	end
end

function SCM:ApplyUtilityCDManagerConfig(forceLayout)
	if SCM.currentConfig then
		OrderCDManagerSpells(UPDATE_SCOPE.UTILITY, nil, nil, nil, forceLayout)
	end
end

function SCM:ApplyBuffIconCDManagerConfig(forceLayout)
	if SCM.currentConfig then
		OrderCDManagerSpells(UPDATE_SCOPE.BUFF, nil, nil, nil, forceLayout)
	end
end

function SCM:ApplyBuffBarCDManagerConfig(forceLayout)
	if SCM.currentConfig then
		OrderCDManagerSpells(UPDATE_SCOPE.BUFF_BAR, nil, nil, nil, forceLayout)
	end
end

function SCM:ApplyAllCDManagerConfigs(isInit, refreshOptions, refreshGlowOptions)
	if C_CVar.GetCVar("cooldownViewerEnabled") == "1" and SCM.currentConfig then
		OrderCDManagerSpells(UPDATE_SCOPE.ALL, nil, refreshOptions, refreshGlowOptions)
	end
end

function SCM:ApplyAnchorGroupCDManagerConfig(group, isGlobal, updateScope, refreshOptions, refreshGlowOptions)
	if C_CVar.GetCVar("cooldownViewerEnabled") ~= "1" or not SCM.currentConfig then
		return
	end

	local scopedGroup = tonumber(group)
	if not scopedGroup then
		return
	end

	updateScope = updateScope or (Utils.IsBuffBarGroup(scopedGroup) and UPDATE_SCOPE.BUFF_BAR) or UPDATE_SCOPE.ALL

	if updateScope == UPDATE_SCOPE.BUFF_BAR then
		if not Utils.IsBuffBarGroup(scopedGroup) then
			scopedGroup = ToBuffBarGroup(scopedGroup)
		end
	elseif isGlobal and not Utils.IsGlobalGroup(scopedGroup) then
		scopedGroup = ToGlobalGroup(scopedGroup)
	end

	local scopedGroups = self:AcquireScopedGroupCache()
	scopedGroups[scopedGroup] = true
	OrderCDManagerSpells(updateScope, scopedGroups, refreshOptions, refreshGlowOptions)
	self:ReleaseScopedGroupCache(scopedGroups)
end

local function GetScopeGroupsForConfig(customConfig, scopedGroups, isGlobal, predicate, iconType)
	if not customConfig then
		return scopedGroups
	end

	for id, config in pairs(customConfig) do
		if not predicate or predicate(config, id, iconType) then
			local group = isGlobal and ToGlobalGroup(config.anchorGroup) or config.anchorGroup
			scopedGroups[group] = true
		end
	end

	return scopedGroups
end

local function ApplyScopedGroups(scopedGroups, updateScope)
	if next(scopedGroups) then
		OrderCDManagerSpells(updateScope or UPDATE_SCOPE.ALL, scopedGroups)
	end
end

function Cooldowns.UpdateCustomCooldowns(pendingSpellIDs)
	if not SCM.currentConfig or C_CVar.GetCVar("cooldownViewerEnabled") ~= "1" then
		return
	end

	local scopedGroups = SCM:AcquireScopedGroupCache()
	for spellID in pairs(pendingSpellIDs) do
		local entries = SCM.Cache.cachedCustomSpellEntriesBySpellID[spellID]
		if entries then
			for _, entry in ipairs(entries) do
				local config = entry.config
				if Utils.GetIconType(config) == "spell" then
					local group = entry.isGlobal and ToGlobalGroup(config.anchorGroup) or (config.anchorGroup or 1)
					scopedGroups[group] = true
				end
			end
		end
	end

	-- Shared item cooldowns can affect icons with different use spells and categories.
	Cooldowns.UpdateItemCooldowns(scopedGroups)
	if next(pendingSpellIDs) then
		Cooldowns.UpdateSpellGCD(scopedGroups)
	end

	ApplyScopedGroups(scopedGroups)
	SCM:ReleaseScopedGroupCache(scopedGroups)
end

function SCM:ApplyAnchorGroupCustomConfig(customConfig)
	if not customConfig then
		return
	end

	local scopedGroups = self:AcquireScopedGroupCache()
	GetScopeGroupsForConfig(customConfig, scopedGroups)
	ApplyScopedGroups(scopedGroups)
	self:ReleaseScopedGroupCache(scopedGroups)
end

function SCM:ApplyAnchorGroupByIconType(iconType, skipGlobal)
	local scopedGroups = self:AcquireScopedGroupCache()
	GetScopeGroupsForConfig(self:GetConfigTable(iconType), scopedGroups)

	if not skipGlobal then
		GetScopeGroupsForConfig(self:GetConfigTable(iconType, true), scopedGroups, true)
	end

	ApplyScopedGroups(scopedGroups)
	self:ReleaseScopedGroupCache(scopedGroups)
end

function SCM:ApplyAnchorGroupByIconTypes(skipGlobal, predicate, ...)
	local scopedGroups = self:AcquireScopedGroupCache()
	local numIconTypes = select("#", ...)
	for i = 1, numIconTypes do
		local iconType = select(i, ...)
		GetScopeGroupsForConfig(self:GetConfigTable(iconType), scopedGroups, false, predicate, iconType)
		if not skipGlobal then
			GetScopeGroupsForConfig(self:GetConfigTable(iconType, true), scopedGroups, true, predicate, iconType)
		end
	end

	ApplyScopedGroups(scopedGroups)
	self:ReleaseScopedGroupCache(scopedGroups)
end

function SCM:ApplyAnchorGroupBySpellID(spellID, iconType)
	local scopedGroups = self:AcquireScopedGroupCache()
	local configTable = self:GetConfigTable(iconType)
	if configTable then
		for _, config in pairs(configTable) do
			if config.spellID == spellID then
				scopedGroups[config.anchorGroup] = true
			end
		end
	end

	local globalConfigTable = self:GetConfigTable(iconType, true)
	if globalConfigTable then
		for _, config in pairs(globalConfigTable) do
			if config.spellID == spellID then
				scopedGroups[ToGlobalGroup(config.anchorGroup)] = true
			end
		end
	end

	ApplyScopedGroups(scopedGroups)
	self:ReleaseScopedGroupCache(scopedGroups)
end

local function ApplySuccessfulCastToConfigTable(configTable, spellID, scopedGroups, isGlobal, now)
	if not configTable then
		return scopedGroups
	end

	for id, config in pairs(configTable) do
		local duration = config.duration
		if config.spellID == spellID and duration and duration > 0 then
			local group = isGlobal and ToGlobalGroup(config.anchorGroup) or config.anchorGroup
			scopedGroups[group] = true

			local customFrames = SCM.CustomIcons.GetCustomIconFrames(config)
			if customFrames and customFrames[id] then
				customFrames[id].lastCastStartTime = now
			end
		end
	end

	return scopedGroups
end

function SCM:ApplySuccessfulCastBySpellID(spellID)
	local now = GetTime()
	local scopedGroups = self:AcquireScopedGroupCache()

	scopedGroups = ApplySuccessfulCastToConfigTable(self:GetConfigTable("timer"), spellID, scopedGroups, false, now)
	scopedGroups = ApplySuccessfulCastToConfigTable(self:GetConfigTable("timer", true), spellID, scopedGroups, true, now)
	scopedGroups = ApplySuccessfulCastToConfigTable(self:GetConfigTable("spell"), spellID, scopedGroups, false, now)
	scopedGroups = ApplySuccessfulCastToConfigTable(self:GetConfigTable("spell", true), spellID, scopedGroups, true, now)

	ApplyScopedGroups(scopedGroups)
	self:ReleaseScopedGroupCache(scopedGroups)
end
