// Percent-encodes a query-string value for the HTTP client (RFC 3986 unreserved set kept).
#DECLARE($value : Text) -> $encoded : Text

var $i : Integer
var $code : Integer
var $char : Text
var $bytes : Blob
var $b : Integer
var $v : Integer
var $hex : Text:="0123456789ABCDEF"

$encoded:=""
For ($i; 1; Length($value))
	$char:=Substring($value; $i; 1)
	$code:=Character code($char)
	Case of
		: ((($code>=48) & ($code<=57)) | (($code>=65) & ($code<=90)) | (($code>=97) & ($code<=122)) | ($char="-") | ($char=".") | ($char="_") | ($char="~"))
			$encoded:=$encoded+$char
		Else
			CONVERT FROM TEXT($char; "UTF-8"; $bytes)
			For ($b; 0; BLOB size($bytes)-1)
				$v:=$bytes{$b}
				$encoded:=$encoded+"%"+Substring($hex; ($v\16)+1; 1)+Substring($hex; ($v%16)+1; 1)
			End for
	End case
End for
