// Moves to the next tutorial step (stops at the last one).
If (Form.index<Form.steps.length-1)
	Form.index:=Form.index+1
End if
Form.stepLabel:="Step "+String(Form.index+1)+" of "+String(Form.steps.length)
Form.stepTitle:=Form.steps[Form.index].title
Form.stepBody:=Form.steps[Form.index].body
