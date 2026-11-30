local SCM = select(2, ...)
local Constants = SCM.Constants

Constants.CHARACTER.RACES[95] = {
    pair = 96,
    faction = "Alliance",
}

Constants.CHARACTER.RACES[96] = {
    pair = 95,
    faction = "Horde",
}

local druidStances = Constants.CHARACTER.STANCES.DRUID
table.insert(druidStances, { formID = 4, label = "Aquatic Form" })
table.insert(druidStances, { formID = 8, label = "Dire Bear Form" })
