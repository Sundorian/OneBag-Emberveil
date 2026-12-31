local L = AceLibrary("AceLocale-2.0"):new("OneView")

ONEVIEW_LOCALE_CHARSELECT = "Character"

L:RegisterTranslations("enUS", function()
	return {
		["Quiver"] = true,
		["Soul Bag"] = true,
		["Container"] = true,
		["Bag"] = true,
		["Show the OneView Frame"] = true,
		["%s's Bags"] = true,
		["%s's Bank Bags"] = true,
	}
end)
