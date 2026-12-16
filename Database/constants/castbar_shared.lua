local SCM = select(2, ...)

-- Tick counts adapted from ElvUI's channel tick list: https://github.com/tukui-org/ElvUI/blob/63ecc16049c01a1ea6cadd991bb9ab04aecf3854/ElvUI/Game/Mainline/Filters/Filters.lua#L185
SCM.Constants.CAST_BAR = {
	CHANNEL_TICKS = {
		ticks = {},
		talents = {},
		auras = {},
		chain = {},
	},
}
