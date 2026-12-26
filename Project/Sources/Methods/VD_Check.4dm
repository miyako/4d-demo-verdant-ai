// Records one acceptance check in $checks and returns whether it passed.
#DECLARE($checks : Collection; $label : Text; $ok : Boolean; $detail : Text) -> $result : Boolean

$result:=$ok
$checks.push({label: $label; passed: $ok; detail: $detail})
