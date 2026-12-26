// Dashboard wrapper: writes the certificate PDF ("certificate") or the production report ("report").
#DECLARE($kind : Text)
cs.VerdantDashboard.new().pdf(Form; $kind)
