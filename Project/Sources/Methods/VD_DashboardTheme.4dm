// Cycles through theme and appearance combinations and saves the choice.
#DECLARE()

var $combos : Collection:=New collection
var $prefs : cs.AppPreferencesEntity:=cs.VerdantPreferences.new().current()
var $index : Integer:=0
var $i : Integer
var $result : Object

$combos.push({theme: "Verdant Classic"; appearance: "light"})
$combos.push({theme: "Verdant Classic"; appearance: "dark"})
$combos.push({theme: "Orchard"; appearance: "light"})
$combos.push({theme: "Orchard"; appearance: "dark"})
$combos.push({theme: "Night Greenhouse"; appearance: "dark"})

For ($i; 0; $combos.length-1)
	If (($combos[$i].theme=$prefs.theme) & ($combos[$i].appearance=$prefs.appearance))
		$index:=$i
	End if
End for

$index:=($index+1)%$combos.length
$result:=cs.VerdantPreferences.new().update($combos[$index].theme; $combos[$index].appearance; $prefs.defaultRegion)
Form.detailText:=$result.message
VD_DashboardApplyTheme()
