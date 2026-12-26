// Moves the selected batch to its next lifecycle state through the batch service.
#DECLARE()

var $batch : Object:=Form.currentBatch
var $service : cs.VerdantBatchService:=cs.VerdantBatchService.new()
var $result : Object

If ($batch=Null)
	Form.detailText:="Select a batch first."
	return
End if

$result:=$service.advance($batch.batchID; $service.nextState($batch.state))
Form.detailText:=$result.message
VD_DashboardRefresh()
