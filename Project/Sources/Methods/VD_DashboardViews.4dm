// Opens the operations views window (modal).
#DECLARE()

var $win : Integer:=Open form window("Views"; Plain form window)
DIALOG("Views"; New object)
CLOSE WINDOW($win)
