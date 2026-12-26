// Dashboard form method: applies the saved appearance and loads the batch collection.
// With the verification flag present, it also runs the scripted sequence on the timer.
Case of
	: (Form event code=On Load)
		Form.stateFilter:="all"
		Form.textFilter:=""
		Form.searchIndex:=0
		Form.detailText:="Select a batch to see its lifecycle, certificate and forecast detail."
		VD_DashboardApplyTheme()
		VD_DashboardRefresh()
		If (VD_GUIConfig().enabled)
			Form.guiStep:=0
			Form.pending:=""
			SET TIMER(120)
		End if
	: (Form event code=On Timer)
		VD_GUIVerifyStep()
End case
