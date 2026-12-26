// Current local timestamp as "YYYY-MM-DD HH:MM:SS" for audit and provenance fields.
#DECLARE() -> $stamp : Text

var $d : Date:=Current date
var $t : Time:=Current time
$stamp:=String(Year of($d); "0000")+"-"+String(Month of($d); "00")+"-"+String(Day of($d); "00")+" "+String($t; HH MM SS)
