// Tutorial form method: loads the steps and shows the first one. With the
// verification flag present, it also runs the scripted walk-through (see VD_TutorialVerifyStep).
Case of
	: (Form event code=On Load)
		Form.steps:=cs.VerdantTutorial.new().steps()
		Form.index:=0
		Form.stepLabel:="Step 1 of "+String(Form.steps.length)
		Form.stepTitle:=Form.steps[0].title
		Form.stepBody:=Form.steps[0].body
		If (VD_GUIConfig().enabled)
			Form.guiStep:=0
			Form.pending:="tutorial-01"
			SET TIMER(120)
		End if
	: (Form event code=On Timer)
		VD_TutorialVerifyStep()
End case
