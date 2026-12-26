// Application startup: seed the demo data once (never over existing data), then open the dashboard.
var $seed : Object:=VD_Seed()
If (Length($seed.error)>0)
	ALERT("Demo data could not be seeded: "+$seed.error)
End if

var $win : Integer:=Open form window("Dashboard"; Plain form window)
DIALOG("Dashboard"; New object)
CLOSE WINDOW($win)
