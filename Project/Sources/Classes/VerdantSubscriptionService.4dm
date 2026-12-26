// Subscriptions: a customer receives a fixed number of grams of one variety each
// week. allocateDue() books the weekly grams against a harvest of that variety,
// once per subscription and harvest, and only while the lot has enough balance.
// Each booking runs in its own transaction, so one short lot does not block others.

Function create($subCode : Text; $customer : Text; $varietyID : Integer; $weeklyGrams : Real; $startOn : Date) : Object
	var $result : Object:={success: False; message: ""}
	var $sub : cs.SubscriptionsEntity
	If ((Length($subCode)=0) | (Length($customer)=0))
		$result.message:="A subscription code and customer are required."
		return $result
	End if
	If ($weeklyGrams<=0)
		$result.message:="Weekly grams must be greater than zero."
		return $result
	End if
	If (ds.CropVarieties.get($varietyID)=Null)
		$result.message:="Unknown crop variety."
		return $result
	End if
	If (ds.Subscriptions.query("subCode = :1"; $subCode).length>0)
		$result.message:="Subscription code "+$subCode+" already exists."
		return $result
	End if
	Try
		START TRANSACTION
		$sub:=ds.Subscriptions.new()
		$sub.subCode:=$subCode
		$sub.customer:=$customer
		$sub.varietyID:=$varietyID
		$sub.weeklyGrams:=$weeklyGrams
		$sub.startOn:=$startOn
		$sub.status:="active"
		$sub.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.subscriptionID:=$sub.ID
		$result.message:="Subscription "+$subCode+" created."
	Catch
		CANCEL TRANSACTION
		$result.message:="Subscription not created: "+VD_LastError()
	End try
	return $result

// Books the weekly grams of every active subscription for this harvest's variety.
// Returns counts and one message per line that was not booked.
Function allocateDue($harvestID : Integer) : Object
	var $result : Object:={booked: 0; skipped: 0; messages: []}
	var $harvest : cs.HarvestsEntity:=ds.Harvests.get($harvestID)
	var $subs : cs.SubscriptionsSelection
	var $sub : cs.SubscriptionsEntity
	var $outcome : Object
	If ($harvest=Null)
		$result.messages.push("Harvest does not exist.")
		return $result
	End if
	$subs:=ds.Subscriptions.query("status = :1 and varietyID = :2"; "active"; $harvest.batch.varietyID)
	For each ($sub; $subs)
		If (ds.Allocations.query("harvestID = :1 and subscriptionID = :2"; $harvestID; $sub.ID).length>0)
			$result.skipped:=$result.skipped+1
		Else
			$outcome:=cs.VerdantHarvestService.new().allocateForSubscription($harvestID; $sub.customer; $sub.weeklyGrams; $sub.ID)
			If ($outcome.success)
				$result.booked:=$result.booked+1
			Else
				$result.skipped:=$result.skipped+1
				$result.messages.push($sub.subCode+": "+$outcome.message)
			End if
		End if
	End for each
	return $result
