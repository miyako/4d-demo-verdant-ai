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
var $nutrients : cs.VerdantNutrientService:=cs.VerdantNutrientService.new()
var $quality : cs.VerdantQualityService:=cs.VerdantQualityService.new()
var $subs : cs.VerdantSubscriptionService:=cs.VerdantSubscriptionService.new()
var $prefsService : cs.VerdantPreferences:=cs.VerdantPreferences.new()
var $searches : cs.VerdantSavedSearch:=cs.VerdantSavedSearch.new()
var $filter : cs.VerdantBatchFilter:=cs.VerdantBatchFilter.new()
var $themes : cs.VerdantTheme:=cs.VerdantTheme.new()
var $reports : cs.VerdantReports:=cs.VerdantReports.new()
var $npk : cs.NutrientItemsEntity
var $basilLot : cs.HarvestsEntity
var $prefs : cs.AppPreferencesEntity
var $rowsIn : Collection
var $filtered : Collection
var $summary : Object
var $pdfPath : Text
var $pdfText : Text
var $pdfResult : Object
var $subResult : Object
var $savedCount : Integer
var $basil : cs.CropVarietiesEntity

$seed:=VD_Seed()
$basil:=ds.CropVarieties.query("varietyCode = :1"; "BAS-02").first()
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

// Nutrient stock: a use decrements stock and writes one use record, atomically.
$npk:=ds.NutrientItems.query("itemCode = :1"; "NPK-01").first()
$before:=ds.NutrientUses.all().length
$r:=$nutrients.consume($batch.ID; $npk.ID; 1; "test")
VD_Check($checks; "nutrient use on an open batch is accepted"; ($r.success) & (ds.NutrientItems.get($npk.ID).stockQty=(40-3-1)); "stock="+String(ds.NutrientItems.get($npk.ID).stockQty))
VD_Check($checks; "nutrient use writes exactly one use record"; ds.NutrientUses.all().length=($before+1); "uses="+String(ds.NutrientUses.all().length))
$r:=$nutrients.consume($batch.ID; $npk.ID; 500; "over-use")
VD_Check($checks; "nutrient use beyond stock is rejected and changes nothing"; (Not($r.success)) & (ds.NutrientItems.get($npk.ID).stockQty=36) & (ds.NutrientUses.all().length=($before+1)); $r.message)
$r:=$nutrients.consume(ds.PlantingBatches.query("batchCode = :1"; "VB-2609-01").first().ID; $npk.ID; 1; "closed batch")
VD_Check($checks; "nutrient use on a closed batch is rejected"; Not($r.success); $r.message)
$r:=$nutrients.receive($npk.ID; 4)
VD_Check($checks; "nutrient receipt increases stock"; ($r.success) & (ds.NutrientItems.get($npk.ID).stockQty=40); $r.message)

// Quality control: pass and fail feed the batch status.
$r:=$quality.record($batch.ID; "pH"; 6.0; 5.5; 6.5; "Test inspector")
VD_Check($checks; "in-range check records a pass"; ($r.success) & ($r.result="pass"); $r.message)
$r:=$quality.record(ds.PlantingBatches.query("batchCode = :1"; "VB-2610-02").first().ID; "EC"; 2.4; 0.8; 1.6; "Test inspector")
VD_Check($checks; "out-of-range check records a fail"; ($r.success) & ($r.result="fail"); $r.message)
$summary:=$quality.summary(ds.PlantingBatches.query("batchCode = :1"; "VB-2610-02").first().ID)
VD_Check($checks; "batch with a failed check reports FAIL"; $summary.status="FAIL"; "status="+$summary.status)
$summary:=$quality.summary(ds.PlantingBatches.query("batchCode = :1"; "VB-2612-04").first().ID)
VD_Check($checks; "batch without checks reports NONE"; $summary.status="NONE"; "status="+$summary.status)
$r:=$quality.record($batch.ID; "pH"; 7; 6.5; 5.5; "bad range")
VD_Check($checks; "check with inverted range is rejected"; Not($r.success); $r.message)

// Subscriptions: duplicate codes rejected, weekly grams booked once per harvest, never over balance.
$r:=$subs.create("SUB-002"; "Duplicate Co"; $basil.ID; 100; !2026-12-01!)
VD_Check($checks; "duplicate subscription code is rejected"; Not($r.success); $r.message)
$basilLot:=ds.Harvests.query("lotCode = :1"; "VH-2026-0002").first()
$subResult:=$subs.allocateDue($basilLot.ID)
VD_Check($checks; "active subscription is booked against the basil lot"; $subResult.booked=1; "booked="+String($subResult.booked))
VD_Check($checks; "subscription booking reduces the lot balance by weekly grams"; $harvests.availableGrams($basilLot.ID)=(2100-400); "available="+String($harvests.availableGrams($basilLot.ID)))
$subResult:=$subs.allocateDue($basilLot.ID)
VD_Check($checks; "repeat allocation for the same harvest books nothing twice"; ($subResult.booked=0) & ($subResult.skipped>=1); "booked="+String($subResult.booked))
$r:=$subs.create("SUB-099"; "Oversized Co"; $basil.ID; 99999; !2026-12-01!)
$subResult:=$subs.allocateDue($basilLot.ID)
VD_Check($checks; "subscription larger than the balance is not booked"; ($subResult.booked=0) & ($subResult.messages.length>=1) & ($harvests.availableGrams($basilLot.ID)=(2100-400)); String($subResult.messages.length)+" message(s); booked="+String($subResult.booked)+" skipped="+String($subResult.skipped)+" create="+$r.message+" subs="+String(ds.Subscriptions.all().length))

// Preferences: defaults on first use, validated save, persisted in the data file.
$prefs:=$prefsService.current()
VD_Check($checks; "preferences record is created with defaults"; ($prefs.theme="Verdant Classic") & ($prefs.appearance="light"); $prefs.theme+" / "+$prefs.appearance)
$r:=$prefsService.update("Orchard"; "dark"; "Deptford")
VD_Check($checks; "valid preferences are saved"; $r.success; $r.message)
$r:=$prefsService.update("Neon Pink"; "dark"; "Deptford")
VD_Check($checks; "unknown theme is rejected"; Not($r.success); $r.message)
$r:=$prefsService.update("Orchard"; "sepia"; "Deptford")
VD_Check($checks; "unknown appearance is rejected"; Not($r.success); $r.message)
$prefs:=ds.AppPreferences.all().first()
VD_Check($checks; "saved preferences are read back from the data file"; ($prefs.theme="Orchard") & ($prefs.appearance="dark") & ($prefs.defaultRegion="Deptford"); $prefs.theme+" / "+$prefs.appearance)
VD_Check($checks; "dark appearance changes the paper colour token"; $themes.tokens("Orchard"; "dark").paper#$themes.tokens("Orchard"; "light").paper; "dark paper="+$themes.tokens("Orchard"; "dark").paper)

// Tutorial content and colour conversion used by the dashboard.
VD_Check($checks; "guided tutorial has six steps with titles"; (cs.VerdantTutorial.new().steps().length=6) & (cs.VerdantTutorial.new().steps()[0].title#""); "steps="+String(cs.VerdantTutorial.new().steps().length))
VD_Check($checks; "theme colour conversion matches the hex value"; $themes.rgb("#7FB069")=8368233; "rgb="+String($themes.rgb("#7FB069")))

// Saved searches and filtering of the batch list.
$r:=$searches.save("Harvesting now"; "harvesting"; "")
VD_Check($checks; "saved search is stored"; $r.success; $r.message)
$r:=$searches.save("Harvesting now"; "harvesting"; "")
VD_Check($checks; "duplicate saved search name is rejected"; Not($r.success); $r.message)
VD_Check($checks; "saved search list contains the stored search"; $searches.list().length>=1; "count="+String($searches.list().length))

$rowsIn:=New collection
$rowsIn.push({batchCode: "VB-A"; variety: "Thai basil"; room: "VR-02"; state: "harvesting"})
$rowsIn.push({batchCode: "VB-B"; variety: "Curly kale"; room: "VR-01"; state: "growing"})
$rowsIn.push({batchCode: "VB-C"; variety: "Pea shoots"; room: "VR-03"; state: "harvesting"})
$filtered:=$filter.apply($rowsIn; "harvesting"; "")
VD_Check($checks; "state filter keeps only matching batches"; $filtered.length=2; "rows="+String($filtered.length))
$filtered:=$filter.apply($rowsIn; "all"; "kale")
VD_Check($checks; "text filter matches crop names case-insensitively"; ($filtered.length=1) & ($filtered[0].batchCode="VB-B"); "rows="+String($filtered.length))

// PDF documents: files exist, are non-empty and start with the PDF header.
$pdfPath:="/PACKAGE/test-results/certificate-"+$basilLot.lotCode+".pdf"
$pdfResult:=$reports.certificatePDF($basilLot.ID; $pdfPath)
$pdfText:=File($pdfPath).getText()
VD_Check($checks; "certificate PDF file exists and is non-empty"; ($pdfResult.success) & File($pdfPath).exists & (File($pdfPath).size>0) & (Position("%PDF-1.4"; $pdfText)=1); "bytes="+String($pdfResult.bytes)+" pages="+String($pdfResult.pages))
$pdfPath:="/PACKAGE/test-results/production-report.pdf"
$pdfResult:=$reports.productionPDF($pdfPath)
$pdfText:=File($pdfPath).getText()
VD_Check($checks; "production report PDF file exists and is non-empty"; ($pdfResult.success) & File($pdfPath).exists & (File($pdfPath).size>0) & (Position("%PDF-1.4"; $pdfText)=1); "bytes="+String($pdfResult.bytes)+" pages="+String($pdfResult.pages))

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
