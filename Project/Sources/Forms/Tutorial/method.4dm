// Tutorial form method: loads the steps and shows the first one.
Case of
	: (Form event code=On Load)
		Form.steps:=cs.VerdantTutorial.new().steps()
		Form.index:=0
		Form.stepLabel:="Step 1 of "+String(Form.steps.length)
		Form.stepTitle:=Form.steps[0].title
		Form.stepBody:=Form.steps[0].body
End case
