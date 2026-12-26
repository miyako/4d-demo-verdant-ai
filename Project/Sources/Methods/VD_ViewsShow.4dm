// Shows one operations view and hides the others. The window title line names the view.
#DECLARE($view : Text)

var $name : Text
var $i : Integer
var $all : Collection:=New collection("lbRooms"; "lbTimeline"; "lbLedger"; "lbAllocations"; "lbNutrients"; "lbChecks"; "lbSubs"; "lbForecast")

Form.activeView:=$view
OBJECT SET VISIBLE(*; "rChartNote"; $view="forecast")

For each ($name; $all)
	OBJECT SET VISIBLE(*; $name; False)
End for each
For ($i; 1; 8)
	OBJECT SET VISIBLE(*; "bar"+String($i); False)
	OBJECT SET VISIBLE(*; "val"+String($i); False)
	OBJECT SET VISIBLE(*; "wk"+String($i); False)
End for

Case of
	: ($view="rooms")
		OBJECT SET VISIBLE(*; "lbRooms"; True)
		Form.viewTitle:="Growing rooms  ·  capacity, trays in use and the latest room reading"
	: ($view="timeline")
		OBJECT SET VISIBLE(*; "lbTimeline"; True)
		Form.viewTitle:="Crop lifecycle  ·  ● marks the stages each batch has reached"
	: ($view="forecast")
		For ($i; 1; 8)
			OBJECT SET VISIBLE(*; "bar"+String($i); True)
			OBJECT SET VISIBLE(*; "val"+String($i); True)
			OBJECT SET VISIBLE(*; "wk"+String($i); True)
		End for
		OBJECT SET VISIBLE(*; "lbForecast"; True)
		Form.viewTitle:="Harvest forecast  ·  expected grams per week from open batches"
	: ($view="ledger")
		OBJECT SET VISIBLE(*; "lbLedger"; True)
		Form.viewTitle:="Production ledger  ·  grades, allocations and remaining grams per lot"
	: ($view="allocations")
		OBJECT SET VISIBLE(*; "lbAllocations"; True)
		Form.viewTitle:="Allocations  ·  one-off and subscription bookings against lots"
	: ($view="inputs")
		OBJECT SET VISIBLE(*; "lbNutrients"; True)
		OBJECT SET VISIBLE(*; "lbChecks"; True)
		Form.viewTitle:="Nutrients and quality checks  ·  stock levels above, checks below"
	: ($view="subs")
		OBJECT SET VISIBLE(*; "lbSubs"; True)
		Form.viewTitle:="Subscriptions  ·  weekly grams and what has been booked"
End case
