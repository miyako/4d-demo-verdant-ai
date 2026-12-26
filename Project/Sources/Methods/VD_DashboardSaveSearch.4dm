// Stores the current filter as a named saved search.
#DECLARE()

var $name : Text:="Search "+String(ds.SavedSearches.all().length+1)
var $result : Object:=cs.VerdantSavedSearch.new().save($name; Form.stateFilter; Form.textFilter)
Form.detailText:=$result.message
