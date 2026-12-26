// Dashboard form method: applies the saved appearance and loads the batch collection.
Case of
	: (Form event code=On Load)
		Form.stateFilter:="all"
		Form.textFilter:=""
		Form.searchIndex:=0
		Form.detailText:="Select a batch to see its lifecycle, certificate and forecast detail."
		VD_DashboardApplyTheme()
		VD_DashboardRefresh()
End case
