extends RefCounted

# All positions use the unrotated screen grid at the instant of the punch.
func origin(b,who,ticket,pos):
	if ticket>=0: return Vector2(139+272*ticket+68*(pos%3),195+65*(pos/3))
	if typeof(who)==TYPE_INT: return Vector2(914,109)
	var slot = b.s.gear.find(who)
	if slot>=0: return Vector2(42,161+45*slot)
	return Vector2(480,110)

func trail(b,start,end,u,bend,tint):
	var dist = end-start
	var arc = Vector2(bend,-55)
	var last = start+dist*u+arc*sin(PI*u)
	for i in 7:
		var v = maxf(0,u-i*0.035)
		var pt = start+dist*v+arc*sin(PI*v)
		b.c.draw_line(last,pt,Color(tint,(7-i)*0.095),9-i,true)
		last = pt
	return start+dist*u+arc*sin(PI*u)

func fly(b):
	var step = b.step
	var phase = b.step_phase
	var n = step.money.size()
	# Keep the chips apart until they disappear into the adding window.
	for i in n:
		var part = step.money[i]
		var t = clampf(phase/0.63,0,1)
		if t<=0 or t>=1 or not part[0]: continue
		var start = origin(b,part[1],part[2],part[3])
		var lane = i-(n-1)*0.5
		var end = Vector2(375+lane*minf(76,300.0/n),423)
		var tint = b.GOLD if typeof(part[1])==TYPE_INT or part[1] else b.CREAM
		var point = trail(b,start,end,t,clampf(lane*52,-135,135),tint)
		var scale = minf(1,4.5/n)*(1-smoothstep(0.82,1,t))
		point.x = clampf(point.x,36,924)
		b.c.draw_set_transform(point,0.12*sin(PI*t)*signf(lane),Vector2.ONE*scale)
		b.box(-34,-18,68,36,b.INK,7)
		b.box(-31,-15,62,30,tint,5)
		b.label("$%d"%part[0],0,0,21,b.INK,b.HEAD,57)
		b.c.draw_set_transform(Vector2.ZERO)
	if step.badge and phase<0.66:
		var tax = step.caption=="tax"
		var who = step.effects.keys()[0] if step.effects else ""
		var start = origin(b,who,step.tickets[0] if step.tickets else -1,step.pos)
		var u = smoothstep(0.0,0.62,phase)
		var point = trail(b,start,Vector2(449,422),u,48,b.RED if tax else b.GOLD)
		var scale = (1+0.28*sin(PI*u))*(1-smoothstep(0.52,0.66,phase))
		b.c.draw_set_transform(point,-0.23+0.32*u,Vector2.ONE*scale)
		b.circle(0,3,29,b.INK)
		b.circle(0,0,27,b.CREAM)
		b.circle(0,0,24,b.RED if tax else b.GREEN)
		b.label(step.badge,0,0,28,b.CREAM,b.LOGO,44)
		b.c.draw_set_transform(Vector2.ZERO)
	var hit = (phase-0.54)/0.46
	if hit>0 and hit<0.96:
		for j in 12:
			var ray = Vector2.from_angle(TAU*j/12)
			var pt = Vector2(607,457)+ray*Vector2(72,32)*(0.68+hit*0.6)
			b.star(pt.x,pt.y,(5+j%3)*(1-hit),b.RED if step.caption=="tax" else b.GOLD)

func active_names(b):
	var names = []
	for key in b.step.effects:
		var title
		if typeof(key)==TYPE_INT: title = b.c.prizes.info(key)[b.c.lang]
		elif key=="trade_double": title = b.c.t(key)[0]
		else: title = b.g.kiosk.catalog[key][1+b.c.lang]
		names.append(title+" "+b.step.effects[key])
	if b.step.caption=="tax": names.append(b.c.t(b.g.boss()).split(" · ")[0]+"   ×½")
	return "   ·   ".join(names)

func gear_flash(b,y,phase):
	var wave = sin(PI*phase)
	b.circle(42,y,22+wave*6,Color(b.GOLD,0.36))
	for i in 8:
		var p = Vector2.from_angle(TAU*i/8+phase*0.55)*(21+wave*6)
		b.star(42+p.x,y+p.y,2+wave*3,b.GOLD)

func after_hit(b,progress):
	var r = b.s.history[-1]
	# Resource changes have no cash line, so show them at punch contact.
	var extras = []
	if r.get("gold_earned",false): extras.append(b.c.t("gold_earned"))
	if r.refund: extras.append(b.c.t("refund"))
	if r.effects.has("sweep"):
		extras.append(b.g.kiosk.catalog.sweep[1+b.c.lang]+" +2 "+b.c.t("scraps"))
	if extras and progress>0.18:
		var y = 388-15*smoothstep(0.18,0.6,progress)
		b.box(285,y-16,390,32,b.INK,5)
		b.label("   ·   ".join(extras),480,y,17,b.GOLD,b.HEAD,378)
	if b.g.boss()=="carousel" and progress>0.2 and progress<0.97:
		var angle = PI*0.5*smoothstep(0.47,0.95,progress)
		var center = Vector2(752,260)
		b.c.draw_arc(center,99,-PI/2,-PI/2+maxf(0.02,angle),30,b.INK,11,true)
		b.c.draw_arc(center,99,-PI/2,-PI/2+maxf(0.02,angle),30,b.GOLD,6,true)
		var tip = center+Vector2.UP.rotated(angle)*99
		b.c.draw_set_transform(tip,angle)
		b.c.draw_colored_polygon(PackedVector2Array([Vector2(12,0),Vector2(-6,-10),Vector2(-6,10)]),b.GOLD)
		b.c.draw_set_transform(Vector2.ZERO)
