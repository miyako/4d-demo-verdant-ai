// Application preferences, persisted in the AppPreferences table of the data file.
// One record holds the user's choices. It is created with defaults on first use.
// Preferences never touch business tables or printed document styling.

Function current() : cs.AppPreferencesEntity
	var $prefs : cs.AppPreferencesEntity:=ds.AppPreferences.all().first()
	If ($prefs=Null)
		Try
			START TRANSACTION
			$prefs:=ds.AppPreferences.new()
			$prefs.theme:=cs.VerdantTheme.new().defaultName()
			$prefs.appearance:="light"
			$prefs.defaultRegion:="Hackney Wick"
			$prefs.tutorialDone:=0
			$prefs.tutorialStep:=0
			$prefs.accentHex:="#7FB069"
			$prefs.save()
			VALIDATE TRANSACTION
		Catch
			CANCEL TRANSACTION
			$prefs:=ds.AppPreferences.all().first()
		End try
	End if
	return $prefs

// Saves the choices. Theme and appearance are checked against the theme catalogue.
Function update($theme : Text; $appearance : Text; $region : Text) : Object
	var $result : Object:={success: False; message: ""}
	var $prefs : cs.AppPreferencesEntity
	var $themes : cs.VerdantTheme:=cs.VerdantTheme.new()
	If ($themes.names().indexOf($theme)<0)
		$result.message:="Unknown theme "+$theme+"."
		return $result
	End if
	If ((($appearance="light") | ($appearance="dark")) = False)
		$result.message:="Appearance must be light or dark."
		return $result
	End if
	$prefs:=This.current()
	Try
		START TRANSACTION
		$prefs.theme:=$theme
		$prefs.appearance:=$appearance
		$prefs.defaultRegion:=$region
		$prefs.save()
		VALIDATE TRANSACTION
		$result.success:=True
		$result.message:="Preferences saved: "+$theme+", "+$appearance+", "+$region+"."
	Catch
		CANCEL TRANSACTION
		$result.message:="Preferences not saved: "+VD_LastError()
	End try
	return $result

Function markTutorialDone() : Object
	var $prefs : cs.AppPreferencesEntity:=This.current()
	START TRANSACTION
	$prefs.tutorialDone:=1
	$prefs.save()
	VALIDATE TRANSACTION
	return {success: True}

// Tutorial position, kept while the tutorial is open or closed mid-way.
Function setTutorialStep($index : Integer) : Object
	var $prefs : cs.AppPreferencesEntity:=This.current()
	START TRANSACTION
	$prefs.tutorialStep:=$index
	$prefs.save()
	VALIDATE TRANSACTION
	return {success: True; step: $index}

Function tutorialStep() : Integer
	return Num(This.current().tutorialStep)

// Replay always starts at the first step. Resume continues from the saved step
// while the tutorial is unfinished; a finished tutorial starts at the first step.
Function startIndex($replay : Boolean) : Integer
	var $prefs : cs.AppPreferencesEntity:=This.current()
	If ($replay)
		return 0
	End if
	If ($prefs.tutorialDone=1)
		return 0
	End if
	return Num($prefs.tutorialStep)

