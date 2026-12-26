// PDF documents built from persisted records:
//   - traceability certificate for one harvest lot
//   - production report across batches, lots, forecast, nutrients, QC and subscriptions
// Each document is rendered by VerdantPDF and written to the given POSIX path.

Function certificatePDF($harvestID : Integer; $path : Text) : Object
	var $result : Object:={success: False; message: ""}
	var $built : Object:=cs.VerdantCertificate.new().build($harvestID)
	var $pdf : cs.VerdantPDF
	var $line : Text
	var $saved : Object

	If (Not($built.success))
		$result.message:=$built.message
		return $result
	End if

	$pdf:=cs.VerdantPDF.new("Traceability certificate")
	$pdf.line("Verdant - Traceability certificate"; 18; True)
	$pdf.gap(6)
	For each ($line; Split string($built.text; Char(10); sk ignore empty strings))
		If ($line=Uppercase($line))
			$pdf.gap(4)
			$pdf.line($line; 11; True)
		Else
			$pdf.line($line; 10; False)
		End if
	End for each
	$pdf.gap(14)
	$pdf.line("Generated from persisted Verdant records. Demonstration data."; 8; False)

	$saved:=$pdf.save($path)
	$result.success:=$saved.success
	$result.bytes:=$saved.bytes
	$result.pages:=$saved.pages
	$result.path:=$path
	If (Not($saved.success))
		$result.message:=$saved.message
	End if
	return $result

Function productionPDF($path : Text) : Object
	var $result : Object:={success: False; message: ""}
	var $pdf : cs.VerdantPDF:=cs.VerdantPDF.new("Verdant production report")
	var $saved : Object
	var $batch : cs.PlantingBatchesEntity
	var $harvest : cs.HarvestsEntity
	var $row : Object
	var $forecast : cs.VerdantForecast:=cs.VerdantForecast.new()
	var $service : cs.VerdantHarvestService:=cs.VerdantHarvestService.new()
	var $quality : cs.VerdantQualityService:=cs.VerdantQualityService.new()
	var $nutrients : Collection
	var $subs : cs.SubscriptionsSelection
	var $sub : cs.SubscriptionsEntity
	var $remaining : Real

	$pdf.line("Verdant - Production report"; 18; True)
	$pdf.line("Open batches, harvest lots, forecast, inputs and quality status"; 10; False)
	$pdf.gap(10)

	$pdf.line("OPEN BATCHES"; 11; True)
	For each ($row; $forecast.harvestRows())
		$pdf.line($row.batchCode+"  "+$row.variety+"  "+$row.room+"  "+$row.state+"  "+String($row.trays)+" trays  expected "+VD_IsoDate($row.expectedHarvest)+"  "+String($row.expectedGrams; "###,##0")+" g"; 9; False)
	End for each
	$pdf.gap(8)

	$pdf.line("HARVEST LOTS"; 11; True)
	For each ($harvest; ds.Harvests.all().orderBy("ID asc"))
		$remaining:=$service.availableGrams($harvest.ID)
		$pdf.line($harvest.lotCode+"  batch "+$harvest.batch.batchCode+"  A "+String($harvest.gradeAG; "###,##0")+" g  B "+String($harvest.gradeBG; "###,##0")+" g  reject "+String($harvest.rejectG; "###,##0")+" g  remaining "+String($remaining; "###,##0")+" g"; 9; False)
	End for each
	$pdf.gap(8)

	$pdf.line("QUALITY CONTROL BY BATCH"; 11; True)
	For each ($batch; ds.PlantingBatches.all().orderBy("batchCode asc"))
		$row:=$quality.summary($batch.ID)
		$pdf.line($batch.batchCode+"  checks "+String($row.total)+"  passed "+String($row.passed)+"  failed "+String($row.failed)+"  status "+$row.status; 9; False)
	End for each
	$pdf.gap(8)

	$pdf.line("NUTRIENT STOCK"; 11; True)
	For each ($row; cs.VerdantNutrientService.new().stockRows())
		var $flag : Text:="ok"
		If ($row.lowStock)
			$flag:="LOW"
		End if
		$pdf.line($row.itemCode+"  "+$row.itemName+"  "+String($row.stockQty)+" "+$row.unit+"  reorder at "+String($row.reorderLevel)+"  "+$flag; 9; False)
	End for each
	$pdf.gap(8)

	$pdf.line("SUBSCRIPTIONS"; 11; True)
	$subs:=ds.Subscriptions.query("status = :1"; "active")
	For each ($sub; $subs)
		$pdf.line($sub.subCode+"  "+$sub.customer+"  "+$sub.variety.commonName+"  "+String($sub.weeklyGrams; "###,##0")+" g per week"; 9; False)
	End for each

	$saved:=$pdf.save($path)
	$result.success:=$saved.success
	$result.bytes:=$saved.bytes
	$result.pages:=$saved.pages
	$result.path:=$path
	If (Not($saved.success))
		$result.message:=$saved.message
	End if
	return $result
