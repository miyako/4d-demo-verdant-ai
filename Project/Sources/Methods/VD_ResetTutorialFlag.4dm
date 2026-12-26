// Test helper: sets the tutorial's completion flag and position (not used by the product).
#DECLARE($done : Boolean)

var $prefs : cs.AppPreferencesEntity:=cs.VerdantPreferences.new().current()
START TRANSACTION
$prefs.tutorialDone:=$done ? 1 : 0
$prefs.save()
VALIDATE TRANSACTION
