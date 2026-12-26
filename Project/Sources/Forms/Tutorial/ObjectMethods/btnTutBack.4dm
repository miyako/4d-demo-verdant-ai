// Moves to the previous tutorial step (stops at the first one).
If (Form.index>0)
	Form.index:=Form.index-1
End if
Form.stepLabel:="Step "+String(Form.index+1)+" of "+String(Form.steps.length)
Form.stepTitle:=Form.steps[Form.index].title
Form.stepBody:=Form.steps[Form.index].body
