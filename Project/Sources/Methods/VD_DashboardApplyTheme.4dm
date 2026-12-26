// Dashboard wrapper: applies the saved theme and appearance to the window's objects.
#DECLARE()

var $c : Object:=cs.VerdantDashboard.new().applyTheme(Form)

OBJECT SET RGB COLORS(*; "rPaper"; $c.paper; $c.paper)
OBJECT SET RGB COLORS(*; "rHeader"; $c.header; $c.header)
OBJECT SET RGB COLORS(*; "rAccent"; $c.accent; $c.accent)
OBJECT SET RGB COLORS(*; "rBrand"; $c.title; $c.header)
OBJECT SET RGB COLORS(*; "rSub"; $c.sub; $c.header)
OBJECT SET RGB COLORS(*; "rStatus"; $c.sub; $c.header)
OBJECT SET RGB COLORS(*; "rListLabel"; $c.accent; $c.paper)
OBJECT SET RGB COLORS(*; "rDetailLabel"; $c.accent; $c.paper)
OBJECT SET RGB COLORS(*; "rFoot"; $c.muted; $c.paper)
OBJECT SET RGB COLORS(*; "detailText"; $c.ink; $c.card)
