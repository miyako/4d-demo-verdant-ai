// Opens the guided tutorial as a modal dialog.
// $start: first step shown (0 = first). $mode: "" for a normal session, or "once" to
// capture the first screen and close (verification only). $onClose: "skip" marks the
// tutorial complete when it closes (verification of Done).
#DECLARE($start : Integer; $mode : Text; $onClose : Text)

var $win : Integer:=Open form window("Tutorial"; Plain form window)
DIALOG("Tutorial"; {start: $start; mode: $mode; onClose: $onClose})
CLOSE WINDOW($win)
