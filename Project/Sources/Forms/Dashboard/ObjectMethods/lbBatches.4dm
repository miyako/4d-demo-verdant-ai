// Selection change in the batch list: the current batch drives the action buttons.
Case of
	: (Form event code=On Selection Change)
		If (Form.currentBatch#Null)
			Form.detailText:="Batch "+Form.currentBatch.batchCode+"  ·  "+Form.currentBatch.variety+"  ·  "+Form.currentBatch.room+"  ·  "+Form.currentBatch.state
		End if
End case
