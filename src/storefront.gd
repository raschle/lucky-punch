extends RefCounted

const Skill = preload("res://src/prizes.gd").Skill

const RED = Color("b31b1f")
const GOLD = Color("ffce59")
const INK = Color("101e28")
const CREAM = Color("ffeac3")
const GREEN = Color("085c3b")
var b
var c
var g
var s
var catalog

func paint(booth):
	b = booth
	c = b.c
	g = c.game
	s = g.s
	catalog = g.kiosk.catalog
	b.burst()
	match c.screen:
		"shop": shop()
		"swap": swap()
		"gear": loadout()
	b = null
	c = null

func title(key):
	return catalog[key][1+c.lang]

func description(key):
	return catalog[key][3+c.lang]

func tier(key):
	return [3,5,8].find(int(catalog[key][0]))

func tint(key):
	return [Color("b8dbb5"),Color("94d3ec"),GOLD][tier(key)]

func paragraph(text,x,y,width,size,color):
	var lines = []
	var line = ""
	for word in text.split(" "):
		if line and b.BODY.get_string_size(line+" "+word,0,-1,size).x>width:
			lines.append(line)
			line = ""
		line += (" " if line else "")+word
	lines.append(line)
	for i in lines.size():
		b.label(lines[i],x,y+(i-(lines.size()-1)*0.5)*(size+2),size,color,b.BODY,width)

func coin(x,y):
	b.circle(x,y+2,13,INK)
	b.circle(x,y,12,GOLD)
	b.circle(x,y,9,Color("cc731a"))
	b.circle(x,y,8,GOLD)
	b.star(x,y,7,Color("a34614"))

# Use the shop artwork for all six slots, including extras without a position.
func equipment(booth,receipt,keeping):
	b = booth
	c = b.c
	g = b.g
	s = g.s
	catalog = g.kiosk.catalog
	var active = {} if keeping else receipt.effects.duplicate()
	if g.bank() and s.score>=s.goal: active.carry = true
	if s.score==s.goal: active.exact = true
	if g.boss()!="jam": active.spring = true
	if b.step: active = b.step.effects
	elif c.timer>0 and c.timer<=c.PUNCH_TIME:
		for key in active.keys():
			if key not in ["insurance","sweep","exact","carry"]: active.erase(key)
	var spent = {"gold":"gold","window":"window","safety":"safe","center":"center","insurance":"refund"}
	b.box(12,84,60,58+s.gear.size()*45,Color("062729"),9)
	b.button("gear",c.t("opengear"),14,86,56,27,INK,15)
	b.label("%d / 6"%s.gear.size(),42,126,14,CREAM)
	for i in s.gear.size():
		var key = s.gear[i]
		var y = 161+i*45
		var id = "badge"+str(i)
		var lit = active.has(key)
		var used = spent.has(key) and s.flags.has(spent[key]) and not lit
		if lit or c.hover==id: b.circle(42,y,22,GOLD if lit else CREAM)
		var pulse = lit and (b.step or c.timer>0)
		var phase = b.step_phase if b.step else clampf(1-c.timer/c.PUNCH_TIME,0,1)
		if pulse: b.fx.gear_flash(b,y,phase)
		badge(key,42,y,0.61+0.13*sin(PI*phase) if pulse else 0.61)
		if used: b.circle(42,y,20,Color(0,0.1,0.1,0.62))
		if lit:
			b.circle(57,y+13,6,INK)
			b.circle(57,y+13,4,GOLD)
		b.target(id,18,y-21,48,42)
		if c.hover==id and c.timer<=0:
			b.gear_hint = title(key)+"   ·   "+description(key)
			if used: b.gear_hint += "   ·   "+c.t("used_extra")
	b = null
	c = null

func badge(key,x,y,zoom=1.0):
	c.draw_set_transform(Vector2(x,y)*(1.0-zoom),0,Vector2.ONE*zoom)
	var color = tint(key)
	for j in 16:
		var vec = Vector2.from_angle(j*PI/8)*26
		b.circle(x+vec.x,y+vec.y,6,INK)
	b.circle(x,y,27,color)
	b.circle(x,y,24,CREAM)
	c.draw_set_transform(Vector2(x,y),-0.14,Vector2.ONE*zoom)
	match key:
		"spring":
			for i in 5:
				var h = -14+i*6
				c.draw_line(Vector2(-11,h),Vector2(11,h+3),INK,4,true)
				if i<4: c.draw_line(Vector2(11,h+3),Vector2(-11,h+6),RED,3,true)
		"center","window","horizon":
			for i in 4: b.circle(0,0,18-i*4,[INK,color,RED if key=="center" else INK,CREAM][i])
			if key=="horizon": b.circle(0,0,13,INK)
			if key=="window": b.label("×4",0,0,16,CREAM)
		"loaded": b.symbol("die",0,0)
		"royal": b.symbol("crown",0,0)
		"exact","dealer","claim":
			coin(-5,-4)
			coin(5,4)
			if key=="claim": b.label("+",4,2,19,RED)
		"mill","copy","carry","fine","big":
			for j in [4,0]:
				b.box(-18+j,-13+j,32,23,INK,3)
				b.box(-16+j,-11+j,28,19,GOLD if j else CREAM,2)
			b.label({"mill":"20","copy":"×2","carry":"+1","fine":"$10","big":"$5"}[key],-2,-2,16,RED)
		"opposite","corner","foil","clean":
			for i in 9:
				b.circle(-11+i%3*11,-11+i/3*11,4,INK)
			for i in {"opposite":[0,8],"corner":[0,2,6,8],"foil":[4,7],"clean":[4]}[key]:
				b.circle(-11+i%3*11,-11+i/3*11,5,RED)
		"insurance","safety":
			c.draw_colored_polygon(PackedVector2Array([Vector2(-15,-12),Vector2(0,-17),Vector2(15,-12),Vector2(12,7),Vector2(0,18),Vector2(-12,7)]),GREEN)
			b.star(0,-1,11,CREAM)
		"sweep":
			for i in 9: b.circle(i%3*10-10,i/3*10-10,4,b.PAPER[i%5])
			c.draw_line(Vector2(-8,15),Vector2(13,-17),INK,4,true)
			c.draw_line(Vector2(-16,8),Vector2(0,18),RED,8,true)
		"ink":
			b.circle(0,6,12,RED)
			c.draw_colored_polygon(PackedVector2Array([Vector2(-11,1),Vector2(0,-18),Vector2(11,1)]),RED)
			b.circle(-4,7,3,CREAM)
		_:
			b.star(0,0,22,RED)
			b.label({"one":"×3","gold":"×2","shift":"II"}[key],0,0,16,CREAM)
	c.draw_set_transform(Vector2.ZERO)

func tag(id,text,x,y,w,enabled,face=RED):
	if enabled:
		b.button(id,text,x,y,w,34,face,18)
	else:
		b.box(x,y,w,34,Color("534d43"),5)
		b.label(text,x+w/2,y+16,16,Color("e3d4bb"),b.HEAD,w-10)

func card(x,key,i):
	var center = x+107
	var paper = CREAM if key else Color("c8bca4")
	b.box(x+3,99,214,238,Color(0,0,0,0.5))
	b.box(x,94,214,238,paper)
	c.draw_rect(Rect2(x+6,100,202,226),INK,false,1)
	for j in 12:
		for side in [x,x+214]: b.circle(side,104+j*19,3,Color("053234"))
	if not key:
		b.star(center,188,26,RED)
		b.label(c.t("sold"),center,242,24,RED,b.LOGO)
		return
	b.rect(x+7,101,200,25,tint(key))
	b.label(c.t("grade")[tier(key)].to_upper(),center,113,14)
	badge(key,center,159,0.90)
	b.label(title(key),center,203,23,INK,b.LOGO,188)
	paragraph(description(key),center,250,186,13,INK)
	var price = g.kiosk.price(s,key)
	var text = c.t("freeprice") if not price else "%s  ·  %d"%[c.t("buy"),price]
	tag("offer"+str(i),text,x+23,284,168,s.coins>=price,GREEN if not price else RED)

func ticket(x):
	var shop = s.shop
	b.box(x,94,214,238,b.PAPER[int(shop.ticket)])
	c.draw_rect(Rect2(x+6,100,202,226),INK,false,2)
	if shop.ticket>=g.SILVER:
		b.label(c.t("families")[shop.ticket],x+107,112,21,INK,b.LOGO,180)
		b.label(c.t("special_short")[int(shop.ticket)-g.SILVER],x+107,132,13,INK,b.HEAD,191)
	else: b.label(c.t("families")[shop.ticket],x+107,122,24,INK,b.LOGO,182)
	b.stripes(x+21,143,172,RED)
	for i in 9:
		var cx = x+61+(i%3)*46
		var cy = 170+i/3*43
		var v = str(shop.grid[i])
		b.circle(cx,cy,20,INK)
		b.circle(cx,cy,18,CREAM)
		if v in ["star","bomb","die","crown"]:
			c.draw_set_transform(Vector2(cx,cy),0,Vector2(0.75,0.75))
			b.symbol(v,0,0)
			c.draw_set_transform(Vector2.ZERO)
		elif v=="bonus":
			b.circle(cx,cy,18,GOLD)
			b.circle(cx,cy,15,INK)
			b.label("×3",cx,cy,17,GOLD)
		elif v=="x2" and "foil" in s.gear and g.Rules.adjacent(shop.grid,i):
			b.circle(cx,cy,17,GREEN)
			b.label("×4",cx,cy,19,CREAM)
		elif v=="void": b.label(c.t("void"),cx,cy,14,RED,b.HEAD,33)
		else: b.printed_amount(v,cx,cy,true)
	var cost = g.kiosk.ticket_price(g)
	tag("purchase",c.t("lockedin") if shop.bought else c.t("buy_ticket")%cost,x+23,284,168,not shop.bought and s.coins>=cost and not (shop.has("second") and shop.copy))

func shop():
	var sh = s.shop
	b.label(c.t("free" if sh.free else "kiosk"),134,32,37,CREAM,b.LOGO,222)
	b.stripes(34,62,204,GOLD)
	coin(303,26)
	b.label("%d %s"%[s.coins,c.t("coins")],393,26,21,GOLD,b.HEAD,136)
	b.label("%d %s"%[s.scraps,c.t("scraps")],571,26,21,CREAM,b.HEAD,168)
	var place = g.next_place(c)
	b.label("%s %02d   ·   %s   ·   $%d"%[c.t("round"),g.number()+1,place,g.goal_for(s.round+1)],490,64,18,CREAM,b.BODY,462)
	for i in 3:
		card(27+i*231,sh.offers[i],i)
	if sh.free:
		b.star(827,160,43,GOLD)
		paragraph(c.t("gift"),827,234,184,18,CREAM)
	else: ticket(720)
	b.button("gear",c.t("active")+"   %d/6"%s.gear.size(),30,352,178,35,INK,17)
	for i in 6:
		var x = 223+i*120
		var key = s.gear[i] if i<s.gear.size() else ""
		b.box(x,352,110,35,tint(key) if key else Color("052426"))
		b.label(title(key) if key else "–",x+55,369,15,INK if key else CREAM,b.HEAD,102)
	var hint = ""
	if not sh.safe: hint = c.t("copyrisk")
	elif sh.copy: hint = c.t("copies")
	elif c.hover=="purchase": hint = c.t("ticketinfo")
	elif c.hover=="duplicate": hint = description("copy")
	elif c.hover=="sell": hint = description("dealer")
	elif s.carry: hint = c.t("bank")
	elif sh.bought: hint = c.t("lockedin")+"   ·   "+c.t("families")[sh.ticket]
	elif not sh.free: hint = c.t("ticketinfo")
	if not sh.free and sh.has("second"):
		tag("release",c.t("release"),30,405,204,true,INK)
		if not sh.safe: hint = c.t("unsafe_second")
	if not sh.free and g.has(Skill.CHOICE) and not sh.bought and not (sh.has("second") and sh.copy):
		tag("family",c.t("swap_family"),710,405,216,true,INK)
		if sh.safe: hint = c.t("family")+"   ·   "+c.t("families")[sh.family_choice]
	if sh.safe and not sh.free and sh.ticket>=g.SILVER and c.hover=="purchase":
		paragraph(c.t("special_long")[int(sh.ticket)-g.SILVER],480,422,436,14,GOLD)
	else: b.label(hint,480,420,16,GOLD,b.BODY,445 if sh.has("second") or g.has(Skill.CHOICE) else 904)
	if sh.free:
		tag("skipgift",c.t("skipgift"),387,463,186,true,INK)
	else:
		tag("reroll",c.t("reroll")+"  ·  %d"%sh.cost,31,463,194,s.coins>=sh.cost,INK)
		if "dealer" in s.gear:
			tag("sell",c.t("sell"),242,463,215,s.scraps>=10 and not sh.sold,INK)
		if "copy" in s.gear:
			tag("duplicate",c.t("uncopy" if sh.copy else "copy"),476,463,205,not (sh.has("second") and sh.bought),GREEN if sh.copy else INK)
		tag("proceed",c.t("proceed")+"   →",710,463,216,sh.safe,GREEN)
	b.button("menu",c.t("menu"),755,22,90,32)
	b.button("lang","EN" if not c.lang else "DE",864,22,62,32)

func loadout():
	b.panel()
	b.label(c.t("equipment"),480,99,30,RED,b.LOGO,423)
	if not s.gear: b.label(c.t("noupgrades"),480,262,20)
	for i in s.gear.size():
		var key = s.gear[i]
		var y = 155+i*45
		b.box(179,y-17,171,34,tint(key))
		b.label(title(key),264,y,18,INK,b.HEAD,161)
		paragraph(description(key),569,y,410,14,INK)
	b.button("back",c.t("back"),380,418,200,36,RED)
	b.button("lang","EN" if not c.lang else "DE",727,86,49,27)

func swap():
	var key = s.shop.offers[c.offer]
	b.panel()
	b.label(c.t("remove")+"   ·   "+title(key),480,100,28,RED,b.LOGO,430)
	b.label(c.t("replace"),480,153,17)
	for i in 6:
		b.button("slot"+str(i),title(s.gear[i]),177+i%3*206,184+i/3*50,192,36,RED if i==c.replacement else INK)
	b.button("cancel",c.t("back"),220,410,210,40)
	if c.replacement>=0:
		var old = s.gear[c.replacement]
		b.label(c.t("gone")+"   ·   "+title(old),480,304,19,RED)
		paragraph(description(old),480,343,540,17,INK)
		if old=="copy" and s.shop.copy: b.label(c.t("loss_copy"),480,377,16,RED)
		b.button("swap",c.t("replacebtn")+"  ·  %d"%g.kiosk.price(s,key),530,410,210,40,GREEN)
	b.button("lang","EN" if not c.lang else "DE",727,86,49,27)
