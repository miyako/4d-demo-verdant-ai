// Verification-only operations-views sequence, one view per On Timer tick.
// Each view is shown in code and captured on the next tick. Only runs when the
// flag file exists (see VD_GUIConfig).
#DECLARE()

var $cfg : Object:=VD_GUIConfig()
var $step : Integer:=Num(Form.guiStep)

If (Length(String(Form.pending))>0)
	VD_GUICapture($cfg; "runtime-"+String(Form.pending); "Operations views")
	Form.pending:=""
End if

$step:=$step+1
Form.guiStep:=$step

Case of
	: ($step=1)
		Form.pending:="views-01-rooms"
	: ($step=2)
		VD_ViewsShow("timeline")
		Form.pending:="views-02-timeline"
	: ($step=3)
		VD_ViewsShow("forecast")
		Form.pending:="views-03-forecast"
	: ($step=4)
		VD_ViewsShow("ledger")
		Form.pending:="views-04-ledger"
	: ($step=5)
		VD_ViewsShow("allocations")
		Form.pending:="views-05-allocations"
	: ($step=6)
		VD_ViewsShow("inputs")
		Form.pending:="views-06-inputs"
	: ($step=7)
		VD_ViewsShow("subs")
		Form.pending:="views-07-subscriptions"
	Else
		SET TIMER(0)
		CANCEL
End case
