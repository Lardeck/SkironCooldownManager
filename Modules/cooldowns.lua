local SCM = select(2, ...)

local Cooldowns = SCM.Cooldowns
local GCD_SPELL_ID = SCM.Constants.COOLDOWN.GCD_SPELL_ID

Cooldowns.Formatter = SCM.Formatter.CreateFormatter()

local function OnCooldownSet(self, ...)
	local handler = self.SCMCooldownCallback
	if handler then
		handler(self, ...)
	end

	SCM.ApplyCooldownSkin(self)
end

function Cooldowns.SetupCooldownHook(cooldownFrame, callback)
	if callback then
		cooldownFrame.SCMCooldownCallback = callback
	end

	if cooldownFrame.SCMCooldownHook then
		return
	end

	hooksecurefunc(cooldownFrame, "SetCooldown", OnCooldownSet)
	cooldownFrame.SCMCooldownHook = true
end

function Cooldowns.GetSpellCooldownDuration(spellID)
	local cooldown = C_Spell.GetSpellCooldown(spellID)
	if not cooldown then
		return
	end

	if not cooldown.isActive or cooldown.isOnGCD then
		return nil, nil, cooldown.isOnGCD
	end

	if type(cooldown.activeCategory) == "nil" and C_Spell.GetSpellCharges(spellID) then
		return nil, nil, true
	end

	local duration = C_Spell.GetSpellCooldownDuration(spellID, true)
	if duration then
		local isZero = duration:IsZero()
		if not issecretvalue(isZero) and isZero then
			return nil, nil, Cooldowns.IsGlobalCooldownActive()
		end
		return duration, isZero, cooldown.isOnGCD
	end
end

function Cooldowns.IsGlobalCooldownActive()
	local cooldown = C_Spell.GetSpellCooldown(GCD_SPELL_ID)
	return cooldown and cooldown.isActive
end

function Cooldowns.IsGlobalCooldown(startTime, duration)
	local globalCooldown = C_Spell.GetSpellCooldown(GCD_SPELL_ID)
	if not globalCooldown or not globalCooldown.isActive then
		return false
	end
	if issecretvalue(globalCooldown.startTime) or issecretvalue(globalCooldown.duration) or issecretvalue(startTime) or issecretvalue(duration) then
		return false
	end
	return startTime == globalCooldown.startTime and duration == globalCooldown.duration
end
