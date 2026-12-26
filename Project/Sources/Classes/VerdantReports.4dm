// PDF documents built from persisted records, printed through the 4D print
// engine (VD_PrintPDF -> CertificatePrint printer form, destination: print to file):
//   - traceability certificate for one harvest lot
//   - production report across batches, lots, forecast, quality, inputs and subscriptions
// Each function returns {success, path, bytes, pages, message}.

Function certificatePDF($harvestID : Integer; $path : Text) : Object
	var $built : Object:=cs.VerdantCertificate.new().build($harvestID)
	var $lines : Collection:=New collection
	var $line : Text
	var $result : Object

	If (Not($built.success))
		return {success: False; path: $path; bytes: 0; pages: 0; message: $built.message}
	End if

	$lines.push("Verdant - traceability certificate")
	$lines.push("")
	For each ($line; Split string($built.text; Char(10); sk ignore empty strings))
		$lines.push($line)
	End for each
	$lines.push("")
	$lines.push("Generated from persisted Verdant records. Demonstration data.")

	$result:=VD_PrintPDF($path; $lines; 66)
	return $result

Function productionPDF($path : Text) : Object
	var $lines : Collection:=New collection
	var $batch : cs.PlantingBatchesEntity
	var $harvest : cs.HarvestsEntity
	var $row : Object
	var $forecast : cs.VerdantForecast:=cs.VerdantForecast.new()
	var $service : cs.VerdantHarvestService:=cs.VerdantHarvestService.new()
	var $quality : cs.VerdantQualityService:=cs.VerdantQualityService.new()
	var $stock : Object
	var $sub : cs.SubscriptionsEntity
	var $flag : Text

	$lines.push("Verdant - production report")
	$lines.push("Open batches, harvest lots, forecast, inputs and quality status")
	$lines.push("")

	$lines.push("OPEN BATCHES")
	For each ($row; $forecast.harvestRows())
		$lines.push("  "+$row.batchCode+"  "+$row.variety+"  "+$row.room+"  "+$row.state+"  "+String($row.trays)+" trays  expected "+VD_IsoDate($row.expectedHarvest)+"  "+String($row.expectedGrams; "###,##0")+" g")
	End for each
	$lines.push("")

	$lines.push("HARVEST LOTS")
	For each ($harvest; ds.Harvests.all().orderBy("ID asc"))
		$lines.push("  "+$harvest.lotCode+"  batch "+$harvest.batch.batchCode+"  A "+String($harvest.gradeAG; "###,##0")+" g  B "+String($harvest.gradeBG; "###,##0")+" g  reject "+String($harvest.rejectG; "###,##0")+" g  remaining "+String($service.availableGrams($harvest.ID); "###,##0")+" g")
	End for each
	$lines.push("")

	$lines.push("QUALITY CONTROL BY BATCH")
	For each ($batch; ds.PlantingBatches.all().orderBy("batchCode asc"))
		$row:=$quality.summary($batch.ID)
		$lines.push("  "+$batch.batchCode+"  checks "+String($row.total)+"  passed "+String($row.passed)+"  failed "+String($row.failed)+"  status "+$row.status)
	End for each
	$lines.push("")

	$lines.push("NUTRIENT STOCK")
	For each ($stock; cs.VerdantNutrientService.new().stockRows())
		$flag:="ok"
		If ($stock.lowStock)
			$flag:="LOW"
		End if
		$lines.push("  "+$stock.itemCode+"  "+$stock.itemName+"  "+String($stock.stockQty)+" "+$stock.unit+"  reorder at "+String($stock.reorderLevel)+"  "+$flag)
	End for each
	$lines.push("")

	$lines.push("SUBSCRIPTIONS (active)")
	For each ($sub; ds.Subscriptions.query("status = :1"; "active"))
		$lines.push("  "+$sub.subCode+"  "+$sub.customer+"  "+$sub.variety.commonName+"  "+String($sub.weeklyGrams; "###,##0")+" g per week")
	End for each

	return VD_PrintPDF($path; $lines; 66)
