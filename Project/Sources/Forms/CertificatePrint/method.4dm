// Printer form method. The text to print arrives in formData (Form.body) and is
// drawn in the detail area, which spans the whole A4 page (markerBody 842).
Case of
	: (FORM Event.code=On Printing Detail)
		// Nothing to compute: the body text is already in Form.body.
End case
