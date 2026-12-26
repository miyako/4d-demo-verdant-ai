// Verification-only tutorial sequence: one step per On Timer tick, each step
// set in code and captured on the next tick. Ends by closing the tutorial.
#DECLARE()

var $cfg : Object:=VD_GUIConfig()
var $step : Integer:=Num(Form.guiStep)

If (Length(String(Form.pending))>0)
	VD_GUICapture($cfg; "runtime-"+String(Form.pending); "Guided tutorial")
	Form.pending:=""
End if

$step:=$step+1
Form.guiStep:=$step

If ($step<=(Form.steps.length-1))
	Form.index:=$step
	Form.stepLabel:="Step "+String(Form.index+1)+" of "+String(Form.steps.length)
	Form.stepTitle:=Form.steps[Form.index].title
	Form.stepBody:=Form.steps[Form.index].body
	Form.pending:="tutorial-0"+String(Form.index+1)
Else
	SET TIMER(0)
	CANCEL
End if
