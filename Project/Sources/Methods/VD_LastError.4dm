// Returns the message of the most recent error caught in a Try block.
#DECLARE() -> $message : Text

$message:=""
var $errors : Collection:=Last errors
If (($errors#Null) && ($errors.length>0))
	$message:=String($errors[$errors.length-1].message)
End if
