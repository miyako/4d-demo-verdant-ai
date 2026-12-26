// Opens the guided tutorial as a modal dialog.
#DECLARE()

var $win : Integer:=Open form window("Tutorial"; Plain form window)
DIALOG("Tutorial"; New object)
CLOSE WINDOW($win)
