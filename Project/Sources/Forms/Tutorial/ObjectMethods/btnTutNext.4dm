// Moves to the next tutorial step (stops at the last one) and saves the position.
Form.index:=cs.VerdantTutorial.new().move(Form.index; 1; Form.steps.length)
Form.stepLabel:="Step "+String(Form.index+1)+" of "+String(Form.steps.length)
Form.stepTitle:=Form.steps[Form.index].title
Form.stepBody:=Form.steps[Form.index].body
cs.VerdantPreferences.new().setTutorialStep(Form.index)
