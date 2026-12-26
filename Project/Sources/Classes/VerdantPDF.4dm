// Minimal PDF 1.4 writer for A4 pages with Helvetica and Helvetica-Bold.
// Pure 4D: no plugin and no Write Pro. Text is ASCII-only, so byte offsets equal
// character offsets. Layout is top-down: line() advances the cursor and starts a
// new page when the bottom margin is reached.

property pages : Collection
property cursorY : Integer
property title : Text

Class constructor($title : Text)
	This.title:=$title
	This.pages:=New collection
	This.newPage()

Function newPage()
	This.pages.push(New collection)
	This.cursorY:=790

// Writes one line of text. $size is in points; $bold selects Helvetica-Bold.
Function line($text : Text; $size : Integer; $bold : Boolean)
	var $step : Integer:=Round($size*1.5; 0)
	This.cursorY:=This.cursorY-$step
	If (This.cursorY<60)
		This.newPage()
		This.cursorY:=790-$step
	End if
	This.pages[This.pages.length-1].push({text: This._clean($text); size: $size; bold: $bold; y: This.cursorY})

Function gap($points : Integer)
	This.cursorY:=This.cursorY-$points

// Replaces non-ASCII characters with ASCII equivalents and escapes PDF string delimiters.
Function _clean($source : Text) : Text
	var $out : Text:=""
	var $i : Integer
	var $c : Text
	var $code : Integer
	For ($i; 1; Length($source))
		$c:=Substring($source; $i; 1)
		$code:=Character code($c)
		Case of
			: (($code=40) | ($code=41) | ($code=92))
				$out:=$out+Char(92)+$c
			: (($code>=32) & ($code<127))
				$out:=$out+$c
			: ($code=8212) | ($code=8211)
				$out:=$out+"-"
			: ($code=183)
				$out:=$out+"|"
			: ($code=8594)
				$out:=$out+"->"
			: ($code=176)
				$out:=$out+" deg"
			: ($code=8322)
				$out:=$out+"2"
			: ($code=215)
				$out:=$out+"x"
			Else
				$out:=$out+"?"
		End case
	End for
	return $out

// Assembles the complete PDF document as ASCII text.
Function _document() : Text
	var $bodies : Collection:=New collection
	var $pageCount : Integer:=This.pages.length
	var $kids : Text:=""
	var $p : Integer
	var $i : Integer
	var $content : Text
	var $ops : Collection
	var $op : Object
	var $offsets : Collection:=New collection
	var $out : Text
	var $xref : Text
	var $size : Integer

	// Object 1: catalog. Object 2: page tree. Objects 3 and 4: fonts.
	var $pageRef : Integer
	var $contentRef : Integer
	For ($p; 0; $pageCount-1)
		$pageRef:=5+(2*$p)
		$kids:=$kids+String($pageRef)+" 0 R "
	End for
	$bodies.push("<< /Type /Catalog /Pages 2 0 R >>")
	$bodies.push("<< /Type /Pages /Kids ["+$kids+"] /Count "+String($pageCount)+" >>")
	$bodies.push("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>")
	$bodies.push("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>")

	For ($p; 0; $pageCount-1)
		$content:=""
		$ops:=This.pages[$p]
		For each ($op; $ops)
			var $font : Text:="F1"
			If ($op.bold)
				$font:="F2"
			End if
			$content:=$content+"BT /"+$font+" "+String($op.size)+" Tf 1 0 0 1 50 "+String($op.y)+" Tm ("+$op.text+") Tj ET"+Char(10)
		End for each
		$contentRef:=6+(2*$p)
		$bodies.push("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents "+String($contentRef)+" 0 R >>")
		$bodies.push("<< /Length "+String(Length($content))+" >>"+Char(10)+"stream"+Char(10)+$content+"endstream")
	End for

	$out:="%PDF-1.4"+Char(10)
	For ($i; 0; $bodies.length-1)
		$offsets.push(Length($out))
		$out:=$out+String($i+1)+" 0 obj"+Char(10)+$bodies[$i]+Char(10)+"endobj"+Char(10)
	End for

	$size:=$bodies.length+1
	$xref:="xref"+Char(10)+"0 "+String($size)+Char(10)+"0000000000 65535 f "+Char(10)
	For ($i; 0; $offsets.length-1)
		$xref:=$xref+String($offsets[$i]; "0000000000")+" 00000 n "+Char(10)
	End for
	var $xrefPosition : Integer:=Length($out)
	return $out+$xref+"trailer"+Char(10)+"<< /Size "+String($size)+" /Root 1 0 R /Info << /Title ("+This._clean(This.title)+") >> >>"+Char(10)+"startxref"+Char(10)+String($xrefPosition)+Char(10)+"%%EOF"+Char(10)

// Writes the PDF to $path (POSIX). Returns the file size in bytes.
Function save($path : Text) : Object
	var $result : Object:={success: False; path: $path; bytes: 0; pages: This.pages.length; message: ""}
	var $text : Text:=This._document()
	var $blob : Blob
	var $file : 4D.File
	Try
		CONVERT FROM TEXT($text; "us-ascii"; $blob)
		$file:=File($path)
		$file.setContent($blob)
		$result.bytes:=$file.size
		$result.success:=($result.bytes>0)
	Catch
		$result.message:="PDF write failed: "+VD_LastError()
	End try
	return $result
