// Outdoor reference weather for the Hackney Wick site via Open-Meteo.
// This is advisory information only; room sensor readings are stored separately.
#DECLARE()

var $result : Object:=cs.VerdantExternalAPI.new().weather(51.5418; -0.0296)
var $lines : Collection:=New collection

If ($result.success)
	$lines.push("Open-Meteo  ·  Hackney Wick (outdoor reference)")
	$lines.push("Observed  "+$result.observedAt+" UTC")
	$lines.push("Temperature  "+String($result.temperatureC)+" °C")
	$lines.push("Humidity  "+String($result.humidityPct)+" %")
	$lines.push("Retrieved  "+$result.retrievedAt)
	Form.detailText:=$lines.join(Char(Line feed))
Else
	Form.detailText:="Weather unavailable: "+$result.message
End if
