// Traceability certificate for one harvest lot. Built only from persisted
// records: the harvest, its batch, variety, room, lifecycle audit trail and
// allocations. Returns plain text; PDF rendering is not implemented yet.

Function build($harvestID : Integer) : Object
	var $result : Object:={success: False; message: ""; text: ""}
	var $harvest : cs.HarvestsEntity:=ds.Harvests.get($harvestID)
	If ($harvest=Null)
		$result.message:="Harvest does not exist."
		return $result
	End if

	var $batch : cs.PlantingBatchesEntity:=$harvest.batch
	var $lines : Collection:=New collection
	var $change : cs.StateChangesEntity
	var $alloc : cs.AllocationsEntity


	$lines.push("VERDANT — TRACEABILITY CERTIFICATE")
	$lines.push("Lot "+$harvest.lotCode)
	$lines.push("")
	$lines.push("Batch        "+$batch.batchCode)
	$lines.push("Crop         "+$batch.variety.commonName+" ("+$batch.variety.latinName+")")
	$lines.push("Room         "+$batch.room.roomCode+" · "+$batch.room.roomName+" · "+$batch.room.site)
	$lines.push("Trays        "+String($batch.trays))
	$lines.push("Sown         "+VD_IsoDate($batch.sownOn))
	$lines.push("Harvested    "+VD_IsoDate($harvest.harvestedOn))
	$lines.push("")
	$lines.push("Grade A      "+String($harvest.gradeAG; "###,##0")+" g")
	$lines.push("Grade B      "+String($harvest.gradeBG; "###,##0")+" g")
	$lines.push("Rejected     "+String($harvest.rejectG; "###,##0")+" g")
	$lines.push("")
	$lines.push("LIFECYCLE")
	For each ($change; ds.StateChanges.query("batchID = :1"; $batch.ID).orderBy("ID asc"))
		$lines.push("  "+$change.changedAt+"  "+$change.fromState+" → "+$change.toState)
	End for each
	$lines.push("")
	$lines.push("QUALITY CONTROL")
	var $qc : cs.QualityChecksEntity
	var $qcSummary : Object:=cs.VerdantQualityService.new().summary($batch.ID)
	For each ($qc; ds.QualityChecks.query("batchID = :1"; $batch.ID).orderBy("ID asc"))
		$lines.push("  "+VD_IsoDate($qc.checkedOn)+"  "+$qc.checkType+"  "+String($qc.measured)+"  range "+String($qc.minValue)+"-"+String($qc.maxValue)+"  "+Uppercase($qc.result)+"  "+$qc.inspector)
	End for each
	$lines.push("  Batch status  "+$qcSummary.status)
	$lines.push("")
	$lines.push("ALLOCATIONS")
	For each ($alloc; ds.Allocations.query("harvestID = :1"; $harvestID).orderBy("ID asc"))
		If ($alloc.subscriptionID>0)
			$lines.push("  "+$alloc.customer+"  "+String($alloc.grams; "###,##0")+" g  (subscription)")
		Else
			$lines.push("  "+$alloc.customer+"  "+String($alloc.grams; "###,##0")+" g")
		End if
	End for each
	$lines.push("  Remaining unallocated  "+String(cs.VerdantHarvestService.new().availableGrams($harvestID); "###,##0")+" g")

	$result.success:=True
	$result.text:=$lines.join(Char(Line feed))
	return $result
