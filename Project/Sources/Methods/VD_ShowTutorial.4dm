// Shows the tutorial at startup while it is unfinished, resuming at the saved step.
// Finishing or skipping (Done) marks it complete; after that only Replay shows it.
#DECLARE()

var $prefs : cs.AppPreferencesEntity:=cs.VerdantPreferences.new().current()
If ($prefs.tutorialDone=0)
	VD_DashboardTutorial(cs.VerdantPreferences.new().startIndex(False); ""; "")
End if
