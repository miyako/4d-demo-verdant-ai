// Acceptance scenario for the domain services. Run against a fresh data file:
//   tool4d --project Verdant.4DProject --data test-data/acceptance.4DD --create-data
//          --startup-method=VD_Test --skip-onstartup
// Writes /PACKAGE/test-results/verdant-acceptance.json and quits.
#DECLARE()

var $checks : Collection:=New collection
var $seed : Object
var $service : cs.VerdantBatchService:=cs.VerdantBatchService.new()
var $harvests : cs.VerdantHarvestService:=cs.VerdantHarvestService.new()
var $forecast : cs.VerdantForecast:=cs.VerdantForecast.new()
var $certificate : cs.VerdantCertificate:=cs.VerdantCertificate.new()
var $external : cs.VerdantExternalAPI:=cs.VerdantExternalAPI.new()
var $batch : cs.PlantingBatchesEntity
var $r : Object
var $before : Integer
var $availBefore : Real
var $harvestID : Integer
var $rows : Collection
var $weeks : Collection
var $totalExpected : Real
var $weekTotal : Real
var $row : Object
var $results : Object
var $folder : 4D.Folder

$seed:=VD_Seed()
VD_Check($checks; "seed creates three growing rooms, four varieties and four batches"; (ds.GrowingRooms.all().length=3) & (ds.CropVarieties.all().length=4) & (ds.PlantingBatches.all().length=4); "rooms="+String(ds.GrowingRooms.all().length)+" varieties="+String(ds.CropVarieties.all().length)+" batches="+String(ds.PlantingBatches.all().length))
VD_Check($checks; "seed reports success without error"; (Length($seed.error)=0) & $seed.seeded; $seed.error)

// Second seed must be a no-op (idempotent).
$r:=VD_Seed()
VD_Check($checks; "second seed does not duplicate data"; (ds.PlantingBatches.all().length=4) & (ds.Harvests.all().length=2); "batches="+String(ds.PlantingBatches.all().length))

// Lifecycle rules.
$batch:=ds.PlantingBatches.query("batchCode = :1"; "VB-2612-04").first()
$before:=ds.StateChanges.all().length
$r:=$service.advance($batch.ID; "growing")
VD_Check($checks; "skipping germinating is rejected"; (Not($r.success)) & (ds.PlantingBatches.get($batch.ID).state="sown"); $r.message)
VD_Check($checks; "rejected transition writes no audit record"; ds.StateChanges.all().length=$before; "audit="+String(ds.StateChanges.all().length))

$batch:=ds.PlantingBatches.query("batchCode = :1"; "VB-2611-03").first()
$r:=$service.advance($batch.ID; "growing")
VD_Check($checks; "repeating the current state is an idempotent success"; ($r.success) & ($r.idempotent); $r.message)
VD_Check($checks; "idempotent repeat writes no audit record"; ds.StateChanges.all().length=$before; "audit="+String(ds.StateChanges.all().length))

$r:=$service.advance($batch.ID; "harvesting")
VD_Check($checks; "growing advances to harvesting"; ($r.success) & (ds.PlantingBatches.get($batch.ID).state="harvesting"); $r.message)
VD_Check($checks; "transition writes exactly one audit record"; ds.StateChanges.all().length=($before+1); "audit="+String(ds.StateChanges.all().length))

// Business validation.
$r:=$service.create("VB-DUP"; ds.CropVarieties.query("varietyCode = :1"; "KAL-03").first().ID; ds.GrowingRooms.query("roomCode = :1"; "VR-02").first().ID; 99; !2026-12-26!)
VD_Check($checks; "batch over room tray capacity is rejected"; Not($r.success); $r.message)
$r:=$service.create("VB-2611-03"; 1; 1; 1; !2026-12-26!)
VD_Check($checks; "duplicate batch code is rejected"; Not($r.success); $r.message)

$batch:=ds.PlantingBatches.query("batchCode = :1"; "VB-2612-04").first()
$r:=$harvests.recordHarvest($batch.ID; 100; 0; 0; !2026-12-26!)
VD_Check($checks; "harvest on a batch that is not harvesting is rejected"; Not($r.success); $r.message)

// Harvest and allocation on the open batch.
$batch:=ds.PlantingBatches.query("batchCode = :1"; "VB-2610-02").first()
$r:=$harvests.recordHarvest($batch.ID; 1000; 500; 50; !2026-12-26!)
VD_Check($checks; "harvest records a lot code"; ($r.success) & (Position("VH-2026-"; $r.lotCode)=1); String($r.lotCode))
$harvestID:=$r.harvestID

$availBefore:=$harvests.availableGrams($harvestID)
VD_Check($checks; "available grams equal grade A plus grade B"; $availBefore=1500; String($availBefore))

$before:=ds.Allocations.all().length
$r:=$harvests.allocate($harvestID; "Overbook Test Co"; 1600)
VD_Check($checks; "over-allocation is rejected"; Not($r.success); $r.message)
VD_Check($checks; "rejected allocation saves nothing"; (ds.Allocations.all().length=$before) & ($harvests.availableGrams($harvestID)=$availBefore); "available="+String($harvests.availableGrams($harvestID)))

$r:=$harvests.allocate($harvestID; "Northline Subscription"; 1500)
VD_Check($checks; "allocation of exactly the remaining grams is accepted"; $r.success; $r.message)
VD_Check($checks; "remaining balance reaches zero"; $harvests.availableGrams($harvestID)=0; String($harvests.availableGrams($harvestID)))
$r:=$harvests.allocate($harvestID; "Late Order"; 1)
VD_Check($checks; "allocation against an exhausted lot is rejected"; Not($r.success); $r.message)

// Forecast reconciles to the open batches.
$rows:=$forecast.harvestRows()
VD_Check($checks; "forecast lists every open batch"; $rows.length=3; "open="+String($rows.length))
$totalExpected:=0
For each ($row; $rows)
	$totalExpected:=$totalExpected+$row.expectedGrams
End for each
$weeks:=$forecast.weeklyTotals()
$weekTotal:=0
For each ($row; $weeks)
	$weekTotal:=$weekTotal+$row.grams
End for each
VD_Check($checks; "weekly forecast totals reconcile to batch totals"; Abs($weekTotal-$totalExpected)<0.001; "weeks="+String($weekTotal)+" batches="+String($totalExpected))

// Certificate built from persisted records.
$r:=$certificate.build($harvestID)
File("/PACKAGE/test-results/certificate-sample.txt").setText($r.text)
VD_Check($checks; "traceability certificate is built from persisted lot"; ($r.success) & (Position("TRACEABILITY CERTIFICATE"; $r.text)>0) & (Position("Northline Subscription"; $r.text)>0); Substring($r.text; 1; 60))

// External services: real requests, reported honestly; not part of core integrity.
$results:=New object
$results.weather:=$external.weather(51.5074; -0.1278)
$results.taxon:=$external.taxon("Lactuca sativa")
VD_Check($checks; "Open-Meteo request returns current conditions (network)"; $results.weather.success; $results.weather.message)
VD_Check($checks; "GBIF species match returns a usage key (network)"; $results.taxon.success; $results.taxon.message)

var $passed : Integer:=0
For each ($row; $checks)
	If ($row.passed)
		$passed:=$passed+1
	End if
End for each

$folder:=Folder("/PACKAGE/test-results/")
$folder.create()
File("/PACKAGE/test-results/verdant-acceptance.json").setText(JSON Stringify({passed: $passed; total: $checks.length; checks: $checks; external: $results}; *))
QUIT 4D
