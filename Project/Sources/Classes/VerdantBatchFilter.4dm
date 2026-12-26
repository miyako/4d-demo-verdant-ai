// Filtering for the batch list. Works on the collection of batch rows and does
// not change any record.
// stateFilter: "" or "all", or one lifecycle state.
// textFilter: case-insensitive substring of batch code, crop or room.

Function apply($rows : Collection; $stateFilter : Text; $textFilter : Text) : Collection
	var $out : Collection:=New collection
	var $row : Object
	var $needle : Text:=Lowercase($textFilter)
	var $wantState : Text:=Lowercase($stateFilter)
	var $haystack : Text
	For each ($row; $rows)
		If (($wantState="") | ($wantState="all") | (Lowercase($row.state)=$wantState))
			$haystack:=Lowercase($row.batchCode+" "+$row.variety+" "+$row.room)
			If (($needle="") | (Position($needle; $haystack)>0))
				$out.push($row)
			End if
		End if
	End for each
	return $out
