// Applies the saved theme and appearance to the dashboard's surfaces and text.
// Colours come from VerdantTheme tokens only; printed documents are not affected.
#DECLARE()

var $prefs : cs.AppPreferencesEntity:=cs.VerdantPreferences.new().current()
var $themes : cs.VerdantTheme:=cs.VerdantTheme.new()
var $t : Object:=$themes.tokens($prefs.theme; $prefs.appearance)

OBJECT SET RGB COLORS(*; "rPaper"; $themes.rgb($t.paper); $themes.rgb($t.paper))
OBJECT SET RGB COLORS(*; "rHeader"; $themes.rgb($t.header); $themes.rgb($t.header))
OBJECT SET RGB COLORS(*; "rAccent"; $themes.rgb($t.accent); $themes.rgb($t.accent))
OBJECT SET RGB COLORS(*; "rBrand"; $themes.rgb($t.title); $themes.rgb($t.title))
OBJECT SET RGB COLORS(*; "rSub"; $themes.rgb($t.sub); $themes.rgb($t.sub))
OBJECT SET RGB COLORS(*; "rStatus"; $themes.rgb($t.sub); $themes.rgb($t.header))
OBJECT SET RGB COLORS(*; "rListLabel"; $themes.rgb($t.accent); $themes.rgb($t.paper))
OBJECT SET RGB COLORS(*; "rDetailLabel"; $themes.rgb($t.accent); $themes.rgb($t.paper))
OBJECT SET RGB COLORS(*; "rFoot"; $themes.rgb($t.muted); $themes.rgb($t.paper))
OBJECT SET RGB COLORS(*; "detailText"; $themes.rgb($t.ink); $themes.rgb($t.card))
