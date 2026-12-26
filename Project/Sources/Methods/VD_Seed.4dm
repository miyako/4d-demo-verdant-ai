// Deterministic, non-destructive demo seeding. It runs only on an empty data
// file (no growing rooms yet); existing user data is never modified.
// All demo changes go through the domain services, so the seeded lifecycle
// and allocations obey the same rules as user actions.
#DECLARE() -> $result : Object

var $service : cs.VerdantBatchService
var $harvests : cs.VerdantHarvestService
var $r : Object
var $room1 : cs.GrowingRoomsEntity
var $room2 : cs.GrowingRoomsEntity
var $room3 : cs.GrowingRoomsEntity
var $butter : cs.CropVarietiesEntity
var $basil : cs.CropVarietiesEntity
var $kale : cs.CropVarietiesEntity
var $pea : cs.CropVarietiesEntity
var $harvestID : Integer
var $batchID : Integer
var $reading : cs.EnvReadingsEntity
var $state : Text
var $error : Text

$result:={seeded: False; error: ""}
If (ds.GrowingRooms.all().length>0)
	return $result
End if

Try
	START TRANSACTION

	$room1:=ds.GrowingRooms.new()
	$room1.roomCode:="VR-01"
	$room1.roomName:="Dock Room A"
	$room1.site:="Hackney Wick"
	$room1.areaM2:=120
	$room1.trayCapacity:=60
	$room1.targetTempC:=20
	$room1.save()

	$room2:=ds.GrowingRooms.new()
	$room2.roomCode:="VR-02"
	$room2.roomName:="Canopy Bay"
	$room2.site:="Hackney Wick"
	$room2.areaM2:=80
	$room2.trayCapacity:=48
	$room2.targetTempC:=22
	$room2.save()

	$room3:=ds.GrowingRooms.new()
	$room3.roomCode:="VR-03"
	$room3.roomName:="Cold Chain Vault"
	$room3.site:="Deptford"
	$room3.areaM2:=60
	$room3.trayCapacity:=40
	$room3.targetTempC:=16
	$room3.save()

	$butter:=ds.CropVarieties.new()
	$butter.varietyCode:="BUT-01"
	$butter.commonName:="Butterhead lettuce"
	$butter.latinName:="Lactuca sativa"
	$butter.targetDays:=35
	$butter.expectedGPerTray:=180
	$butter.save()

	$basil:=ds.CropVarieties.new()
	$basil.varietyCode:="BAS-02"
	$basil.commonName:="Thai basil"
	$basil.latinName:="Ocimum basilicum"
	$basil.targetDays:=42
	$basil.expectedGPerTray:=140
	$basil.save()

	$kale:=ds.CropVarieties.new()
	$kale.varietyCode:="KAL-03"
	$kale.commonName:="Curly kale"
	$kale.latinName:="Brassica oleracea"
	$kale.targetDays:=40
	$kale.expectedGPerTray:=220
	$kale.save()

	$pea:=ds.CropVarieties.new()
	$pea.varietyCode:="PEA-04"
	$pea.commonName:="Pea shoots"
	$pea.latinName:="Pisum sativum"
	$pea.targetDays:=18
	$pea.expectedGPerTray:=260
	$pea.save()

	VALIDATE TRANSACTION
Catch
	CANCEL TRANSACTION
	$error:=VD_LastError()
End try
If (Length($error)>0)
	$result.error:="Seed rolled back: "+$error
	return $result
End if

// Batches are created through the service, then moved along the lifecycle.
$service:=cs.VerdantBatchService.new()
$r:=$service.create("VB-2609-01"; $butter.ID; $room1.ID; 30; !2026-09-01!)
$batchID:=$r.batchID
For each ($state; New collection("germinating"; "growing"; "harvesting"))
	$service.advance($batchID; $state)
End for each
$harvests:=cs.VerdantHarvestService.new()
$r:=$harvests.recordHarvest($batchID; 4200; 900; 350; !2026-10-14!)
$harvestID:=$r.harvestID
$harvests.allocate($harvestID; "Riverside Kitchens"; 3000)
$harvests.allocate($harvestID; "Marsh Grocers"; 1800)
$service.advance($batchID; "closed")

$r:=$service.create("VB-2610-02"; $basil.ID; $room2.ID; 24; !2026-10-15!)
$batchID:=$r.batchID
For each ($state; New collection("germinating"; "growing"; "harvesting"))
	$service.advance($batchID; $state)
End for each
$harvests.recordHarvest($batchID; 1500; 600; 80; !2026-12-20!)

$r:=$service.create("VB-2611-03"; $kale.ID; $room1.ID; 20; !2026-11-05!)
$service.advance($r.batchID; "germinating")
$service.advance($r.batchID; "growing")

$service.create("VB-2612-04"; $pea.ID; $room3.ID; 12; !2026-12-10!)

// Nutrient stock, quality checks and subscriptions (all through the services).
var $nutrientNPK : cs.NutrientItemsEntity
var $nutrientCa : cs.NutrientItemsEntity
var $qualityService : cs.VerdantQualityService:=cs.VerdantQualityService.new()
var $nutrientService : cs.VerdantNutrientService:=cs.VerdantNutrientService.new()
var $subService : cs.VerdantSubscriptionService:=cs.VerdantSubscriptionService.new()
var $butterBatch : cs.PlantingBatchesEntity:=ds.PlantingBatches.query("batchCode = :1"; "VB-2609-01").first()
var $basilBatch : cs.PlantingBatchesEntity:=ds.PlantingBatches.query("batchCode = :1"; "VB-2610-02").first()

$nutrientNPK:=ds.NutrientItems.new()
$nutrientNPK.itemCode:="NPK-01"
$nutrientNPK.itemName:="Nutrient A (3-1-4)"
$nutrientNPK.unit:="L"
$nutrientNPK.stockQty:=40
$nutrientNPK.reorderLevel:=10
$nutrientNPK.supplier:="Hydro Supply Co"
$nutrientNPK.save()

$nutrientCa:=ds.NutrientItems.new()
$nutrientCa.itemCode:="CAL-02"
$nutrientCa.itemName:="Calcium nitrate"
$nutrientCa.unit:="kg"
$nutrientCa.stockQty:=12
$nutrientCa.reorderLevel:=5
$nutrientCa.supplier:="Hydro Supply Co"
$nutrientCa.save()

$nutrientService.consume($basilBatch.ID; $nutrientNPK.ID; 3; "weekly feed")

$qualityService.record($butterBatch.ID; "pH"; 5.9; 5.5; 6.5; "M. Okafor")
$qualityService.record($butterBatch.ID; "EC (mS/cm)"; 1.2; 0.8; 1.6; "M. Okafor")
$qualityService.record($basilBatch.ID; "pH"; 7.1; 5.5; 6.5; "M. Okafor")

$subService.create("SUB-001"; "Riverside Kitchens"; $butter.ID; 600; !2026-09-01!)
$subService.create("SUB-002"; "Northline Subscription"; $basil.ID; 400; !2026-10-01!)

// Environmental readings for each room (deterministic values).
$reading:=ds.EnvReadings.new()
$reading.roomID:=$room1.ID
$reading.measuredOn:=!2026-12-20!
$reading.tempC:=20.4
$reading.humidityPct:=64
$reading.co2ppm:=900
$reading.source:="seed"
$reading.save()

$reading:=ds.EnvReadings.new()
$reading.roomID:=$room2.ID
$reading.measuredOn:=!2026-12-20!
$reading.tempC:=22.1
$reading.humidityPct:=71
$reading.co2ppm:=1050
$reading.source:="seed"
$reading.save()

$reading:=ds.EnvReadings.new()
$reading.roomID:=$room3.ID
$reading.measuredOn:=!2026-12-20!
$reading.tempC:=15.8
$reading.humidityPct:=58
$reading.co2ppm:=620
$reading.source:="seed"
$reading.save()

$result.seeded:=True
