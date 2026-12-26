// Tutorial form method: starts at the position passed in the dialog's data (start),
// and with the verification flag present runs the scripted walk-through on the timer.
Case of
	: (Form event code=On Load)
		Form.steps:=cs.VerdantTutorial.new().steps()
		Form.index:=Num(Form.start)
		If (Form.index<0)
			Form.index:=0
		End if
		If (Form.index>(Form.steps.length-1))
			Form.index:=Form.steps.length-1
		End if
		Form.stepLabel:="Step "+String(Form.index+1)+" of "+String(Form.steps.length)
		Form.stepTitle:=Form.steps[Form.index].title
		Form.stepBody:=Form.steps[Form.index].body
		Form.mode:=String(Form.mode)
		Form.onClose:=String(Form.onClose)
		If (Form.mode="once")
			Form.guiStep:=0
			If (Form.onClose="skip")
				Form.pending:="tutorial-skip-step"+String(Form.index+1)
			Else
				If (Form.index=0)
					Form.pending:="tutorial-replay-step1"
				Else
					Form.pending:="tutorial-resume-step"+String(Form.index+1)
				End if
			End if
			SET TIMER(120)
		Else
			If (VD_GUIConfig().enabled)
				Form.guiStep:=0
				Form.pending:="tutorial-01"
				SET TIMER(120)
			End if
		End if
	: (Form event code=On Timer)
		VD_TutorialVerifyStep()
End case
