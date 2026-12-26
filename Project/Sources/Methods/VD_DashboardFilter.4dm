// Applies the filter typed in the state and text fields to the batch list.
#DECLARE()

If (Length(Form.stateFilter)=0)
	Form.stateFilter:="all"
End if
VD_DashboardRefresh()
Form.detailText:="Filter: state "+Form.stateFilter+", text '"+Form.textFilter+"'  ·  "+String(Form.batchRows.length)+" batch(es) shown."
