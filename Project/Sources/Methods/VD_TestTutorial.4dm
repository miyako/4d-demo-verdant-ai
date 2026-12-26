// Tutorial acceptance: skip, resume and replay, against the persisted preferences.
//   tool4d --project Verdant.4DProject --data test-data/acceptance.4DD --skip-onstartup --startup-method=VD_TestTutorial
#DECLARE()

var $checks : Collection:=New collection
var $prefs : cs.VerdantPreferences:=cs.VerdantPreferences.new()
var $passed : Integer:=0
var $row : Object
var $folder : 4D.Folder

// Start unfinished at step 1.
VD_ResetTutorialFlag(False)
$prefs.setTutorialStep(0)
VD_Check($checks; "tutorial starts unfinished at step 1"; (ds.AppPreferences.all().first().tutorialDone=0) & ($prefs.startIndex(False)=0); "done="+String(ds.AppPreferences.all().first().tutorialDone))

// Leave mid-tutorial (window closed at step 4), then reopen: resume at step 4.
$prefs.setTutorialStep(3)
VD_Check($checks; "leaving mid-tutorial keeps the position"; $prefs.tutorialStep()=3; "step="+String($prefs.tutorialStep()))
VD_Check($checks; "resume continues from the same step after reopening"; $prefs.startIndex(False)=3; "start="+String($prefs.startIndex(False)))
VD_Check($checks; "unfinished tutorial is still shown at startup"; ds.AppPreferences.all().first().tutorialDone=0; "done=0")

// Replay starts at step 1 even when a position is saved.
VD_Check($checks; "replay starts at step 1 regardless of the saved position"; $prefs.startIndex(True)=0; "start="+String($prefs.startIndex(True)))

// Skip (Done at step 2) marks the tutorial complete; startup no longer shows it.
$prefs.setTutorialStep(1)
$prefs.markTutorialDone()
VD_Check($checks; "skip marks the tutorial complete"; ds.AppPreferences.all().first().tutorialDone=1; "done="+String(ds.AppPreferences.all().first().tutorialDone))
VD_Check($checks; "a completed tutorial starts at step 1 on resume"; $prefs.startIndex(False)=0; "start="+String($prefs.startIndex(False)))
VD_Check($checks; "replay still works after skip"; $prefs.startIndex(True)=0; "start="+String($prefs.startIndex(True)))
VD_Check($checks; "replay does not reset completion"; ds.AppPreferences.all().first().tutorialDone=1; "done="+String(ds.AppPreferences.all().first().tutorialDone))

// Positions are bounded by the steps: move() clamps at both ends.
VD_Check($checks; "tutorial navigation stops at the first step"; cs.VerdantTutorial.new().move(0; -1; 6)=0; "index=0")
VD_Check($checks; "tutorial navigation stops at the last step"; cs.VerdantTutorial.new().move(5; 1; 6)=5; "index=5")

// Restore the defaults for later runs.
VD_ResetTutorialFlag(False)
$prefs.setTutorialStep(0)

For each ($row; $checks)
	If ($row.passed)
		$passed:=$passed+1
	End if
End for each
$folder:=Folder("/PACKAGE/test-results/")
$folder.create()
File("/PACKAGE/test-results/verdant-tutorial.json").setText(JSON Stringify({passed: $passed; total: $checks.length; checks: $checks}; *))
QUIT 4D
