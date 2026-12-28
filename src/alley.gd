extends RefCounted

const NIGHT = Color("120f22")
const PINK = Color("ff5689")
const MINT = Color("68f4cb")
const EDGE = Color("372441")

func draw(b):
	var c = b.c
	var s = b.s
	var t = c.intro_time if c.motion else 1.0
	var lit = fmod(t,5.0)
	var glow = 0.48 if (lit>0.25 and lit<0.31) or (lit>0.38 and lit<0.43) else 1.0
	b.rect(0,0,960,540,NIGHT)
	for j in 20:
		for i in 13:
			var x = i*82-(j%2)*41
			b.box(x,j*28,79,25,EDGE.lightened(0.015*((i*7+j)%4)),3)
	for x in [76,884]:
		b.rect(x-6,0,12,540,NIGHT)
		b.rect(x-3,0,3,540,Color("614268"))
		for j in 4: b.box(x-11,64+127*j,22,10,NIGHT)
	for x in [322,638]: b.rect(x-3,0,6,39,NIGHT)
	b.box(225,26,510,98,NIGHT,13)
	for i in [12,7,3]:
		c.draw_rect(Rect2(235,35,490,77),Color(PINK,glow*2.5/i),false,i)
	b.label(c.t("market").to_upper(),480,75,51,PINK.darkened(1-glow),b.LOGO,414)
	for x in [269,691]: b.star(x,73,15,MINT)
	# A brim, two blinking eyes and a turned-up collar in the shop window.
	b.box(102,39,107,129,NIGHT,23)
	b.box(119,50,72,40,Color("674472"),12)
	b.rect(119,75,72,9,PINK)
	b.box(108,83,94,10,Color("966098"),4)
	for side in [-1,1]:
		var x = 155+side*18
		b.box(x-8,103,16,2 if fmod(t,4)<0.12 else 6,MINT,2)
		c.draw_colored_polygon(PackedVector2Array([Vector2(155,157),Vector2(155+side*46,118),Vector2(155+side*46,158)]),Color("65374f"))
	b.box(755,75,169,43,NIGHT)
	b.label("%d  "%s.coins+c.t("coins"),840,96,21,b.GOLD,b.HEAD,155)
	b.box(217,133,526,32,NIGHT)
	b.label(c.t("market_round")%[b.g.number(),s.goal],480,149,18,b.CREAM,b.BODY,500)
	var n = s.market.size()
	for i in n:
		var key = s.market[i].id
		var words = c.t("trade_"+key)
		var x = 480+(i-(n-1)*0.5)*286
		var chosen = c.trade_choice==i
		var target = "trade"+str(i)
		var tone = MINT if chosen else b.GOLD if c.hover==target else b.CREAM
		var y = 189-roundi(7*smoothstep(0,0.25,t-0.06*i))
		b.box(x-135,y-4,270,230,NIGHT,9)
		b.box(x-131,y,262,220,tone,6)
		for side in [-1,1]:
			for j in 15: b.circle(x+side*131,y+7+15*j,3,NIGHT)
		b.circle(x-97,y+31,22,NIGHT)
		b.circle(x-97,y+31,19,EDGE)
		b.label({"double":"×2","blind":"?","fake":"$","time":"↶","curse":"×4"}[key],x-97,y+31,24,PINK,b.LOGO,35)
		b.label(words[0],x+21,y+19,24,b.INK,b.LOGO,186)
		var duration = c.t("market_next_round")
		if key=="curse": duration = c.t("market_next_rounds")%b.g.Market.CURSE_ROUNDS
		b.label(duration,x+21,y+43,15,b.RED,b.HEAD,190)
		b.stripes(x-108,y+60,216,b.RED)
		for section in 2:
			var color = b.GREEN if section==0 else b.INK
			var top = y+78+75*section
			var heading = c.t("market_benefit" if section==0 else "market_drawback")
			b.box(x-58,top-11,116,22,color,4)
			b.label(heading,x,top,15,Color.WHITE)
			var lines = words[section+1].split("\n")
			for j in lines.size():
				b.label(lines[j],x,top+24+j*20,17,color,b.BODY,238)
		b.target(target,x-132,y,264,220)
	b.rect(0,419,960,121,NIGHT)
	b.label(c.t("market_tip") if c.trade_choice<0 else c.t("trade_"+s.market[c.trade_choice].id)[3],480,440,17,b.CREAM,b.BODY,900)
	b.button("leave_market",c.t("market_skip"),195,467,260,47,EDGE,22)
	if c.trade_choice>=0: b.button("take_trade",c.t("market_take"),505,467,260,47,b.GREEN,22)
	else: b.label(c.t("market_pick"),635,490,21,MINT)
	b.button("lang","EN" if not c.lang else "DE",853,20,72,31,NIGHT,16)

func review(b):
	var c = b.c
	var s = b.s
	c.targets.clear()
	b.rect(0,413,960,127,NIGHT)
	b.label(c.t("trade_time")[0]+"   ·   +$%d   ·   $%d / $%d"%[s.history[-1].pay,s.score,s.goal],480,435,23,b.GOLD)
	b.button("accept_hit",c.t("accept_hit"),175,461,295,44,b.GREEN,20)
	b.button("rewind",c.t("rewind"),490,461,295,44,b.RED,20)
	b.label(c.t("rewind_warning") if s.review.outcome=="lost" else c.t("rewind_hint"),480,524,16,b.CREAM,b.BODY,928)
