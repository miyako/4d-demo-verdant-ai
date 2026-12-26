// Saved searches for the batch list. A saved search stores the state and text
// filters under a unique name, so a reviewer can recall the same view.

Function save($name : Text; $stateFilter : Text; $textFilter : Text) : Object
	var $result : Object:={success: False; message: ""}
	var $search : cs.SavedSearchesEntity
	If (Length($name)=0)
		$result.message:="A name is required for the saved search."
		return $result
	End if
	If (ds.SavedSearches.query("searchName = :1"; $name).length>0)
		$result.message:="A saved search named "+$name+" already exists."
		return $result
	End if
	Try
		START TRANSACTION
		$search:=ds.SavedSearches.new()
		$search.searchName:=$name
		$search.scope:="batches"
		$search.stateFilter:=$stateFilter
		$search.textFilter:=$textFilter
		$search.createdAt:=VD_Timestamp()
		$search.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.searchID:=$search.ID
		$result.message:="Saved search "+$name+" stored."
	Catch
		CANCEL TRANSACTION
		$result.message:="Saved search not stored: "+VD_LastError()
	End try
	return $result

// All saved searches as plain objects, ordered by name.
Function list() : Collection
	var $out : Collection:=New collection
	var $s : cs.SavedSearchesEntity
	For each ($s; ds.SavedSearches.all().orderBy("searchName asc"))
		$out.push({searchID: $s.ID; name: $s.searchName; stateFilter: $s.stateFilter; textFilter: $s.textFilter})
	End for each
	return $out
