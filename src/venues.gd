extends RefCounted

# Night scenery on a 960 × 540 canvas. Keep the middle free for the ticket.
const SKY = [Color("083b3d"),Color("182951"),Color("391941"),Color("20162f")]
const GLOW = [Color("53c9a5"),Color("ff794c"),Color("ed5197"),Color("e59849")]
const DARK = Color("10172b")
const LAMP = Color("fff2bf")
var b
var venue
var t

func line(x,y,u,v,col,w=3):
	b.c.draw_line(Vector2(x,y),Vector2(u,v),col,w,true)

func triangle(a,d,e,color):
	b.c.draw_colored_polygon(PackedVector2Array([a,d,e]),color)

func lamp(x,y,i):
	var glow = 0.65+0.35*cos(t*5+i*1.57)
	b.circle(x,y,8,Color(b.GOLD,0.16*glow))
	b.circle(x,y,3,b.GOLD.lerp(LAMP,glow))

func wheel(x,y,r):
	for side in [-1,1]:
		line(x,y,x+side*r*0.6,y+r+20,DARK,12)
		line(x,y,x+side*r*0.6,y+r+20,b.CREAM,3)
	var center = Vector2(x,y)
	for scale in [1.0,0.86,0.38]:
		b.c.draw_arc(center,r*scale,0,TAU,56,DARK,7,true)
		b.c.draw_arc(center,r*scale,0,TAU,56,b.GOLD,2,true)
	for j in 12:
		var ray = Vector2.from_angle(TAU*j/12+t*0.22)
		var p = center+ray*r
		line(x,y,p.x,p.y,LAMP,2)
		lamp(x+ray.x*r*0.86,y+ray.y*r*0.86,j)
		b.box(p.x-10,p.y-3,20,17,DARK,4)
		b.box(p.x-8,p.y,16,11,b.PAPER[j%4],3)
		b.rect(p.x-5,p.y,10,5,DARK)
	b.circle(x,y,16,b.RED)
	b.star(x,y,13,LAMP)

func kiosk(x,y):
	b.rect(x-84,y,168,147,DARK)
	b.rect(x-78,y,156,124,Color("ae502e"))
	b.rect(x-69,y+18,138,96,b.CREAM)
	for i in 4:
		b.rect(x-64+i*33,y+25,28,80,DARK)
		for j in 3:
			b.rect(x-61+i*33,y+30+j*24,22,19,b.PAPER[(i+j)%5])
			b.star(x-50+i*33,y+39+j*24,6,b.RED)
	b.box(x-93,y+109,186,13,b.GOLD)
	b.box(x-64,y-91,128,56,DARK,8)
	b.box(x-60,y-87,120,48,b.GOLD,6)
	b.label("KIOSK",x,y-64,32,b.RED,b.LOGO,112)
	for j in 10:
		var color = b.CREAM if j%2 else b.RED
		b.rect(x-95+j*19,y-37,19,43,color)
		b.circle(x-85.5+j*19,y+6,9.5,color)
		lamp(x-85+j*19,y-31,j)

func pump(x,y):
	b.box(x-12,y-138,24,95,DARK)
	b.circle(x,y-136,47,DARK)
	b.circle(x,y-136,42,Color("d63726"))
	b.circle(x,y-136,36,b.CREAM)
	b.label("95",x,y-138,43,b.RED,b.LOGO)
	line(x+47,y+13,x+69,y+28,DARK,8)
	line(x+69,y+28,x+69,y+92,DARK,8)
	b.c.draw_arc(Vector2(x+55,y+92),14,0,PI,16,DARK,8,true)
	b.box(x-48,y-60,96,202,DARK,11)
	b.box(x-43,y-55,86,190,Color("ca3526"),8)
	b.box(x-39,y-51,78,64,b.CREAM)
	b.box(x-33,y-44,66,43,DARK)
	b.label("0.99",x,y-23,26,b.GOLD)
	b.star(x,y+60,29,b.CREAM)
	b.star(x,y+60,18,b.RED)
	b.box(x-57,y+126,114,18,DARK)
	for j in 9:
		b.rect(x-45+j*10,y-81,10,12,b.CREAM if j%2 else DARK)

func casino(x,y):
	for side in [-1,1]:
		for i in 3:
			b.rect(x+side*(52+i*14)-6,y-40+i*20,12,165-i*20,DARK)
			line(x+side*(52+i*14),y-39+i*20,x+side*(52+i*14),y+122,b.GOLD,2)
	b.rect(x-50,y-100,100,234,DARK)
	for j in 9:
		for i in 4:
			b.rect(x-39+i*22,y-87+j*23,12,13,Color(b.GOLD,0.28 if (i+j)%3 else 0.7))
	for i in 3:
		b.circle(x,y-104-i*14,7-i,b.GOLD)
	b.box(x-95,y-48,190,94,DARK,11)
	b.box(x-90,y-43,180,84,b.RED,9)
	for i in 13:
		for h in [-36,34]: lamp(x-78+i*13,y+h,i)
	b.label("CASINO",x,y-2,42,b.CREAM,b.LOGO)
	for i in 3:
		b.box(x-39+i*27,y+71,24,43,b.CREAM,3)
		b.label("7",x-27+i*27,y+91,27,b.RED,b.LOGO)

func landscape(booth, intro):
	b = booth
	venue = int(b.s.round)/4
	t = b.c.intro_time if intro and b.c.motion else 0.0
	for j in 28:
		b.rect(0,j*15,960,15,SKY[venue].lerp(GLOW[venue],pow(j/28.0,2)))
	for j in 47:
		var x = (j*173+19)%951
		var y = 13+(j*j*37)%221
		b.star(x,y,2+j%4,Color(LAMP,0.5+0.3*sin(t*3+j)))
	for i in 36:
		var h = 55+(i*59)%121
		b.rect(i*27,410-h,27,h,DARK)
		for j in 4:
			b.rect(i*27+6,423-h+j*13,6,5,Color(b.GOLD,0.35))
	b.rect(0,410,960,130,DARK)
	for i in 30: b.rect(i*34,452,23,4,Color(LAMP,0.65))
	for side in [-1,1]:
		var x = 480+side*(348 if intro else 456)
		match venue:
			0: kiosk(x,267)
			1: pump(x,267)
			2: wheel(x,276,101)
			3: casino(x,264)
	for i in 32:
		var x = 15+i*30
		var y = 24+int(39*sin(PI*i/31.0))
		line(x-15,y-3,x+15,y+1,DARK)
		lamp(x,y+3,i)
	if not intro:
		b.rect(0,0,960,540,Color(SKY[venue],0.63))
		b.rect(0,0,960,79,Color(DARK,0.8))
		b.rect(0,78,960,2,GLOW[venue])
		b.rect(0,412,960,94,Color(SKY[venue],0.86))
	b = null

# Small demonstrations use fixed examples. They never touch the campaign board.
func cog(x,y,angle):
	b.c.draw_set_transform(Vector2(x,y),angle)
	for i in 10:
		b.c.draw_set_transform(Vector2(x,y),angle+TAU*i/10)
		b.rect(-4,-28,8,10,b.GOLD)
	b.circle(0,0,22,b.GOLD)
	b.circle(0,0,17,DARK)
	for i in 4:
		var v = Vector2.from_angle(i*PI/2)*12
		b.circle(v.x,v.y,4,b.CREAM)
	b.circle(0,0,6,b.GOLD)
	b.circle(0,0,3,DARK)
	b.c.draw_set_transform(Vector2.ZERO)

func jam_demo(u):
	var run = smoothstep(0,0.69,u)
	var shudder = 3*sin(75*u)*(1-smoothstep(0.69,1,u)) if u>0.69 else 0.0
	for side in [-1,1]:
		cog(480+side*137+shudder,231,side*run*2.6)
		for i in 3:
			var x = 480+side*(65+i*14)
			line(x+side*5,225,x,231,b.CREAM)
			line(x,231,x+side*5,237,b.CREAM)
	b.c.draw_set_transform(Vector2(480+shudder,221+run*10),-0.15+0.2*run)
	b.box(-46,-27,92,54,b.GOLD,3)
	for j in 5:
		for x in [-46,46]: b.circle(x,j*11-22,3,DARK)
	b.c.draw_arc(Vector2.ZERO,16,-PI*0.8,PI*0.73,28,DARK,4,true)
	triangle(Vector2(-17,-18),Vector2(-4,-11),Vector2(-15,-4),DARK)
	b.c.draw_set_transform(Vector2.ZERO)
	var stop = smoothstep(0.52,0.69,u)
	if stop>0:
		var r = 30*stop+absf(shudder)
		b.c.draw_arc(Vector2(480,231),r,0,TAU,44,Color("ec3824"),6,true)
		line(480-r*0.7,231-r*0.7,480+r*0.7,231+r*0.7,Color("ec3824"),7)

func tax_demo(u):
	b.label("$25",353,231,40,b.CREAM,b.HEAD,86)
	for i in 2:
		var x = 406+i*120
		line(x,231,x+23,231,b.GOLD,4)
		triangle(Vector2(x+14,222),Vector2(x+27,231),Vector2(x+14,240),b.GOLD)
	var hit = smoothstep(0.52,0.91,u)
	var rebound = sin(PI*smoothstep(0.91,1.14,u))
	b.c.draw_set_transform(Vector2(480,222+9*hit-4*rebound),-0.12,Vector2.ONE*(1.18-0.18*hit))
	b.box(-39,-22,78,44,b.RED,4)
	b.c.draw_rect(Rect2(-36,-19,72,38),b.CREAM,false,2)
	b.label("−50%",0,0,25,b.CREAM,b.LOGO,65)
	b.c.draw_set_transform(Vector2.ZERO)
	b.label("$12" if hit>=1 else "…",606,231,roundi(40+7*rebound),b.GOLD,b.HEAD,86)

func demo_grid(x,angle,bank,phase):
	b.c.draw_set_transform(Vector2(x,231),angle)
	b.box(-31,-31,62,62,b.CREAM,5)
	for p in 9:
		var px = (p%3-1)*19
		var py = (p/3-1)*19
		var corner = p in [0,2,6,8]
		var halved = bank and corner and phase>=0.45+p*0.045
		b.circle(px,py,9,b.RED if halved else b.GREEN)
		if bank: b.label("½" if halved else "$",px,py,15,b.CREAM)
		elif p==0: b.star(px,py,8,b.GOLD)
		else: b.circle(px,py,3,b.CREAM)
	b.c.draw_set_transform(Vector2.ZERO)

func carousel_demo(u):
	var turn = smoothstep(0.44,0.98,u)
	demo_grid(347,0,false,u)
	demo_grid(437,0,false,u)
	demo_grid(565,turn*PI/2,false,u)
	b.c.draw_arc(Vector2(565,231),49,-0.7,0.65,24,b.GOLD,4,true)
	triangle(Vector2(592,253),Vector2(602,267),Vector2(612,254),b.GOLD)
	b.label("90°",648,231,26,b.GOLD,b.LOGO,55)

func house_demo(u):
	for side in [-1,1]:
		for i in 3:
			var x = 480+side*(92+i*34)
			var y = 231-16*(1-smoothstep(i*0.12,0.55+i*0.12,u))
			b.circle(x,y+4,22,b.INK)
			b.circle(x,y,22,b.CREAM)
			for j in 8:
				var angle = TAU*j/8+u*side
				b.c.draw_arc(Vector2(x,y),19,angle,angle+0.4,6,b.RED,6,true)
			b.circle(x,y,15,b.RED)
			b.label("½",x,y,24,b.CREAM,b.LOGO)
	demo_grid(480,0,true,u)

func introduction(booth):
	landscape(booth,true)
	b = booth
	var c = b.c
	var u = minf(t,1.5) if c.motion else 1.5
	var entrance = 1-smoothstep(0.0,0.42,u)
	var slide = [-1,1,-1,1][venue]*entrance*18
	# The controls stay fixed from the first frame so a quick click always works.
	b.box(233,76,494,394,Color(0,0,0,0.45),16)
	b.box(233,67,494,394,DARK,16)
	b.box(237,71,486,386,b.GOLD,14)
	b.box(241,75,478,378,b.RED,11)
	for i in 20:
		for x in [250,710]: lamp(x,87+18.7*i,i)
	for i in 24:
		for edge in [83,445]: lamp(268+18.5*i,edge,i)
	b.rect(260,93,440,342,b.CREAM)
	for x in [260,700]:
		for j in 18: b.circle(x,101+j*19,3,b.RED)
	b.label(c.t("venues")[venue].to_upper()+"  ★  "+c.t("boss_round")+" %02d"%b.g.number(),480,112,18,b.INK,b.HEAD,391)
	var title = c.t(b.g.boss()).split(" · ")[0]
	var bounce = sin(PI*smoothstep(0.32,0.62,u))
	b.label(title,480+slide,154,roundi(44+5*bounce),b.RED,b.LOGO,371)
	b.box(278,185,404,92,b.GOLD,8)
	b.box(281,188,398,86,DARK,6)
	match venue:
		0: jam_demo(u)
		1: tax_demo(u)
		2: carousel_demo(u)
		3: house_demo(u)
	for j in 2: b.label(c.t("boss_rules")[venue][j],480,299+j*24,19,b.INK,b.BODY,398)
	b.stripes(282,348,396,b.RED)
	b.label(c.t("goal")+"  $%d"%b.s.goal,361,389,27,b.GREEN,b.HEAD,154)
	b.button("face_boss",c.t("boss_go"),453,366,221,47,b.GREEN,24)
	b.button("lang","EN" if not c.lang else "DE",866,13,72,30,b.INK,16)
	b = null

func victory(booth,elapsed):
	landscape(booth,true)
	b = booth
	var c = b.c
	for i in 4:
		var age = (elapsed-0.48-i*0.21)/0.95
		if age<=0 or age>=1: continue
		var center = [Vector2(144,148),Vector2(799,172),Vector2(680,98),Vector2(235,105)][i]
		var ink = Color([b.GOLD,LAMP,b.PAPER[5],b.GOLD][i],1-smoothstep(0.55,1.0,age))
		for j in 24:
			var ray = Vector2.UP.rotated(TAU*j/24)*(105+36*(j%2))
			var tip = center+ray*(1-pow(1-age,3))+Vector2.DOWN*95*age*age
			c.draw_line(tip-ray*0.14*(1-age),tip,ink,3,true)
			b.circle(tip.x,tip.y,2,ink)
	var lift = 1-smoothstep(0.0,0.32,elapsed)
	var exit = smoothstep(1.58,1.85,elapsed)
	var impact = sin(PI*smoothstep(0.48,0.67,elapsed))
	c.draw_set_transform(Vector2(480,268+430*(lift+exit)+9*impact),-0.07+lift*0.25)
	b.box(-238,-118,476,250,DARK,14)
	b.box(-238,-126,476,250,b.GOLD,14)
	b.box(-230,-118,460,234,b.CREAM,9)
	for side in [-1,1]:
		for j in 12: b.circle(side*218,-99+j*18,4,b.RED)
		b.star(side*172,-65,27,b.GOLD)
	b.label(c.t(b.g.boss()).split(" · ")[0],0,-66,42,DARK,b.LOGO,270)
	b.label("$%d  /  $%d"%[b.s.score,b.s.goal],0,85,28,b.GREEN)
	if elapsed>0.32:
		var scale = 1+0.8*(1-smoothstep(0.32,0.48,elapsed))
		c.draw_set_transform(Vector2(480,278+430*exit+9*impact),-0.13,Vector2.ONE*scale)
		b.box(-211,-49,422,98,b.RED,7)
		c.draw_rect(Rect2(-204,-42,408,84),b.CREAM,false,3)
		b.label(c.t("boss_defeated"),0,0,56,b.CREAM,b.LOGO,388)
	c.draw_set_transform(Vector2.ZERO)
	b = null
