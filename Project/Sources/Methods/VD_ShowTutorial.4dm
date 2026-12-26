// Shows the tutorial once for a new data file, then records that it was seen.
#DECLARE()

var $prefs : cs.AppPreferencesEntity:=cs.VerdantPreferences.new().current()
If ($prefs.tutorialDone=0)
	VD_DashboardTutorial()
	cs.VerdantPreferences.new().markTutorialDone()
End if
