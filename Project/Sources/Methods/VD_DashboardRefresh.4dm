// Rebuilds the dashboard collections from persisted data and the current filter.
// Called from the form method (form context) so Form is the dashboard window's form.
#DECLARE()

var $forecast : cs.VerdantForecast:=cs.VerdantForecast.new()
var $filter : cs.VerdantBatchFilter:=cs.VerdantBatchFilter.new()
var $all : Collection:=$forecast.harvestRows()
var $grams : Real:=0
var $row : Object

For each ($row; $all)
	$grams:=$grams+$row.expectedGrams
End for each

Form.allRows:=$all
Form.batchRows:=$filter.apply($all; Form.stateFilter; Form.textFilter)
Form.statusText:=String($all.length)+" open  ·  "+String(Form.batchRows.length)+" shown  ·  "+String($grams; "###,##0")+" g expected  ·  "+String(ds.Harvests.all().length)+" lots"
