// Behaviour behind every dashboard control. Each function takes the dashboard's
// state object (the form's Form object in the window, or a plain object in
// tests) and updates it. No function depends on a window, so each can be run
// headlessly under tool4d. The form methods are thin wrappers around these.

// Rebuilds the batch rows and status line from persisted data and the filter.
Function refresh($state : Object)
	var $all : Collection:=cs.VerdantForecast.new().harvestRows()
	var $grams : Real:=0
	var $row : Object
	For each ($row; $all)
		$grams:=$grams+$row.expectedGrams
	End for each
	$state.allRows:=$all
	$state.batchRows:=cs.VerdantBatchFilter.new().apply($all; String($state.stateFilter); String($state.textFilter))
	$state.statusText:=String($all.length)+" open  ·  "+String($state.batchRows.length)+" shown  ·  "+String($grams; "###,##0")+" g expected  ·  "+String(ds.Harvests.all().length)+" lots"

// Sets the window colours from the saved theme and appearance.
Function applyTheme($state : Object) : Object
	var $prefs : cs.AppPreferencesEntity:=cs.VerdantPreferences.new().current()
	var $themes : cs.VerdantTheme:=cs.VerdantTheme.new()
	var $t : Object:=$themes.tokens($prefs.theme; $prefs.appearance)
	// Colour values are returned so tests can check them; the form applies them with OBJECT SET RGB COLORS.
	return {paper: $themes.rgb($t.paper); header: $themes.rgb($t.header); accent: $themes.rgb($t.accent); title: $themes.rgb($t.title); sub: $themes.rgb($t.sub); muted: $themes.rgb($t.muted); card: $themes.rgb($t.card); ink: $themes.rgb($t.ink); theme: $prefs.theme; appearance: $prefs.appearance}

// Moves to the next theme and appearance combination and saves it.
Function cycleTheme($state : Object) : Object
	var $combos : Collection:=New collection
	var $prefs : cs.AppPreferencesEntity:=cs.VerdantPreferences.new().current()
	var $index : Integer:=0
	var $i : Integer
	var $result : Object
	$combos.push({theme: "Verdant Classic"; appearance: "light"})
	$combos.push({theme: "Verdant Classic"; appearance: "dark"})
	$combos.push({theme: "Orchard"; appearance: "light"})
	$combos.push({theme: "Orchard"; appearance: "dark"})
	$combos.push({theme: "Night Greenhouse"; appearance: "dark"})
	For ($i; 0; $combos.length-1)
		If (($combos[$i].theme=$prefs.theme) & ($combos[$i].appearance=$prefs.appearance))
			$index:=$i
		End if
	End for
	$index:=($index+1)%$combos.length
	$result:=cs.VerdantPreferences.new().update($combos[$index].theme; $combos[$index].appearance; $prefs.defaultRegion)
	$state.detailText:=$result.message
	return $result

// Applies the typed state and text filter.
Function applyFilter($state : Object)
	If (Length(String($state.stateFilter))=0)
		$state.stateFilter:="all"
	End if
	This.refresh($state)
	$state.detailText:="Filter: state "+String($state.stateFilter)+", text '"+String($state.textFilter)+"'  ·  "+String($state.batchRows.length)+" batch(es) shown."

// Stores the current filter under the next free name.
Function saveSearch($state : Object) : Object
	var $name : Text:="Search "+String(ds.SavedSearches.all().length+1)
	var $result : Object:=cs.VerdantSavedSearch.new().save($name; String($state.stateFilter); String($state.textFilter))
	$state.detailText:=$result.message
	return $result

// Applies the next saved search in turn.
Function nextSearch($state : Object) : Object
	var $searches : Collection:=cs.VerdantSavedSearch.new().list()
	var $picked : Object
	var $result : Object:={success: False}
	If ($searches.length=0)
		$state.detailText:="No saved searches yet. Set a filter and choose Save search."
		return $result
	End if
	$state.searchIndex:=(Num($state.searchIndex)+1)%$searches.length
	$picked:=$searches[$state.searchIndex]
	$state.stateFilter:=$picked.stateFilter
	$state.textFilter:=$picked.textFilter
	This.refresh($state)
	$state.detailText:="Saved search "+$picked.name+" applied  ·  "+String($state.batchRows.length)+" batch(es) shown."
	$result.success:=True
	$result.name:=$picked.name
	return $result

// Moves the selected batch one lifecycle step.
Function advance($state : Object) : Object
	var $batch : Object:=$state.currentBatch
	var $service : cs.VerdantBatchService:=cs.VerdantBatchService.new()
	var $result : Object:={success: False; message: "Select a batch first."}
	If ($batch#Null)
		$result:=$service.advance($batch.batchID; $service.nextState($batch.state))
		$state.detailText:=$result.message
		This.refresh($state)
	Else
		$state.detailText:=$result.message
	End if
	return $result

// Records the demonstration harvest for the selected batch.
Function harvest($state : Object) : Object
	var $batch : Object:=$state.currentBatch
	var $result : Object:={success: False; message: "Select a batch first."}
	If ($batch#Null)
		$result:=cs.VerdantHarvestService.new().recordHarvest($batch.batchID; 900; 300; 40; Current date)
		$state.detailText:=$result.message
		This.refresh($state)
	Else
		$state.detailText:=$result.message
	End if
	return $result

// Shows the certificate text of the selected batch's latest harvest.
Function certificate($state : Object) : Object
	var $batch : Object:=$state.currentBatch
	var $harvest : cs.HarvestsEntity
	var $result : Object:={success: False; message: "Select a batch first."}
	If ($batch#Null)
		$harvest:=ds.Harvests.query("batchID = :1"; $batch.batchID).orderBy("ID desc").first()
		If ($harvest=Null)
			$result.message:="No harvest has been recorded for "+$batch.batchCode+" yet."
		Else
			$result:=cs.VerdantCertificate.new().build($harvest.ID)
		End if
	End if
	If ($result.success)
		$state.detailText:=$result.text
	Else
		$state.detailText:=$result.message
	End if
	return $result

// Writes the certificate PDF of the selected batch's latest lot, or the production report.
Function pdf($state : Object; $kind : Text) : Object
	var $batch : Object:=$state.currentBatch
	var $harvest : cs.HarvestsEntity
	var $result : Object:={success: False; message: "Select a batch first."}
	var $folder : 4D.Folder:=Folder("/PACKAGE/output/")
	$folder.create()
	If ($kind="report")
		$result:=cs.VerdantReports.new().productionPDF("/PACKAGE/output/production-report.pdf")
	Else
		If ($batch#Null)
			$harvest:=ds.Harvests.query("batchID = :1"; $batch.batchID).orderBy("ID desc").first()
			If ($harvest=Null)
				$result.message:="No harvest has been recorded for "+$batch.batchCode+" yet."
			Else
				$result:=cs.VerdantReports.new().certificatePDF($harvest.ID; "/PACKAGE/output/certificate-"+$harvest.lotCode+".pdf")
			End if
		End if
	End if
	If ($result.success)
		$state.detailText:="PDF written: "+$result.path+"  ("+String($result.pages)+" page(s), "+String($result.bytes)+" bytes)"
	Else
		$state.detailText:="PDF not written: "+$result.message
	End if
	return $result

// Fetches outdoor reference weather through the HTTP client.
Function weather($state : Object) : Object
	var $result : Object:=cs.VerdantExternalAPI.new().weather(51.5418; -0.0296)
	var $lines : Collection:=New collection
	If ($result.success)
		$lines.push("Open-Meteo  ·  Hackney Wick (outdoor reference)")
		$lines.push("Observed  "+$result.observedAt+" UTC")
		$lines.push("Temperature  "+String($result.temperatureC)+" °C")
		$lines.push("Humidity  "+String($result.humidityPct)+" %")
		$lines.push("Retrieved  "+$result.retrievedAt)
		$state.detailText:=$lines.join(Char(Line feed))
	Else
		$state.detailText:="Weather unavailable: "+$result.message
	End if
	return $result
