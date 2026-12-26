// Steps of the guided tutorial. Each step names one part of the dashboard and
// the business action it supports. Text only; the dialog controls navigation.

Function steps() : Collection
	var $steps : Collection:=New collection
	$steps.push({title: "1 · Open batches"; body: "The list shows every batch that is not closed, with its variety, room, state, trays and the harvest expected from its sowing date and variety cycle. Use the state and text fields with Apply filter to narrow the list, and Save search to keep a view."})
	$steps.push({title: "2 · Lifecycle with audit"; body: "Select a batch and choose Advance lifecycle state. Batches move one step at a time from sown to closed. Skipping a step is refused, repeating the current state changes nothing, and every accepted change is recorded in the audit trail."})
	$steps.push({title: "3 · Harvests and allocation"; body: "Record a harvest on a batch that is harvesting. The lot gets a code such as VH-2026-0001. Customer allocations and subscription bookings are checked against the lot balance inside a transaction, so over-allocation is refused and nothing is partly saved."})
	$steps.push({title: "4 · Quality, inputs and subscriptions"; body: "Quality checks pass or fail against a range and feed the batch status shown on the certificate. Nutrient use decrements stock in the same transaction that records the use. Subscriptions book their weekly grams against a harvest of the same variety, once."})
	$steps.push({title: "5 · Certificates and reports"; body: "Certificate PDF writes the traceability certificate of the selected batch's latest lot. Production PDF writes the report across batches, lots, forecast, quality, stock and subscriptions. Both are generated from saved records."})
	$steps.push({title: "6 · Appearance and preferences"; body: "Theme cycles through the named themes in light and dark. The choice is saved in the data file and used next time. External weather is advisory only; core operations never depend on it."})
	return $steps

// Moves the tutorial position by $delta, stopping at the first and last step.
// Returns the new index.
Function move($index : Integer; $delta : Integer; $count : Integer) : Integer
	var $next : Integer:=$index+$delta
	If ($next<0)
		$next:=0
	End if
	If ($next>($count-1))
		$next:=$count-1
	End if
	return $next

