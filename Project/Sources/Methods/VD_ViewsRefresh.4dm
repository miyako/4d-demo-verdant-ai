// Loads every operations view from the services and draws the harvest-forecast
// bars. Bars are the eight rectangles bar1..bar8, sized in proportion to the
// largest week. Form is the Views window's form.
#DECLARE()

var $views : cs.VerdantViews:=cs.VerdantViews.new()
var $forecast : Object:=$views.forecast()
var $max : Real:=0
var $i : Integer
var $height : Integer
var $grams : Real
var $left : Integer

Form.rowsRooms:=$views.rooms()
Form.rowsTimeline:=$views.timeline()
Form.rowsLedger:=$views.ledger()
Form.rowsAllocations:=$views.allocations()
Form.rowsNutrients:=$views.nutrients()
Form.rowsChecks:=$views.qualityChecks()
Form.rowsSubs:=$views.subscriptions()
Form.rowsForecast:=$forecast.batches

For each ($grams; $forecast.weeks.extract("grams"))
	If ($grams>$max)
		$max:=$grams
	End if
End for each

For ($i; 1; 8)
	$left:=232+((($i)-1)*102)
	$height:=0
	Form["val"+String($i)]:=""
	Form["wk"+String($i)]:=""
	If ($i<=$forecast.weeks.length)
		$grams:=$forecast.weeks[$i-1].grams
		If ($max>0)
			$height:=Round(($grams/$max)*260; 0)
		End if
		// Selective labelling: only the largest week carries a value; the table has them all.
		Form["val"+String($i)]:=""
		If (($max>0) & ($grams=$max))
			Form["val"+String($i)]:=String($grams; "###,##0")+" g (largest)"
		End if
		Form["wk"+String($i)]:="w/c "+$forecast.weeks[$i-1].week
	End if
	OBJECT SET COORDINATES(*; "bar"+String($i); $left; 420-$height; $left+84; 420)
End for
