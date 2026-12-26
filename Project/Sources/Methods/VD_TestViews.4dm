// Checks each operations view's rows against the persisted records.
// Form-level behaviour (visibility, bars) needs a window and is not run here.
//   tool4d --project Verdant.4DProject --data test-data/acceptance.4DD --skip-onstartup --startup-method=VD_TestViews
#DECLARE()

var $checks : Collection:=New collection
var $views : cs.VerdantViews:=cs.VerdantViews.new()
var $rows : Collection
var $forecast : Object
var $total : Real
var $row : Object
var $found : Object
var $passed : Integer:=0
var $folder : 4D.Folder

$rows:=$views.rooms()
VD_Check($checks; "rooms view lists every growing room"; $rows.length=ds.GrowingRooms.all().length; "rows="+String($rows.length))
VD_Check($checks; "rooms view shows capacity and trays in use"; ($rows[0].capacity>0) & ($rows.extract("traysInUse").length=$rows.length); "first="+$rows[0].roomCode)

$rows:=$views.timeline()
VD_Check($checks; "timeline has one row per batch"; $rows.length=ds.PlantingBatches.all().length; "rows="+String($rows.length))
$found:=Null
For each ($row; $rows)
	If ($row.batchCode="VB-2610-02")
		$found:=$row
	End if
End for each
VD_Check($checks; "timeline marks harvesting batch: reached to stage 4, not closed"; ($found#Null) & ($found.stage4="●") & ($found.stage5="○"); $found.state)

$forecast:=$views.forecast()
$total:=0
For each ($row; $forecast.batches)
	$total:=$total+$row.expectedGrams
End for each
VD_Check($checks; "forecast batches are the open batches"; $forecast.batches.length=ds.PlantingBatches.query("state # :1"; "closed").length; "open="+String($forecast.batches.length))
VD_Check($checks; "forecast weeks add up to the batch totals"; Abs($forecast.weeks.extract("grams").sum()-$total)<0.001; "total="+String($total))
VD_Check($checks; "forecast fits the eight bar rectangles"; $forecast.weeks.length<=8; "weeks="+String($forecast.weeks.length))

$rows:=$views.ledger()
VD_Check($checks; "ledger has one row per harvest lot"; $rows.length=ds.Harvests.all().length; "rows="+String($rows.length))
$found:=Null
For each ($row; $rows)
	If ($row.lotCode="VH-2026-0002")
		$found:=$row
	End if
End for each
VD_Check($checks; "ledger remaining equals grade A + B minus allocations"; ($found#Null) & ($found.remaining=($found.gradeA+$found.gradeB-$found.allocated)); "remaining="+String($found.remaining))

$rows:=$views.allocations()
VD_Check($checks; "allocations view lists every allocation"; $rows.length=ds.Allocations.all().length; "rows="+String($rows.length))
VD_Check($checks; "allocation from a subscription shows its code"; $rows.query("source = :1"; "SUB-002").length>=1; "sub rows="+String($rows.query("source = :1"; "SUB-002").length))

$rows:=$views.nutrients()
VD_Check($checks; "inputs view lists every nutrient item"; $rows.length=ds.NutrientItems.all().length; "rows="+String($rows.length))
$rows:=$views.qualityChecks()
VD_Check($checks; "quality view lists every quality check"; $rows.length=ds.QualityChecks.all().length; "rows="+String($rows.length))
VD_Check($checks; "quality view shows PASS or FAIL"; $rows.query("result = :1 or result = :2"; "PASS"; "FAIL").length=$rows.length; "rows="+String($rows.length))

$rows:=$views.subscriptions()
VD_Check($checks; "subscriptions view lists every subscription"; $rows.length=ds.Subscriptions.all().length; "rows="+String($rows.length))
$found:=Null
For each ($row; $rows)
	If ($row.subCode="SUB-002")
		$found:=$row
	End if
End for each
VD_Check($checks; "subscription bookings match the allocations that reference it"; ($found#Null) & ($found.bookedGrams=ds.Allocations.query("subscriptionID = :1"; ds.Subscriptions.query("subCode = :1"; "SUB-002").first().ID).sum("grams")); "booked="+String($found.bookedGrams))

For each ($row; $checks)
	If ($row.passed)
		$passed:=$passed+1
	End if
End for each

$folder:=Folder("/PACKAGE/test-results/")
$folder.create()
File("/PACKAGE/test-results/verdant-views.json").setText(JSON Stringify({passed: $passed; total: $checks.length; checks: $checks}; *))
QUIT 4D
