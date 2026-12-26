// Planting-batch lifecycle. Every transition is validated against the state
// machine, written with its StateChanges audit record, and committed in one
// transaction. A repeated request for the current state is an idempotent no-op.

property stateOrder : Collection

Class constructor
	This.stateOrder:=New collection("sown"; "germinating"; "growing"; "harvesting"; "closed")

// Returns the state that may follow $state, or "" when none exists.
Function nextState($state : Text) : Text
	var $i : Integer:=This.stateOrder.indexOf($state)
	If (($i<0) | ($i>=(This.stateOrder.length-1)))
		return ""
	End if
	return This.stateOrder[$i+1]

// Moves a batch to $toState. Only the next state in the lifecycle is accepted.
Function advance($batchID : Integer; $toState : Text) : Object
	var $result : Object:={success: False; idempotent: False; message: ""; batchID: $batchID}
	var $batch : cs.PlantingBatchesEntity
	var $audit : cs.StateChangesEntity

	$batch:=ds.PlantingBatches.get($batchID)
	If ($batch=Null)
		$result.message:="Batch "+String($batchID)+" does not exist."
		return $result
	End if

	// A closed batch has no next state: nextState() returns "", so an empty target
	// must be refused here, before the equality check (which would otherwise pass).
	If (Length($toState)=0)
		$result.message:="Batch "+$batch.batchCode+" is "+$batch.state+"; there is no next state."
		return $result
	End if

	If ($batch.state=$toState)
		$result.success:=True
		$result.idempotent:=True
		$result.message:="Batch is already "+$toState+"."
		return $result
	End if

	If (This.nextState($batch.state)#$toState)
		$result.message:="Invalid transition "+$batch.state+" → "+$toState+"."
		return $result
	End if

	Try
		START TRANSACTION
		$audit:=ds.StateChanges.new()
		$audit.batchID:=$batchID
		$audit.fromState:=$batch.state
		$audit.toState:=$toState
		$audit.changedAt:=VD_Timestamp()
		$audit.save()

		$batch.state:=$toState
		$batch.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.message:="Batch "+$batch.batchCode+" is now "+$toState+"."
	Catch
		CANCEL TRANSACTION
		$result.message:="Transition failed and was rolled back: "+VD_LastError()
	End try
	return $result

// Creates a batch in the "sown" state. The batch code is unique and validated.
Function create($code : Text; $varietyID : Integer; $roomID : Integer; $trays : Integer; $sownOn : Date) : Object
	var $result : Object:={success: False; message: ""}
	var $batch : cs.PlantingBatchesEntity

	If (Length($code)=0)
		$result.message:="A batch code is required."
		return $result
	End if
	If ($trays<=0)
		$result.message:="A batch needs at least one tray."
		return $result
	End if
	If (ds.PlantingBatches.query("batchCode = :1"; $code).length>0)
		$result.message:="Batch code "+$code+" already exists."
		return $result
	End if
	If (ds.CropVarieties.get($varietyID)=Null)
		$result.message:="Unknown crop variety."
		return $result
	End if
	var $room : cs.GrowingRoomsEntity:=ds.GrowingRooms.get($roomID)
	If ($room=Null)
		$result.message:="Unknown growing room."
		return $result
	End if
	If ($trays>$room.trayCapacity)
		$result.message:="Room "+$room.roomCode+" holds "+String($room.trayCapacity)+" trays; "+String($trays)+" requested."
		return $result
	End if

	Try
		START TRANSACTION
		$batch:=ds.PlantingBatches.new()
		$batch.batchCode:=$code
		$batch.varietyID:=$varietyID
		$batch.roomID:=$roomID
		$batch.trays:=$trays
		$batch.sownOn:=$sownOn
		$batch.state:="sown"
		$batch.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.batchID:=$batch.ID
		$result.message:="Batch "+$code+" created."
	Catch
		CANCEL TRANSACTION
		$result.message:="Create failed and was rolled back: "+VD_LastError()
	End try
	return $result
