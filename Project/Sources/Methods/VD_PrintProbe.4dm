// Verification probe: prints a short two-page test through the native path.
#DECLARE()
var $lines : Collection:=New collection
var $i : Integer
For ($i; 1; 120)
	$lines.push("Native print probe line "+String($i)+" - Verdant certificate test")
End for
var $r : Object:=VD_PrintPDF("/PACKAGE/test-results/native-probe.pdf"; $lines; 60)
File("/PACKAGE/test-results/native-probe.json").setText(JSON Stringify($r))
QUIT 4D
