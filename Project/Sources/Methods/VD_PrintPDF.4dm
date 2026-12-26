// Native PDF through the 4D print engine: destination 3 (print to file) with the
// PDF written to $path, one page per chunk of text, each printed with the
// CertificatePrint printer form. Returns the page count and whether the file exists.
// The printer form declares markerHeader and markerBody; without them it prints blank pages.
#DECLARE($path : Text; $lines : Collection; $linesPerPage : Integer) -> $result : Object

var $file : 4D.File:=File($path)
var $page : Collection
var $start : Integer
var $height : Integer
var $pages : Integer:=0
var $text : Text

$result:={success: False; pages: 0; bytes: 0; path: $path; message: ""}
$file.parent.create()
If ($file.exists)
	$file.delete()
End if

SET PRINT OPTION(Destination option; 3; $file.platformPath)
OPEN PRINTING JOB
For ($start; 0; $lines.length-1; $linesPerPage)
	$page:=$lines.slice($start; $start+$linesPerPage)
	$text:=$page.join(Char(Line feed))
	$height:=Print form("CertificatePrint"; {body: $text}; Form detail)
	$pages:=$pages+1
End for
CLOSE PRINTING JOB

$result.pages:=$pages
If ($file.exists)
	$result.bytes:=$file.size
	$result.success:=($result.bytes>0)
Else
	$result.message:="Print job wrote no file."
End if
