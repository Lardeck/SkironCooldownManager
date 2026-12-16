local SCM = select(2, ...)

-- Tick counts adapted from ElvUI's channel tick list with permission from Luckyone: https://github.com/tukui-org/ElvUI/blob/main/ElvUI/Game/Forever/Filters/Filters.lua#L129
SCM.Constants.CAST_BAR = {
	CHANNEL_TICKS = {
		ticks = {
			-- Druid
			[740] = 5, -- Tranquility (Rank 1)
			[8918] = 5, -- Tranquility (Rank 2)
			[9862] = 5, -- Tranquility (Rank 3)
			[9863] = 5, -- Tranquility (Rank 4)
			[16914] = 10, -- Hurricane (Rank 1)
			[17401] = 10, -- Hurricane (Rank 2)
			[17402] = 10, -- Hurricane (Rank 3)
			-- Hunter
			[1510] = 6, -- Volley (Rank 1)
			[14294] = 6, -- Volley (Rank 2)
			[14295] = 6, -- Volley (Rank 3)
			[136] = 5, -- Mend Pet (Rank 1)
			[3111] = 5, -- Mend Pet (Rank 2)
			[3661] = 5, -- Mend Pet (Rank 3)
			[3662] = 5, -- Mend Pet (Rank 4)
			[13542] = 5, -- Mend Pet (Rank 5)
			[13543] = 5, -- Mend Pet (Rank 6)
			[13544] = 5, -- Mend Pet (Rank 7)
			-- Mage
			[10] = 8, -- Blizzard (Rank 1)
			[6141] = 8, -- Blizzard (Rank 2)
			[8427] = 8, -- Blizzard (Rank 3)
			[10185] = 8, -- Blizzard (Rank 4)
			[10186] = 8, -- Blizzard (Rank 5)
			[10187] = 8, -- Blizzard (Rank 6)
			[5143] = 3, -- Arcane Missiles (Rank 1)
			[5144] = 4, -- Arcane Missiles (Rank 2)
			[5145] = 5, -- Arcane Missiles (Rank 3)
			[8416] = 5, -- Arcane Missiles (Rank 4)
			[8417] = 5, -- Arcane Missiles (Rank 5)
			[10211] = 5, -- Arcane Missiles (Rank 6)
			[10212] = 5, -- Arcane Missiles (Rank 7)
			[25345] = 5, -- Arcane Missiles (Rank 8)
			[12051] = 4, -- Evocation
			-- Priest
			[15407] = 3, -- Mind Flay (Rank 1)
			[17311] = 3, -- Mind Flay (Rank 2)
			[17312] = 3, -- Mind Flay (Rank 3)
			[17313] = 3, -- Mind Flay (Rank 4)
			[17314] = 3, -- Mind Flay (Rank 5)
			[18807] = 3, -- Mind Flay (Rank 6)
			[402261] = 3, -- Penance (Rank 1) (DPS)
			[402277] = 3, -- Penance (Rank 1) (Heal)
			[1240734] = 3, -- Penance (Rank 2) (DPS)
			[1240732] = 3, -- Penance (Rank 2) (Heal)
			[1240736] = 3, -- Penance (Rank 3) (DPS)
			[1240733] = 3, -- Penance (Rank 3) (Heal)
			[1316994] = 3, -- Penance (Rank 4) (DPS)
			[1316992] = 3, -- Penance (Rank 4) (Heal)
			[10797] = 6, -- Starshards (Rank 1)
			[19296] = 6, -- Starshards (Rank 2)
			[19299] = 6, -- Starshards (Rank 3)
			[19302] = 6, -- Starshards (Rank 4)
			[19303] = 6, -- Starshards (Rank 5)
			[19304] = 6, -- Starshards (Rank 6)
			[19305] = 6, -- Starshards (Rank 7)
			-- Warlock
			[1316697] = 6, -- Wrack (Rank 1)
			[1120] = 5, -- Drain Soul (Rank 1)
			[8288] = 5, -- Drain Soul (Rank 2)
			[8289] = 5, -- Drain Soul (Rank 3)
			[11675] = 5, -- Drain Soul (Rank 4)
			[755] = 10, -- Health Funnel (Rank 1)
			[3698] = 10, -- Health Funnel (Rank 2)
			[3699] = 10, -- Health Funnel (Rank 3)
			[3700] = 10, -- Health Funnel (Rank 4)
			[11693] = 10, -- Health Funnel (Rank 5)
			[11694] = 10, -- Health Funnel (Rank 6)
			[11695] = 10, -- Health Funnel (Rank 7)
			[689] = 5, -- Drain Life (Rank 1)
			[699] = 5, -- Drain Life (Rank 2)
			[709] = 5, -- Drain Life (Rank 3)
			[7651] = 5, -- Drain Life (Rank 4)
			[11699] = 5, -- Drain Life (Rank 5)
			[11700] = 5, -- Drain Life (Rank 6)
			[5740] = 4, -- Rain of Fire (Rank 1)
			[6219] = 4, -- Rain of Fire (Rank 2)
			[11677] = 4, -- Rain of Fire (Rank 3)
			[11678] = 4, -- Rain of Fire (Rank 4)
			[1949] = 15, -- Hellfire (Rank 1)
			[11683] = 15, -- Hellfire (Rank 2)
			[11684] = 15, -- Hellfire (Rank 3)
			[5138] = 5, -- Drain Mana (Rank 1)
			[6226] = 5, -- Drain Mana (Rank 2)
			[11703] = 5, -- Drain Mana (Rank 3)
			[11704] = 5, -- Drain Mana (Rank 4)
			-- Racial
			[1260270] = 5, -- Rapid Regeneration (Troll)
			-- First Aid
			[23567] = 8, -- Warsong Gulch Runecloth Bandage
			[23568] = 8, -- Warsong Gulch Mageweave Bandage
			[23569] = 8, -- Warsong Gulch Silk Bandage
			[23696] = 8, -- Alterac Heavy Runecloth Bandage
			[24414] = 8, -- Arathi Basin Runecloth Bandage
			[24413] = 8, -- Arathi Basin Mageweave Bandage
			[24412] = 8, -- Arathi Basin Silk Bandage
			[1290865] = 8, -- Darkspear Islands Runecloth Bandage
			[1290863] = 8, -- Darkspear Islands Mageweave Bandage
			[1290867] = 8, -- Darkspear Islands Silk Bandage
			[18610] = 8, -- Heavy Runecloth Bandage
			[18608] = 8, -- Runecloth Bandage
			[10839] = 8, -- Heavy Mageweave Bandage
			[10838] = 8, -- Mageweave Bandage
			[7927] = 8, -- Heavy Silk Bandage
			[7926] = 8, -- Silk Bandage
			[3268] = 7, -- Heavy Wool Bandage
			[3267] = 7, -- Wool Bandage
			[1159] = 6, -- Heavy Linen Bandage
			[746] = 6, -- Linen Bandage
		},
		talents = {},
		auras = {},
		chain = {},
	},
}
