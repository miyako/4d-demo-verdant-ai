// Verification-only: captures the 4D window whose title contains $title into the
// gui output folder by calling scripts/gui-capture.py (window-server lookup plus
// macOS screencapture). The capture's output is kept beside it as a .log file.
#DECLARE($cfg : Object; $name : Text; $title : Text)

var $in : Text
var $out : Text
var $err : Text
LAUNCH EXTERNAL PROCESS($cfg.python+" "+$cfg.script+" "+$cfg.out+" "+$name+" "+$title; $in; $out; $err)
File($cfg.out+"/"+$name+".log").setText("stdout: "+$out+Char(10)+"stderr: "+$err)
