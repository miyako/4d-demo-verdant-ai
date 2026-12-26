// Design tokens for the dashboard. Each named theme has a light and a dark
// palette. Forms read tokens from here instead of hard-coding colours.

Function names() : Collection
	return New collection("Verdant Classic"; "Orchard"; "Night Greenhouse")

Function defaultName() : Text
	return "Verdant Classic"

// Returns the tokens for a theme and appearance ("light" or "dark").
Function tokens($theme : Text; $appearance : Text) : Object
	var $dark : Boolean:=($appearance="dark")
	var $t : Object:={}
	Case of
		: ($theme="Orchard")
			$t:={paper: "#F7F4EA"; header: "#3B2A1A"; accent: "#D08C3A"; card: "#FFFFFF"; ink: "#2A1E12"; muted: "#7A6A55"; title: "#FFF4E0"; sub: "#E7C99A"}
		: ($theme="Night Greenhouse")
			$t:={paper: "#0C1714"; header: "#06100D"; accent: "#5FB38A"; card: "#15241F"; ink: "#E6F1EA"; muted: "#8FB3A2"; title: "#E6F5EC"; sub: "#7FC9A2"}
		Else
			$t:={paper: "#F4F7F3"; header: "#0F2A22"; accent: "#7FB069"; card: "#FFFFFF"; ink: "#10231C"; muted: "#5B7A6A"; title: "#EAF4E4"; sub: "#A8C9A0"}
	End case
	If ($dark & ($theme#"Night Greenhouse"))
		$t.paper:="#101A17"
		$t.card:="#18271F"
		$t.ink:="#E4EFE8"
		$t.muted:="#9DB8AA"
	End if
	return $t

// Converts "#RRGGBB" to the integer colour used by OBJECT SET RGB COLORS.
Function rgb($hex : Text) : Integer
	var $digits : Text:="0123456789ABCDEF"
	var $value : Integer:=0
	var $i : Integer
	var $c : Text
	For ($i; 2; 7)
		$c:=Uppercase(Substring($hex; $i; 1))
		$value:=($value*16)+(Position($c; $digits)-1)
	End for
	return $value
