// Nutrient inventory. Using nutrient on a batch decrements stock and writes the
// use record in one transaction. A use that would take stock below zero, or that
// targets a batch that is closed or unknown, is rejected and changes nothing.

Function receive($itemID : Integer; $qty : Real) : Object
	var $result : Object:={success: False; message: ""}
	var $item : cs.NutrientItemsEntity
	If ($qty<=0)
		$result.message:="Received quantity must be greater than zero."
		return $result
	End if
	Try
		START TRANSACTION
		$item:=ds.NutrientItems.get($itemID)
		If ($item=Null)
			CANCEL TRANSACTION
			$result.message:="Nutrient item does not exist."
			return $result
		End if
		$item.stockQty:=$item.stockQty+$qty
		$item.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.stockQty:=$item.stockQty
		$result.message:=$item.itemName+" stock is now "+String($item.stockQty)+" "+$item.unit+"."
	Catch
		CANCEL TRANSACTION
		$result.message:="Receipt rolled back: "+VD_LastError()
	End try
	return $result

Function consume($batchID : Integer; $itemID : Integer; $qty : Real; $note : Text) : Object
	var $result : Object:={success: False; message: ""}
	var $batch : cs.PlantingBatchesEntity
	var $item : cs.NutrientItemsEntity
	var $use : cs.NutrientUsesEntity

	If ($qty<=0)
		$result.message:="Quantity used must be greater than zero."
		return $result
	End if
	$batch:=ds.PlantingBatches.get($batchID)
	If ($batch=Null)
		$result.message:="Batch does not exist."
		return $result
	End if
	If ($batch.state="closed")
		$result.message:="Batch "+$batch.batchCode+" is closed; nutrients cannot be applied."
		return $result
	End if

	Try
		START TRANSACTION
		$item:=ds.NutrientItems.get($itemID)
		If ($item=Null)
			CANCEL TRANSACTION
			$result.message:="Nutrient item does not exist."
			return $result
		End if
		If ($item.stockQty<$qty)
			CANCEL TRANSACTION
			$result.message:="Only "+String($item.stockQty)+" "+$item.unit+" of "+$item.itemName+" in stock; "+String($qty)+" requested."
			return $result
		End if
		$item.stockQty:=$item.stockQty-$qty
		$item.save()
		$use:=ds.NutrientUses.new()
		$use.batchID:=$batchID
		$use.nutrientID:=$itemID
		$use.qty:=$qty
		$use.usedOn:=Current date
		$use.note:=$note
		$use.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.useID:=$use.ID
		$result.stockQty:=$item.stockQty
		$result.message:=String($qty)+" "+$item.unit+" of "+$item.itemName+" applied to "+$batch.batchCode+"; "+String($item.stockQty)+" "+$item.unit+" left."
	Catch
		CANCEL TRANSACTION
		$result.message:="Application rolled back: "+VD_LastError()
	End try
	return $result

Function stockRows() : Collection
	var $rows : Collection:=New collection
	var $item : cs.NutrientItemsEntity
	For each ($item; ds.NutrientItems.all().orderBy("itemCode asc"))
		$rows.push({itemID: $item.ID; itemCode: $item.itemCode; itemName: $item.itemName; unit: $item.unit; stockQty: $item.stockQty; reorderLevel: $item.reorderLevel; lowStock: ($item.stockQty<=$item.reorderLevel)})
	End for each
	return $rows
