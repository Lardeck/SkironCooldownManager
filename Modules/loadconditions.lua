local SCM = select(2, ...)

local LoadConditions = SCM.LoadConditions

function LoadConditions.GetDefaultLoadClasses()
	local loadClasses = {}
	for classFile in pairs(SCM.Utils.GetClassList(false)) do
		loadClasses[classFile] = false
	end
	return loadClasses
end

function LoadConditions.GetDefaultLoadRaces()
	local loadRaces = {}
	for raceID in pairs(SCM.Constants.CHARACTER.RACES) do
		loadRaces[raceID] = false
	end
	return loadRaces
end

local function MatchesLoadFilter(loadFilter, value)
	return not loadFilter or loadFilter[value]
end

local function MatchesCharacter(config)
	if config.useLoadRole and not MatchesLoadFilter(config.loadRoles, SCM.currentRole) then
		return false
	end
	if config.useLoadClass and not MatchesLoadFilter(config.loadClasses, SCM.currentClass) then
		return false
	end
	if config.useLoadRace and not MatchesLoadFilter(config.loadRaces, SCM.currentRace) then
		return false
	end
	return true
end

function LoadConditions.ShouldLoad(config)
	if not MatchesCharacter(config) then
		return false
	end

	local spellID = config.spellKnownSpellID
	if config.useSpellKnown == false or not spellID then
		return true
	end

	local isSpellKnown = C_SpellBook.IsSpellKnown(spellID)
	if config.useSpellKnown then
		return isSpellKnown
	end
	return not isSpellKnown
end
