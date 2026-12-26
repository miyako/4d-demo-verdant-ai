// Rebuilds the dashboard collections from persisted data. Called from the form
// method (form context) so Form is the dashboard window's form.
#DECLARE()

var $forecast : cs.VerdantForecast:=cs.VerdantForecast.new()
var $rows : Collection:=$forecast.harvestRows()
var $grams : Real:=0
var $row : Object

For each ($row; $rows)
	$grams:=$grams+$row.expectedGrams
End for each

Form.batchRows:=$rows
Form.statusText:=String($rows.length)+" open batches  ·  "+String($grams; "###,##0")+" g expected  ·  "+String(ds.Harvests.all().length)+" lots recorded"
