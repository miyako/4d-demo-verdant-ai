// Harvest forecast derived from live batch records: expected harvest date is
// the sowing date plus the variety's target cycle; expected grams are trays
// multiplied by the variety's yield per tray. Nothing here is stored.

// Open batches (not closed) with their expected harvest date and grams.
Function harvestRows() : Collection
	var $rows : Collection:=New collection
	var $batch : cs.PlantingBatchesEntity
	var $expected : Date
	var $grams : Real
	For each ($batch; ds.PlantingBatches.query("state # :1"; "closed").orderBy("sownOn asc"))
		$expected:=$batch.sownOn+$batch.variety.targetDays
		$grams:=$batch.trays*$batch.variety.expectedGPerTray
		$rows.push({batchID: $batch.ID; batchCode: $batch.batchCode; variety: $batch.variety.commonName; room: $batch.room.roomCode; state: $batch.state; trays: $batch.trays; expectedHarvest: $expected; expectedGrams: $grams})
	End for each
	return $rows

// Expected grams grouped by the Monday of the expected harvest week (ISO week start).
Function weeklyTotals() : Collection
	var $buckets : Object:={}
	var $row : Object
	var $key : Text
	var $monday : Date
	For each ($row; This.harvestRows())
		// Day number: 1 = Sunday ... 7 = Saturday, so (n+5)%7 is days since Monday.
		$monday:=$row.expectedHarvest-((Day number($row.expectedHarvest)+5)%7)
		$key:=VD_IsoDate($monday)
		If ($buckets[$key]=Null)
			$buckets[$key]:=0
		End if
		$buckets[$key]:=$buckets[$key]+$row.expectedGrams
	End for each
	var $out : Collection:=New collection
	For each ($key; $buckets)
		$out.push({week: $key; grams: $buckets[$key]})
	End for each
	return $out.orderBy("week asc")
