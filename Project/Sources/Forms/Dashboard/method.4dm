// Dashboard form method: loads the open-batch collection on open.
Case of
	: (Form event code=On Load)
		Form.detailText:="Select a batch to see its lifecycle, certificate and forecast detail."
		VD_DashboardRefresh()
End case
