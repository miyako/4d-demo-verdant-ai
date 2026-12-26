// Runs every dashboard control's behaviour headlessly (no window): the state
// object stands in for the form. Writes test-results/verdant-dashboard.json.
//   tool4d --project Verdant.4DProject --data test-data/acceptance.4DD --skip-onstartup --startup-method=VD_TestDashboard
#DECLARE()

var $checks : Collection:=New collection
var $state : Object:=New object
var $dash : cs.VerdantDashboard:=cs.VerdantDashboard.new()
var $r : Object
var $before : Object
var $after : Object
var $code : Text:="VB-DASH-"+String(Current time; "HHMMSS")
var $batch : cs.PlantingBatchesEntity
var $service : cs.VerdantBatchService:=cs.VerdantBatchService.new()
var $basil : cs.CropVarietiesEntity:=ds.CropVarieties.query("varietyCode = :1"; "BAS-02").first()
var $room : cs.GrowingRoomsEntity:=ds.GrowingRooms.query("roomCode = :1"; "VR-03").first()
var $colors : Object
var $expectedHarvesting : Integer
var $folder : 4D.Folder
var $passed : Integer:=0
var $row : Object
var $pdfText : Text

$state.stateFilter:="all"
$state.textFilter:=""
$state.searchIndex:=0
$state.currentBatch:=Null

// refresh
$dash.refresh($state)
VD_Check($checks; "refresh loads open batches"; ($state.allRows.length>0) & ($state.batchRows.length=$state.allRows.length); "rows="+String($state.batchRows.length))
VD_Check($checks; "refresh writes a status line"; Position("open"; $state.statusText)>0; $state.statusText)

// filter by state and text
$state.stateFilter:="harvesting"
$dash.applyFilter($state)
$expectedHarvesting:=ds.PlantingBatches.query("state = :1"; "harvesting").length
VD_Check($checks; "state filter shows only harvesting batches"; $state.batchRows.length=$expectedHarvesting; "shown="+String($state.batchRows.length)+" expected="+String($expectedHarvesting))
$state.stateFilter:="all"
$state.textFilter:="basil"
$dash.applyFilter($state)
VD_Check($checks; "text filter finds the basil batch"; ($state.batchRows.length>=1) & ($state.batchRows[0].variety="Thai basil"); "shown="+String($state.batchRows.length))
$state.textFilter:=""
$dash.applyFilter($state)

// saved searches
$state.stateFilter:="harvesting"
$state.textFilter:=""
$before:=New object("count"; ds.SavedSearches.all().length)
$r:=$dash.saveSearch($state)
VD_Check($checks; "save search stores the current filter"; ($r.success) & (ds.SavedSearches.all().length=($before.count+1)); $state.detailText)
$state.stateFilter:="all"
$r:=$dash.nextSearch($state)
VD_Check($checks; "next saved search applies its stored filter"; ($r.success) & ($state.stateFilter="harvesting"); "stateFilter="+String($state.stateFilter))
$state.stateFilter:="all"

// theme cycling and colours
$before:=New object("theme"; ds.AppPreferences.all().first().theme; "appearance"; ds.AppPreferences.all().first().appearance)
$r:=$dash.cycleTheme($state)
$after:=New object("theme"; ds.AppPreferences.all().first().theme; "appearance"; ds.AppPreferences.all().first().appearance)
VD_Check($checks; "theme control changes the saved theme or appearance"; ($before.theme#$after.theme) | ($before.appearance#$after.appearance); $before.theme+"/"+$before.appearance+" -> "+$after.theme+"/"+$after.appearance)
$colors:=$dash.applyTheme($state)
VD_Check($checks; "applied colours follow the saved theme tokens"; ($colors.paper=cs.VerdantTheme.new().rgb(cs.VerdantTheme.new().tokens($after.theme; $after.appearance).paper)) & ($colors.theme=$after.theme); "paper="+String($colors.paper))
var $step : Integer
For ($step; 1; 5)
	$dash.cycleTheme($state)
End for
var $afterFirstStep : Object:=$after
$after:=New object("theme"; ds.AppPreferences.all().first().theme; "appearance"; ds.AppPreferences.all().first().appearance)
VD_Check($checks; "five further theme steps return to the same combination"; ($after.theme=$afterFirstStep.theme) & ($after.appearance=$afterFirstStep.appearance); $after.theme+"/"+$after.appearance)

// batch actions without a selected batch
$r:=$dash.advance($state)
VD_Check($checks; "advance without a selected batch is refused"; (Not($r.success)) & ($state.detailText="Select a batch first."); $state.detailText)
$r:=$dash.harvest($state)
VD_Check($checks; "harvest without a selected batch is refused"; Not($r.success); $state.detailText)
$r:=$dash.certificate($state)
VD_Check($checks; "certificate without a selected batch is refused"; Not($r.success); $state.detailText)

// a fresh batch selected in the window
$r:=$service.create($code; $basil.ID; $room.ID; 2; Current date)
VD_Check($checks; "test batch is created for the dashboard actions"; $r.success; $r.message)
$batch:=ds.PlantingBatches.get($r.batchID)
$state.currentBatch:=New object("batchID"; $batch.ID; "batchCode"; $code; "variety"; "Thai basil"; "room"; "VR-03"; "state"; "sown")
$r:=$dash.advance($state)
VD_Check($checks; "advance moves the selected batch to germinating"; ($r.success) & (ds.PlantingBatches.get($batch.ID).state="germinating"); $state.detailText)
$state.currentBatch.state:="germinating"
$r:=$dash.harvest($state)
VD_Check($checks; "harvest is refused before the batch is harvesting"; Not($r.success); $r.message)
$dash.advance($state)
$state.currentBatch.state:="growing"
$dash.advance($state)
$state.currentBatch.state:="harvesting"
$r:=$dash.harvest($state)
VD_Check($checks; "harvest on a harvesting batch records a lot"; ($r.success) & (Position("VH-"; $r.lotCode)=1); $state.detailText)
$r:=$dash.certificate($state)
VD_Check($checks; "certificate shows the latest lot of the batch"; ($r.success) & (Position("TRACEABILITY CERTIFICATE"; $state.detailText)>0); String(Length($state.detailText)))

// PDF actions write files from persisted records
$r:=$dash.pdf($state; "certificate")
$pdfText:=File($r.path).getText()
VD_Check($checks; "certificate PDF action writes a PDF file"; ($r.success) & File($r.path).exists & (Position("%PDF-1.4"; $pdfText)=1); $state.detailText)
$r:=$dash.pdf($state; "report")
$pdfText:=File($r.path).getText()
VD_Check($checks; "production report PDF action writes a PDF file"; ($r.success) & File($r.path).exists & (Position("%PDF-1.4"; $pdfText)=1); $state.detailText)

// external weather (network)
$r:=$dash.weather($state)
VD_Check($checks; "weather control returns current conditions (network)"; $r.success; $state.detailText)

// tutorial navigation
VD_Check($checks; "tutorial Back stops at step 1"; cs.VerdantTutorial.new().move(0; -1; 6)=0; "index=0")
VD_Check($checks; "tutorial Next stops at step 6"; cs.VerdantTutorial.new().move(5; 1; 6)=5; "index=5")
VD_Check($checks; "tutorial Next moves one step"; cs.VerdantTutorial.new().move(2; 1; 6)=3; "index=3")

For each ($row; $checks)
	If ($row.passed)
		$passed:=$passed+1
	End if
End for each

$folder:=Folder("/PACKAGE/test-results/")
$folder.create()
File("/PACKAGE/test-results/verdant-dashboard.json").setText(JSON Stringify({passed: $passed; total: $checks.length; checks: $checks}; *))
QUIT 4D
