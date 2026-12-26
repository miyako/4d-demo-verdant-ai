// Shows the traceability certificate of the most recent harvest of the selected batch.
#DECLARE()

var $batch : Object:=Form.currentBatch
var $harvest : cs.HarvestsEntity
var $result : Object

If ($batch=Null)
	Form.detailText:="Select a batch first."
	return
End if

$harvest:=ds.Harvests.query("batchID = :1"; $batch.batchID).orderBy("ID desc").first()
If ($harvest=Null)
	Form.detailText:="No harvest has been recorded for "+$batch.batchCode+" yet."
	return
End if

$result:=cs.VerdantCertificate.new().build($harvest.ID)
If ($result.success)
	Form.detailText:=$result.text
Else
	Form.detailText:=$result.message
End if
