local SCM = select(2, ...)

local NO_STANCE = { formID = 0, label = "No Stance" }

SCM.Constants.CHARACTER = {
	RACES = {
		[1] = true, -- Human
		[2] = true, -- Orc
		[3] = true, -- Dwarf
		[4] = true, -- Night Elf
		[5] = true, -- Undead
		[6] = true, -- Tauren
		[7] = true, -- Gnome
		[8] = true, -- Troll
	},
	STANCES = {
		DRUID = {
			NO_STANCE,
			{ formID = 1, label = "Cat Form" },
			{ formID = 5, label = "Bear Form" },
			{ formID = 3, label = "Travel Form" },
			{ formID = 31, label = "Moonkin Form", aliases = { [32] = true, [33] = true, [34] = true, [35] = true } },
		},
		PRIEST = { NO_STANCE, { formID = 28, label = "Shadowform" } },
		ROGUE = { NO_STANCE, { formID = 30, label = "Stealth" } },
		SHAMAN = { NO_STANCE, { formID = 16, label = "Ghost Wolf" } },
		WARRIOR = {
			NO_STANCE,
			{ formID = 17, label = "Battle Stance" },
			{ formID = 18, label = "Defensive Stance" },
			{ formID = 19, label = "Berserker Stance" },
		},
	},
}
