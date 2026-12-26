// Demonstration harvest: records one fixed harvest against the selected batch,
// which must be in the harvesting state. The service enforces that rule.
#DECLARE()

var $batch : Object:=Form.currentBatch
var $result : Object

If ($batch=Null)
	Form.detailText:="Select a batch first."
	return
End if

$result:=cs.VerdantHarvestService.new().recordHarvest($batch.batchID; 900; 300; 40; Current date)
Form.detailText:=$result.message
VD_DashboardRefresh()
