// Application startup: seed the demo data once (never over existing data),
// show the tutorial the first time, then open the dashboard.
// With the verification flag present, the tutorial is not shown here: the
// scripted sequence opens it (see VD_GUIVerifyStep), and the application quits when it ends.
var $seed : Object:=VD_Seed()
If (Length($seed.error)>0)
	ALERT("Demo data could not be seeded: "+$seed.error)
End if

var $cfg : Object:=VD_GUIConfig()
If (Not($cfg.enabled))
	VD_ShowTutorial()
End if

var $win : Integer:=Open form window("Dashboard"; Plain form window)
DIALOG("Dashboard"; New object)
CLOSE WINDOW($win)

If ($cfg.enabled)
	QUIT 4D
End if
