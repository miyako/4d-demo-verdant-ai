// Writes a PDF for the dashboard. $kind is "certificate" (latest harvest of the
// selected batch) or "report" (production report across the database).
#DECLARE($kind : Text)

var $batch : Object:=Form.currentBatch
var $harvest : cs.HarvestsEntity
var $result : Object
var $folder : 4D.Folder:=Folder("/PACKAGE/output/")

$folder.create()

If ($kind="report")
	$result:=cs.VerdantReports.new().productionPDF("/PACKAGE/output/production-report.pdf")
Else
	If ($batch=Null)
		Form.detailText:="Select a batch first."
		return
	End if
	$harvest:=ds.Harvests.query("batchID = :1"; $batch.batchID).orderBy("ID desc").first()
	If ($harvest=Null)
		Form.detailText:="No harvest has been recorded for "+$batch.batchCode+" yet."
		return
	End if
	$result:=cs.VerdantReports.new().certificatePDF($harvest.ID; "/PACKAGE/output/certificate-"+$harvest.lotCode+".pdf")
End if

If ($result.success)
	Form.detailText:="PDF written: "+$result.path+"  ("+String($result.pages)+" page(s), "+String($result.bytes)+" bytes)"
Else
	Form.detailText:="PDF not written: "+$result.message
End if
