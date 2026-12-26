// Second-process persistence check. Run against the data file left by VD_Test,
// after that process has quit:
//   tool4d --project Verdant.4DProject --data test-data/acceptance.4DD --startup-method=VD_Reopen --skip-onstartup
// Verifies that business records survived the restart. Writes verdant-reopen.json.
#DECLARE()

var $checks : Collection:=New collection
var $harvests : cs.VerdantHarvestService:=cs.VerdantHarvestService.new()
var $lot : cs.HarvestsEntity
var $folder : 4D.Folder
var $passed : Integer:=0
var $row : Object

VD_Check($checks; "three harvests persisted"; ds.Harvests.all().length=3; "harvests="+String(ds.Harvests.all().length))
VD_Check($checks; "three allocations persisted"; ds.Allocations.all().length=3; "allocations="+String(ds.Allocations.all().length))
VD_Check($checks; "batch states persisted"; (ds.PlantingBatches.query("batchCode = :1"; "VB-2609-01").first().state="closed") & (ds.PlantingBatches.query("batchCode = :1"; "VB-2610-02").first().state="harvesting") & (ds.PlantingBatches.query("batchCode = :1"; "VB-2611-03").first().state="harvesting") & (ds.PlantingBatches.query("batchCode = :1"; "VB-2612-04").first().state="sown"); "states checked")
$lot:=ds.Harvests.query("lotCode = :1"; "VH-2026-0003").first()
VD_Check($checks; "allocated lot balance persisted as zero"; ($lot#Null) & ($harvests.availableGrams($lot.ID)=0); "lot="+String($lot#Null))
VD_Check($checks; "audit trail persisted for every transition"; ds.StateChanges.all().length=10; "audit="+String(ds.StateChanges.all().length))

For each ($row; $checks)
	If ($row.passed)
		$passed:=$passed+1
	End if
End for each

$folder:=Folder("/PACKAGE/test-results/")
$folder.create()
File("/PACKAGE/test-results/verdant-reopen.json").setText(JSON Stringify({passed: $passed; total: $checks.length; checks: $checks}; *))
QUIT 4D
