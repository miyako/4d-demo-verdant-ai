// Operations views form method: loads every view and shows the first one.
// With the verification flag present, the scripted walk-through runs on the timer.
Case of
	: (Form event code=On Load)
		VD_ViewsRefresh()
		VD_ViewsShow("rooms")
		If (VD_GUIConfig().enabled)
			Form.guiStep:=0
			Form.pending:=""
			SET TIMER(120)
		End if
	: (Form event code=On Timer)
		VD_ViewsVerifyStep()
End case
