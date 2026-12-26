// External public data via the built-in 4D HTTP client:
//   Open-Meteo (current room-climate reference weather) and
//   GBIF (taxonomy match for a crop variety).
// Failures are returned explicitly with a message. Nothing here is written to
// business tables, so core operations never depend on these services.

Function weather($latitude : Real; $longitude : Real) : Object
	var $url : Text:="https://api.open-meteo.com/v1/forecast?latitude="+String($latitude)+"&longitude="+String($longitude)+"&current=temperature_2m,relative_humidity_2m&timezone=UTC"
	var $result : Object:={success: False; source: "Open-Meteo"; url: $url; message: ""}
	var $body : Object:=This._getJSON($url; $result)
	If ($body=Null)
		return $result
	End if
	If (($body.current=Null) | ($body.current.temperature_2m=Null))
		$result.message:="Open-Meteo response did not contain current conditions."
		return $result
	End if
	$result.success:=True
	$result.temperatureC:=$body.current.temperature_2m
	$result.humidityPct:=$body.current.relative_humidity_2m
	$result.observedAt:=$body.current.time
	$result.retrievedAt:=VD_Timestamp()
	return $result

Function taxon($scientificName : Text) : Object
	var $url : Text:="https://api.gbif.org/v1/species/match?name="+VD_UrlEncode($scientificName)
	var $result : Object:={success: False; source: "GBIF"; url: $url; message: ""}
	var $body : Object:=This._getJSON($url; $result)
	If ($body=Null)
		return $result
	End if
	If ($body.usageKey=Null)
		$result.message:="GBIF has no match for "+$scientificName+"."
		return $result
	End if
	$result.success:=True
	$result.usageKey:=$body.usageKey
	$result.canonicalName:=$body.canonicalName
	$result.confidence:=$body.confidence
	$result.retrievedAt:=VD_Timestamp()
	return $result

// Performs a GET with the 4D HTTP client. Returns the parsed JSON object, or Null
// with $result.message describing the failure.
Function _getJSON($url : Text; $result : Object) : Object
	var $request : 4D.HTTPRequest
	var $body : Variant
	var $text : Text
	var $json : Object
	Try
		$request:=4D.HTTPRequest.new($url; {method: "GET"; timeout: 15})
		$request.wait()
		If ($request.response=Null)
			$result.message:="No response from "+$result.source+"."
			return Null
		End if
		If ($request.response.status#200)
			$result.message:=$result.source+" returned HTTP "+String($request.response.status)+"."
			return Null
		End if
		$body:=$request.response.body
		Case of
			: (OB Instance of($body; 4D.Blob))
				$text:=$body.toText("UTF-8")
				$json:=JSON Parse($text)
			: (Value type($body)=Is text)
				$json:=JSON Parse($body)
			: (Value type($body)=Is object)
				$json:=$body
			Else
				$result.message:=$result.source+" returned an unexpected body type."
				return Null
		End case
	Catch
		$result.message:=$result.source+" request failed: "+VD_LastError()
		return Null
	End try
	return $json
