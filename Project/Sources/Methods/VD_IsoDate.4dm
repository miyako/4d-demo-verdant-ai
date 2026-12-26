// Formats a date as YYYY-MM-DD (4D's ISO date format adds a time part).
#DECLARE($date : Date) -> $text : Text

If (Undefined($date) | ($date=!00-00-00!))
	$text:=""
Else
	$text:=String(Year of($date); "0000")+"-"+String(Month of($date); "00")+"-"+String(Day of($date); "00")
End if
