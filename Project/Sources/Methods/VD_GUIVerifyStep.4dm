// Verification-only dashboard sequence. Runs on the dashboard's On Timer event,
// one step per tick. Each state is changed in code (not by a click) and captured
// on the following tick, after the window has redrawn. Only runs when the flag
// file exists (see VD_GUIConfig). Form is the dashboard window's form.
#DECLARE()

var $cfg : Object:=VD_GUIConfig()
var $step : Integer:=Num(Form.guiStep)
var $dash : cs.VerdantDashboard:=cs.VerdantDashboard.new()
var $row : Object
var $found : Object

If (Length(String(Form.pending))>0)
	VD_GUICapture($cfg; "runtime-"+String(Form.pending); "Growing operations")
	Form.pending:=""
End if

$step:=$step+1
Form.guiStep:=$step

Case of
	: ($step=1)
		Form.pending:="dashboard-01-default"

	: ($step=2)
		Form.currentBatch:=Form.batchRows[0]
		Form.detailText:="Batch "+Form.currentBatch.batchCode+"  ·  "+Form.currentBatch.variety+"  ·  "+Form.currentBatch.room+"  ·  "+Form.currentBatch.state
		Form.pending:="dashboard-02-batch-selected"

	: ($step=3)
		Form.stateFilter:="harvesting"
		Form.textFilter:=""
		$dash.applyFilter(Form)
		Form.pending:="dashboard-03-filter-harvesting"

	: ($step=4)
		cs.VerdantPreferences.new().update("Verdant Classic"; "light"; "Hackney Wick")
		VD_DashboardApplyTheme()
		Form.pending:="dashboard-04-theme-light"

	: ($step=5)
		cs.VerdantPreferences.new().update("Verdant Classic"; "dark"; "Hackney Wick")
		VD_DashboardApplyTheme()
		Form.pending:="dashboard-05-theme-dark"

	: ($step=6)
		// The batch is picked from the rows already shown. Re-filtering replaces the
		// collection, which clears the list's current item, so it is not done here.
		$found:=Null
		For each ($row; Form.batchRows)
			If ($row.batchCode="VB-2610-02")
				$found:=$row
			End if
		End for each
		Form.currentBatch:=$found
		Form.detailText:="Batch VB-2610-02 selected in code for the PDF actions."
		Form.pending:="dashboard-06-batch-for-pdf"

	: ($step=7)
		$dash.pdf(Form; "certificate")
		Form.pending:="dashboard-07-certificate-pdf-result"

	: ($step=8)
		$dash.pdf(Form; "report")
		Form.pending:="dashboard-08-report-pdf-result"

	: ($step=9)
		SET TIMER(0)
		VD_DashboardTutorial(0; ""; "")
		SET TIMER(120)
		Form.pending:="dashboard-09-after-tutorial"

	: ($step=10)
		SET TIMER(0)
		VD_DashboardViews()
		SET TIMER(120)
		Form.pending:="dashboard-10-after-views"

	: ($step=11)
		// Resume: an unfinished tutorial left at step 4 reopens at step 4.
		SET TIMER(0)
		cs.VerdantPreferences.new().update("Verdant Classic"; "light"; "Hackney Wick")
		cs.VerdantPreferences.new().markTutorialDone()
		cs.VerdantPreferences.new().setTutorialStep(3)
		VD_ResetTutorialFlag(False)
		VD_DashboardTutorial(cs.VerdantPreferences.new().startIndex(False); "once"; "")
		SET TIMER(120)
		Form.pending:="dashboard-11-after-resume"

	: ($step=12)
		// Replay: a finished tutorial reopens from step 1 by the Replay button.
		SET TIMER(0)
		VD_DashboardTutorial(cs.VerdantPreferences.new().startIndex(True); "once"; "")
		SET TIMER(120)
		Form.pending:="dashboard-12-after-replay"

	: ($step=13)
		// Skip: Done at step 2 marks the tutorial complete.
		SET TIMER(0)
		VD_ResetTutorialFlag(False)
		VD_DashboardTutorial(1; "once"; "skip")
		SET TIMER(120)
		Form.pending:="dashboard-13-after-skip"

	Else
		SET TIMER(0)
		CANCEL
End case
