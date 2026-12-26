// Quality-control checks tied to a planting batch. A check passes when the
// measured value lies within [minValue, maxValue] inclusive. A batch with no
// checks has status "NONE"; any failed check makes the batch "FAIL".

Function record($batchID : Integer; $checkType : Text; $measured : Real; $minValue : Real; $maxValue : Real; $inspector : Text) : Object
	var $result : Object:={success: False; message: ""}
	var $check : cs.QualityChecksEntity

	If (ds.PlantingBatches.get($batchID)=Null)
		$result.message:="Batch does not exist."
		return $result
	End if
	If (Length($checkType)=0)
		$result.message:="A check type is required."
		return $result
	End if
	If ($minValue>$maxValue)
		$result.message:="Minimum must not exceed maximum."
		return $result
	End if

	Try
		START TRANSACTION
		$check:=ds.QualityChecks.new()
		$check.batchID:=$batchID
		$check.checkedOn:=Current date
		$check.checkType:=$checkType
		$check.measured:=$measured
		$check.minValue:=$minValue
		$check.maxValue:=$maxValue
		$check.result:="fail"
		If (($measured>=$minValue) & ($measured<=$maxValue))
			$check.result:="pass"
		End if
		$check.inspector:=$inspector
		$check.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.checkID:=$check.ID
		$result.result:=$check.result
		$result.message:=$checkType+" "+String($measured)+" recorded as "+$check.result+"."
	Catch
		CANCEL TRANSACTION
		$result.message:="Quality check not recorded: "+VD_LastError()
	End try
	return $result

Function summary($batchID : Integer) : Object
	var $checks : cs.QualityChecksSelection:=ds.QualityChecks.query("batchID = :1"; $batchID)
	var $passed : Integer:=$checks.query("result = :1"; "pass").length
	var $failed : Integer:=$checks.query("result = :1"; "fail").length
	var $status : Text:="NONE"
	If ($checks.length>0)
		$status:="PASS"
		If ($failed>0)
			$status:="FAIL"
		End if
	End if
	return {batchID: $batchID; total: $checks.length; passed: $passed; failed: $failed; status: $status}
