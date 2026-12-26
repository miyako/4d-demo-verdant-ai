// Row builders for the operations views. Each function reads persisted records
// through the domain services and returns plain collections for list boxes.
// Nothing here writes data.

Function rooms() : Collection
	var $rows : Collection:=New collection
	var $room : cs.GrowingRoomsEntity
	var $reading : cs.EnvReadingsEntity
	var $open : cs.PlantingBatchesSelection
	var $row : Object
	For each ($room; ds.GrowingRooms.all().orderBy("roomCode asc"))
		$open:=ds.PlantingBatches.query("roomID = :1 and state # :2"; $room.ID; "closed")
		$reading:=ds.EnvReadings.query("roomID = :1"; $room.ID).orderBy("ID desc").first()
		$row:=New object
		$row.roomCode:=$room.roomCode
		$row.roomName:=$room.roomName
		$row.site:=$room.site
		$row.capacity:=$room.trayCapacity
		$row.traysInUse:=$open.sum("trays")
		$row.openBatches:=$open.length
		$row.tempC:=0
		$row.humidityPct:=0
		$row.co2ppm:=0
		If ($reading#Null)
			$row.tempC:=$reading.tempC
			$row.humidityPct:=$reading.humidityPct
			$row.co2ppm:=$reading.co2ppm
		End if
		$rows.push($row)
	End for each
	return $rows

// One row per batch: a stage is marked ● when reached and ○ when not.
Function timeline() : Collection
	var $rows : Collection:=New collection
	var $batch : cs.PlantingBatchesEntity
	var $stages : Collection:=New collection("sown"; "germinating"; "growing"; "harvesting"; "closed")
	var $reached : Integer
	var $row : Object
	var $i : Integer
	For each ($batch; ds.PlantingBatches.all().orderBy("sownOn asc"))
		$reached:=$stages.indexOf($batch.state)
		$row:=New object
		$row.batchCode:=$batch.batchCode
		$row.crop:=$batch.variety.commonName
		$row.room:=$batch.room.roomCode
		$row.sownOn:=VD_IsoDate($batch.sownOn)
		$row.state:=$batch.state
		For ($i; 0; 4)
			$row["stage"+String($i+1)]:="○"
			If (($i<=$reached) & ($reached>=0))
				$row["stage"+String($i+1)]:="●"
			End if
		End for
		$rows.push($row)
	End for each
	return $rows

// Weekly expected grams (bars) and the open-batch rows behind them.
Function forecast() : Object
	var $f : cs.VerdantForecast:=cs.VerdantForecast.new()
	var $out : Object:=New object
	$out.weeks:=$f.weeklyTotals()
	$out.batches:=$f.harvestRows()
	return $out

// One row per harvest lot with its grades, allocations and remaining grams.
Function ledger() : Collection
	var $rows : Collection:=New collection
	var $harvest : cs.HarvestsEntity
	var $service : cs.VerdantHarvestService:=cs.VerdantHarvestService.new()
	var $row : Object
	For each ($harvest; ds.Harvests.all().orderBy("ID asc"))
		$row:=New object
		$row.lotCode:=$harvest.lotCode
		$row.batchCode:=$harvest.batch.batchCode
		$row.crop:=$harvest.batch.variety.commonName
		$row.harvestedOn:=VD_IsoDate($harvest.harvestedOn)
		$row.gradeA:=$harvest.gradeAG
		$row.gradeB:=$harvest.gradeBG
		$row.reject:=$harvest.rejectG
		$row.allocated:=ds.Allocations.query("harvestID = :1"; $harvest.ID).sum("grams")
		$row.remaining:=$service.availableGrams($harvest.ID)
		$rows.push($row)
	End for each
	return $rows

// One row per allocation, with the lot it came from and its source (subscription or one-off).
Function allocations() : Collection
	var $rows : Collection:=New collection
	var $a : cs.AllocationsEntity
	var $sub : cs.SubscriptionsEntity
	var $row : Object
	For each ($a; ds.Allocations.all().orderBy("ID asc"))
		$row:=New object
		$row.allocatedOn:=VD_IsoDate($a.allocatedOn)
		$row.lotCode:=$a.harvest.lotCode
		$row.customer:=$a.customer
		$row.grams:=$a.grams
		$row.source:="one-off"
		If ($a.subscriptionID>0)
			$sub:=ds.Subscriptions.get($a.subscriptionID)
			If ($sub#Null)
				$row.source:=$sub.subCode
			End if
		End if
		$rows.push($row)
	End for each
	return $rows

// Nutrient stock rows, with a reorder flag.
Function nutrients() : Collection
	var $rows : Collection:=New collection
	var $src : Object
	var $row : Object
	For each ($src; cs.VerdantNutrientService.new().stockRows())
		$row:=New object
		$row.itemCode:=$src.itemCode
		$row.itemName:=$src.itemName
		$row.stockQty:=$src.stockQty
		$row.unit:=$src.unit
		$row.reorderLevel:=$src.reorderLevel
		$row.status:="ok"
		If ($src.lowStock)
			$row.status:="reorder"
		End if
		$rows.push($row)
	End for each
	return $rows

// Quality-control checks, newest first.
Function qualityChecks() : Collection
	var $rows : Collection:=New collection
	var $check : cs.QualityChecksEntity
	var $row : Object
	For each ($check; ds.QualityChecks.all().orderBy("ID desc"))
		$row:=New object
		$row.checkedOn:=VD_IsoDate($check.checkedOn)
		$row.batchCode:=$check.batch.batchCode
		$row.checkType:=$check.checkType
		$row.measured:=$check.measured
		$row.range:=String($check.minValue)+" - "+String($check.maxValue)
		$row.result:=Uppercase($check.result)
		$row.inspector:=$check.inspector
		$rows.push($row)
	End for each
	return $rows

// Subscriptions with the grams booked against harvests so far.
Function subscriptions() : Collection
	var $rows : Collection:=New collection
	var $sub : cs.SubscriptionsEntity
	var $row : Object
	For each ($sub; ds.Subscriptions.all().orderBy("subCode asc"))
		$row:=New object
		$row.subCode:=$sub.subCode
		$row.customer:=$sub.customer
		$row.crop:=$sub.variety.commonName
		$row.weeklyGrams:=$sub.weeklyGrams
		$row.status:=$sub.status
		$row.bookedGrams:=ds.Allocations.query("subscriptionID = :1"; $sub.ID).sum("grams")
		$rows.push($row)
	End for each
	return $rows
