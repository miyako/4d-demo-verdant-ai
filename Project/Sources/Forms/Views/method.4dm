// Operations views form method: loads every view and shows the first one.
Case of
	: (Form event code=On Load)
		VD_ViewsRefresh()
		VD_ViewsShow("rooms")
End case
