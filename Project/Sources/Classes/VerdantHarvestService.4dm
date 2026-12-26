// Harvest recording and customer allocation. Both operations validate every
// precondition before writing and run inside one transaction, so a rejected
// allocation leaves no partial record behind.

Function recordHarvest($batchID : Integer; $gradeA : Real; $gradeB : Real; $reject : Real; $harvestedOn : Date) : Object
	var $result : Object:={success: False; message: ""}
	var $batch : cs.PlantingBatchesEntity
	var $harvest : cs.HarvestsEntity

	$batch:=ds.PlantingBatches.get($batchID)
	If ($batch=Null)
		$result.message:="Batch does not exist."
		return $result
	End if
	If ($batch.state#"harvesting")
		$result.message:="Harvests can only be recorded while the batch is harvesting (currently "+$batch.state+")."
		return $result
	End if
	If (($gradeA<0) | ($gradeB<0) | ($reject<0))
		$result.message:="Harvest weights cannot be negative."
		return $result
	End if
	If (($gradeA+$gradeB+$reject)<=0)
		$result.message:="Harvest weight must be greater than zero."
		return $result
	End if

	Try
		START TRANSACTION
		$harvest:=ds.Harvests.new()
		$harvest.batchID:=$batchID
		$harvest.harvestedOn:=$harvestedOn
		$harvest.gradeAG:=$gradeA
		$harvest.gradeBG:=$gradeB
		$harvest.rejectG:=$reject
		$harvest.save()
		// The lot code embeds the harvest ID, so it is assigned after the first save.
		$harvest.lotCode:="VH-"+String(Year of($harvestedOn))+"-"+String($harvest.ID; "0000")
		$harvest.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.harvestID:=$harvest.ID
		$result.lotCode:=$harvest.lotCode
		$result.message:="Recorded lot "+$harvest.lotCode+"."
	Catch
		CANCEL TRANSACTION
		$result.message:="Harvest not recorded: "+VD_LastError()
	End try
	return $result

// Grams of saleable product (grade A + grade B) not yet allocated to a customer.
Function availableGrams($harvestID : Integer) : Real
	var $harvest : cs.HarvestsEntity:=ds.Harvests.get($harvestID)
	If ($harvest=Null)
		return 0
	End if
	var $allocated : Real:=ds.Allocations.query("harvestID = :1"; $harvestID).sum("grams")
	return ($harvest.gradeAG+$harvest.gradeBG)-$allocated

// Allocates $grams of a harvest to a customer. Over-allocation is rejected.
Function allocate($harvestID : Integer; $customer : Text; $grams : Real) : Object
	return This.allocateForSubscription($harvestID; $customer; $grams; 0)

// Same as allocate(), with the subscription that created the booking (0 for none).
Function allocateForSubscription($harvestID : Integer; $customer : Text; $grams : Real; $subscriptionID : Integer) : Object
	var $result : Object:={success: False; message: ""}
	var $allocation : cs.AllocationsEntity
	var $remaining : Real

	If (Length($customer)=0)
		$result.message:="A customer is required."
		return $result
	End if
	If ($grams<=0)
		$result.message:="Allocation must be greater than zero grams."
		return $result
	End if
	If (ds.Harvests.get($harvestID)=Null)
		$result.message:="Harvest does not exist."
		return $result
	End if

	Try
		START TRANSACTION
		// Re-check the balance inside the transaction so concurrent writers cannot over-allocate.
		$remaining:=This.availableGrams($harvestID)
		If ($grams>$remaining)
			CANCEL TRANSACTION
			$result.message:="Only "+String($remaining; "###,##0")+" g remain on this lot; "+String($grams; "###,##0")+" g requested."
			return $result
		End if
		$allocation:=ds.Allocations.new()
		$allocation.harvestID:=$harvestID
		$allocation.customer:=$customer
		$allocation.grams:=$grams
		$allocation.allocatedOn:=Current date
		$allocation.subscriptionID:=$subscriptionID
		$allocation.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.allocationID:=$allocation.ID
		$result.message:=String($grams; "###,##0")+" g allocated to "+$customer+"."
	Catch
		CANCEL TRANSACTION
		$result.message:="Allocation rolled back: "+VD_LastError()
	End try
	return $result
