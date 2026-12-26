// Verification-only switch. Enabled only when the flag file exists at the
// package root (written by scripts/gui-verify.sh and removed when it finishes).
// Without the file the application runs exactly as a normal user session.
#DECLARE() -> $cfg : Object

var $file : 4D.File:=File("/PACKAGE/gui-verify.json")
$cfg:={enabled: $file.exists}
If ($cfg.enabled)
	var $parsed : Object:=JSON Parse($file.getText())
	$cfg.out:=$parsed.out
	$cfg.script:=$parsed.script
	$cfg.python:=$parsed.python
End if
