// Applies the next saved search in turn to the filter fields and the batch list.
#DECLARE()

var $searches : Collection:=cs.VerdantSavedSearch.new().list()
var $picked : Object

If ($searches.length=0)
	Form.detailText:="No saved searches yet. Set a filter and choose Save search."
	return
End if

Form.searchIndex:=(Num(Form.searchIndex)+1)%$searches.length
$picked:=$searches[Form.searchIndex]
Form.stateFilter:=$picked.stateFilter
Form.textFilter:=$picked.textFilter
VD_DashboardRefresh()
Form.detailText:="Saved search "+$picked.name+" applied  ·  "+String(Form.batchRows.length)+" batch(es) shown."
