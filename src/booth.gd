extends RefCounted

const Skill = preload("res://src/prizes.gd").Skill
var version_label := "v" + str(ProjectSettings.get_setting("application/config/version"))

var fx = preload("res://src/punch_fx.gd").new()
var alley = preload("res://src/alley.gd").new()
var venues = preload("res://src/venues.gd").new()
var storefront = preload("res://src/storefront.gd").new()
const ART = preload("res://mockups/punch-counter.png")
const HEAD = preload("res://assets/FiraSansCondensed-Heavy.ttf")
const LOGO = preload("res://assets/FiraSansCondensed-HeavyItalic.ttf")
const BODY = preload("res://assets/FiraSans-Bold.ttf")
const INK = Color("101e28")
const CREAM = Color("ffeac3")
const RED = Color("b31b1f")
const GOLD = Color("ffcf40")
const EXTRA_HIT = Color("ff681c")
const GREEN = Color("085c3b")
const PAPER = [Color("ffce59"),Color("b8dbb5"),Color("ff9680"),Color("90d2d6"),Color("ffc374"),Color("cfadfa"),Color("faaace"),Color("93c2ff"),Color("cfdfec"),Color("ffcc46"),Color("ce9fe5")]
var c
var g
var s
var grain
var lamp_phase := 0
var preview
var shown
var marked := {}
var gear_hint := ""
var lesson := {}
var step = null
var step_index := -1
var step_phase := 0.0
var striking := false
var demo = preload("res://src/game.gd").new()
var cards
var styles = {}

func _init():
	var noise = Image.create(960,540,false,Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 4815
	for y in 540:
		for x in 960:
			var v = rng.randf()
			noise.set_pixel(x,y,Color(v,v,v,rng.randf_range(0,0.095)))
	grain = ImageTexture.create_from_image(noise)

func label(value,x,y,size,color=INK,font=HEAD,width=1000):
	var text = str(value)
	while font.get_string_size(text,0,-1,size).x > width and size > 1:
		size -= 1
	var w = font.get_string_size(text,0,-1,size).x
	c.draw_string(font,Vector2(round(x-w/2),round(y+size*0.35)),text,0,-1,size,color)

func rect(x,y,w,h,col):
	c.draw_rect(Rect2(x,y,w,h),col)

func circle(x,y,r,col):
	c.draw_circle(Vector2(x,y),r,col,true,-1,true)

func patch(x,y,w,h,u,v,a,b):
	c.draw_texture_rect_region(ART,Rect2(x,y,w,h),Rect2(u,v,a,b))

func target(id,x,y,w,h):
	c.targets[id] = Rect2(x,y,w,h)

func box(x,y,w,h,col,radius=5):
	var key = [col,radius]
	if not styles.has(key):
		var style = StyleBoxFlat.new()
		style.bg_color = col
		style.set_corner_radius_all(radius)
		styles[key] = style
	c.draw_style_box(styles[key],Rect2(x,y,w,h))

func button(id,text,x,y,w,h,col=INK,size=18):
	target(id,x,y,w,h)
	var focus = c.hover==id
	var trim = GOLD if focus else CREAM
	var face = col.lightened(0.13) if focus else col
	box(x-2,y-1,w+4,h+6,Color(0,0,0,0.34),7)
	box(x-2,y-2,w+4,h+5,INK,7)
	box(x-1,y-1,w+2,h+2,trim,6)
	box(x,y,w,h,face,5)
	rect(x+5,y+1,w-10,1,Color(1,1,1,0.24))
	rect(x+5,y+h-3,w-10,2,Color(0,0,0,0.17))
	if w>=150:
		for dx in [10,w-10]:
			circle(x+dx,y+h/2,2,trim)
	label(text,x+w/2,y+h/2-1,size,trim,HEAD,w-(32 if w>=150 else 8))

func star(x,y,r,color=RED):
	var pts = PackedVector2Array()
	for i in 10:
		pts.append(Vector2(x,y)+Vector2.UP.rotated(i*PI/5)*(r if i%2==0 else r*0.48))
	c.draw_colored_polygon(pts,color)

func stripes(x,y,w,color):
	rect(x,y-3,w,1,color)
	rect(x,y,w,2,color)

func burst():
	for i in 32:
		var a = TAU*i/32
		var center = Vector2(480,268)
		c.draw_colored_polygon(PackedVector2Array([center,center+Vector2.from_angle(a)*580,
			center+Vector2.from_angle(a+0.094)*580]),Color(1,0.9,0.55,0.044))
	for i in 24:
		var x = 27+(i*67)%180
		if i%2: x = 960-x
		var y = 28+i*43%482
		var r = 4+i%5
		if i%3: star(x,y,r,CREAM if i%2 else GOLD)
		else: circle(x,y,4,PAPER[i%5])

func souvenir(side):
	c.draw_set_transform(Vector2(153 if side<0 else 807,273),side*0.22)
	var paper = PAPER[0 if side<0 else 2]
	box(-107,-145,222,311,Color(0,0,0,0.35),12)
	box(-111,-155,222,310,paper,12)
	for i in 2:
		var d = 8+i*4
		c.draw_rect(Rect2(-111+d,-155+d,222-2*d,310-2*d),INK,false,2-i)
	for edge in [-111,111]:
		for i in 21: circle(edge,-140+14*i,3,Color("063638"))
	for y in [-155,155]:
		var edge = 0.0 if y<0 else PI
		c.draw_arc(Vector2(0,y),10,edge,edge+PI,32,Color("053234"),19,true)
	for y in [-114,114]:
		for i in [-1,0,1]: star(i*34,y,16 if not i else 10)
	for y in [-84,84]: stripes(-86,y,172,INK)
	for i in 32:
		circle(cos(i*PI/16)*66,sin(i*PI/16)*66,8,RED)
	circle(0,0,67,RED)
	circle(0,0,61,CREAM)
	circle(0,0,57,INK)
	star(0,0,48,GOLD)
	star(0,0,32,RED)
	star(0,0,18,CREAM)
	c.draw_set_transform(Vector2.ZERO)

func home():
	burst()
	souvenir(-1)
	souvenir(1)
	box(246,44,480,470,Color(0,0,0,0.46),21)
	box(240,34,480,470,INK,20)
	box(244,38,472,462,GOLD,16)
	box(247,41,466,456,RED,14)
	box(263,57,434,424,INK,8)
	box(266,60,428,418,CREAM,6)
	for edge in [255,705]:
		for i in 18: bulb(edge,56+25*i,i)
	for edge in [49,489]:
		for i in 17: bulb(280+i*25,edge,i)
	for x in [302,658]:
		star(x,132,12)
	star(480,88,14)
	stripes(365,90,91,RED)
	stripes(504,90,91,RED)
	var title = c.t("window_title").to_upper()
	label(title,482,136,58,Color("ddb277"),LOGO,313)
	label(title,480,132,58,RED,LOGO,313)
	label(c.t("tagline"),480,177,18,INK,BODY,376)
	label(c.t("route"),480,204,15,GREEN,HEAD,372)
	var y = 219 if c.running else 240
	if c.running:
		button("resume",c.t("resume")+"  ·  %02d"%g.number()+("  ·  "+c.t("levels")[g.level()] if g.level() else ""),311,y,338,36,GREEN,21)
		y += 43
	button("new",c.t("new"),311,y,338,42,RED,24)
	button("wall",c.t("wall")+"   ·   %d"%c.prizes.data.wallet,311,y+49,338,34,GREEN,21)
	var record_title = c.t("records")
	if c.records.totals.best: record_title += "   ·   $%d"%c.records.totals.best
	button("records",record_title,311,y+90,338,33,INK,19)
	button("training",c.t("training"),311,y+130,161,33)
	button("help",c.t("help"),488,y+130,161,33)
	button("settings",c.t("settings"),311,y+170,227,33)
	button("lang","DE / EN" if not c.lang else "EN / DE",555,y+170,94,33)
	box(872,503,76,26,INK,5)
	label(version_label,910,516,16,CREAM,BODY,68)

func bulb(x,y,i):
	circle(x,y+1,5,Color("681710"))
	circle(x,y,4,GOLD if (i+lamp_phase)%2 else CREAM)
	circle(x-1,y-1,1.6,Color.WHITE)

func venue_details():
	if s.tutorial: return
	venues.landscape(self,false)
	var venue = int(s.round)/4
	rect(0,0,960,540,[Color.TRANSPARENT,Color("18386a66"),Color("5c174c8c"),Color("00150677")][venue])
	for side in [-1,1]:
		var x = 480+side*392
		for y in range(92,408,32):
			match venue:
				1:
					for j in 2:
						var left = x+side*(10+j*8)
						rect(left,y,8,8,CREAM if (y/32+j)%2 else INK)
						rect(left,y+8,8,8,INK if (y/32+j)%2 else CREAM)
				2:
					bulb(x+side*13,y,(y/32)%2)
					star(x+side*13,y+15,5,GOLD)
				3:
					var center = Vector2(x+side*14,y+5)
					var tone = RED if (y/32)%2 else INK
					circle(center.x,center.y,10,CREAM)
					circle(center.x,center.y,8,tone)
					for j in 6:
						var dot = center+Vector2.from_angle(j*PI/3)*8
						circle(dot.x,dot.y,2,CREAM)
					star(center.x,center.y,5,GOLD)

func paint(controller):
	c = controller
	g = c.game
	s = g.s
	if c.victory_timer>0 and c.timer<=0:
		venues.victory(self,c.VICTORY_TIME-c.victory_timer)
		c.draw_texture(grain,Vector2.ZERO)
		c = null
		return
	for y in 4:
		for x in 10:
			patch(x*100,y*150,100,150,4,278,57,143)
	if not c.screen or c.screen=="shop": venue_details()
	if c.showing_unlock():
		unlock_panel()
		c.draw_texture(grain,Vector2.ZERO)
		c = null
		return
	if c.screen or (s.phase in ["won","lost"] and c.timer<=0):
		if c.screen=="market": alley.draw(self)
		elif c.screen=="boss_intro": venues.introduction(self)
		elif c.screen=="wall": c.wall.draw(self)
		elif c.screen=="home":
			home()
		elif c.screen in ["shop","swap","gear"]:
			storefront.paint(self)
		elif c.screen:
			overlay()
		else:
			results()
		c.draw_texture(grain,Vector2.ZERO)
		c = null
		return
	step_index = c.payout.index(c.timer-c.PUNCH_TIME)
	step = c.payout.steps[step_index] if step_index>=0 else null
	if step: step_phase = c.payout.phase(c.timer-c.PUNCH_TIME)
	striking = c.timer>0 and c.punch_age()<c.IMPACT_TIME
	# Show the cut board immediately. Carousel turns only after the payout.
	cards = g.board([0,0,-1]) if c.timer>c.PUNCH_TIME and g.boss()=="carousel" else g.board()
	preview = g.preview(c.selected)
	if g.blind():
		cards[2].fill("empty")
		preview = g.Rules.resolve(cards,c.selected,0,1,false)
		preview.legal = true
		preview.hits = [c.selected]
		preview.effects = {}
		preview.lines = []
	lesson = {}
	if s.tutorial and s.phase=="play" and s.score<s.goal and c.timer<=0 and c.spin<=0:
		lesson = g.practice_move(c.selected)
	# Scattered paper dots on the felt.
	for i in 12:
		var x = [28,915,51,892,38,920,20,932,49,903,34,922][i]
		var y = [132,156,165,189,244,213,273,320,350,349,371,385][i]
		circle(x+1,y+3,6+i%3,Color.BLACK)
		circle(x,y,6+i%3,PAPER[i%5])
	header()
	var keeping = s.phase == "keep" and c.timer <= 0
	shown = s.history[-1] if c.timer>0 else preview
	gear_hint = ""
	marked.clear()
	for line in shown.lines: marked[line.pos] = line
	# For unused spots, show the effect of choosing each as the next punch.
	# Actual chain positions above take priority over hypothetical hits.
	if s.gear and not keeping and c.timer<=0 and c.spin<=0 and not g.blind():
		for pos in 9:
			if marked.has(pos): continue
			var option = g.preview(pos)
			if option.legal: marked[pos] = option.lines[0]
	if not s.tutorial:
		storefront.equipment(self,shown,keeping)
		if s.get("powers",[]) and not keeping and not g.blind():
			button("skills",c.t("perk_menu"),886,88,67,29,GREEN,15)
			label("[T]",919,134,15,CREAM)
			if g.has(Skill.WARNING): label(c.t(g.venue_boss()).split(" · ")[0],917,158,13,GOLD,HEAD,76)
	for i in 3:
		var arrive = 1.0-clampf((c.deal_time-0.05*(2-i))/0.16,0,1)
		var lift = roundi(12*pow(1-arrive,2)-3*sin(PI*arrive))
		ticket(i,85+272*i,86-lift,keeping)
	if keeping:
		var choice = c.t("choice")
		if s.has("first_keep"): choice = c.t("second_keep")
		elif g.has(Skill.CARBON): choice = c.t("carbon_choice")
		if g.locked(): choice = c.t("curse_keep_one" if int(s.lock_until)-s.round==1 else "curse_keep")
		if g.has(Skill.PREVIEW): choice += "   ·   "+c.t("family")+"  "+c.t("families")[g.families(int(s.round)+1)[0]]
		label(gear_hint if gear_hint else choice,480,435,19,CREAM,BODY,910)
		var next = g.next_place(c)
		var goal = g.config.goals[s.round+1] if s.tutorial else g.goal_for(s.round+1)
		var gain = "+%d %s"%[s.get("last_reward",g.reward()),c.t("coins")]
		if g.market_reward(): gain += "   ·   "+c.t("market_included")
		if s.flags.get("gold_ticket",false): gain += "   ·   "+c.t("gold_included")
		if g.bank(): gain += "   "+c.t("bank")
		label("%s    ·    %s   %s   $%d"%[gain,c.t("next"),next,goal],480,469,21,GOLD,HEAD,900)
		button("lastbon",c.t("lastbon"),391,493,178,30)
		if not s.tutorial:
			label(c.t("one_stub") if s.get("earned",0)==1 else c.t("prize_count")%s.get("earned",0),207,508,18,GOLD,HEAD,284)
	else:
		footer()
	if s.has("review") and c.timer<=0: alley.review(self)
	if c.timer>0:
		c.targets.clear()
		if c.punch_age()<0.35: impact(c.punch_age()/0.35)
		if step: fx.fly(self)
		if c.timer<=c.PUNCH_TIME:
			var progress = 1.0-c.timer/c.PUNCH_TIME
			fx.after_hit(self,progress)
			deposit(progress)
	c.draw_texture(grain,Vector2.ZERO)
	c = null

func displayed_score():
	return roundi(lerpf(c.prior_score,s.score,smoothstep(0.40,0.76,1.0-c.timer/c.PUNCH_TIME))) if c.timer>0 else s.score

func header():
	# Small ticket emblem and sign-painted wordmark.
	if s.power>1:
		box(14,6,64,66,INK,9)
		box(17,9,58,60,GOLD,7)
		symbol("crown",46,29)
		label("×%d"%s.power,46,55,23,INK,HEAD,52)
	else:
		c.draw_set_transform(Vector2(46,38),-0.28)
		box(-29,-19,58,38,CREAM,3)
		c.draw_rect(Rect2(-23,-14,46,28),RED,false,1)
		for side in [-29,29]: circle(side,0,5,Color("063438"))
		star(0,0,14,INK)
	c.draw_set_transform(Vector2.ZERO)
	var wordmark = c.t("window_title").to_upper()
	var first = wordmark.trim_suffix(c.t("title"))
	var second = wordmark.substr(first.length())
	var size = 35
	while LOGO.get_string_size(first+second,0,-1,size).x>222:
		size -= 1
	var origin = Vector2(87,round(35+size*0.35))
	c.draw_string(LOGO,origin,first,0,-1,size,CREAM)
	origin.x += LOGO.get_string_size(first,0,-1,size).x
	c.draw_string(LOGO,origin,second,0,-1,size,Color("ff5036"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(85,66),Vector2(166,55),Vector2(315,54),Vector2(308,60),Vector2(169,60),Vector2(82,69)]),Color("f53721"))
	box(331,6,270,68,Color("080d11"),9)
	box(333,7,266,64,Color("b09061"),8)
	box(335,9,262,60,Color("292423"),6)
	for x in [344,588]:
		for y in [17,61]:
			circle(x,y,4,INK)
			circle(x,y,3,Color("dcb77e"))
			rect(x-2,y,4,1,INK)
	label(c.t("goal"),467,19,17,CREAM,BODY)
	for x in [366,519]: stripes(x,20,49,Color("bd9554"))
	rect(351,29,231,35,Color("0d0b0a"))
	label("/",467,46,24,CREAM)
	var score = displayed_score()
	for i in 2:
		var value = "$%03d" % (score if i==0 else s.goal)
		var w = 96.0/value.length()
		var digit_size = mini(29,floori(w*1.44))
		for j in value.length():
			var x = 355+i*125+j*w
			rect(x,30,w-1,31,Color("211e1e"))
			var ink = GOLD if i==0 and score>=s.goal else CREAM
			if i==0 and j and c.timer>0 and score>c.prior_score and score<s.score:
				var flip = absf(cos((c.timer*20-j*0.12)*PI))
				c.draw_set_transform(Vector2(x+w/2,45),0,Vector2(1,0.45+0.55*flip))
				label(value[j],0,0,digit_size,GOLD,HEAD,w-1)
				c.draw_set_transform(Vector2.ZERO)
			else: label(value[j],x+w/2,45,digit_size,ink,HEAD,w-1)
			rect(x,44,w-1,1,Color(0,0,0,0.52))
	var venue = c.t("training") if s.tutorial else c.t("venues")[int(s.round)/4]
	var progress = "%d/2"%g.number() if s.tutorial else "%02d"%g.number()
	if g.level(): venue += " · "+c.t("levels")[g.level()]
	label(venue+"  ·  "+c.t("round")+" "+progress,732,15,16,CREAM,BODY,232)
	var detail = c.t("tools")[s.tool] if not g.boss() else c.t(g.boss())
	if not g.boss() and s.tool and s.has("length"):
		var ready = s.flags.get("presses",0)>0
		detail += " · "+c.t(("charged" if s.tool==1 else "charged_star") if ready else "charging")
	if s.has("deal"): detail = c.t("trade_"+s.deal)[0]+"   ·   "+detail
	elif s.has("lock_until"): detail = c.t("trade_curse")[0]+"   ·   "+detail
	label(detail,732,32,14,GOLD,HEAD,230)
	rect(619,42,226,1,CREAM)
	for i in 2:
		var x = 630+118*i
		circle(x,60,12,Color("ee3825") if i==0 else GOLD)
		label(int(s.left) if i==0 else g.available(),x,60,17,CREAM if i==0 else INK)
		label(c.t("presses" if i==0 else "turns"),x+58,60,15,CREAM,HEAD,84)
	button("lang","DE / EN" if c.lang==0 else "EN / DE",864,11,79,24)
	button("help","?",864,46,22,23)
	button("menu",c.t("menu"),896,46,47,23,INK,15)

func hole(x,y,value,keeping,boosted):
	var center = Vector2(x,y)
	circle(x,y+1,25,Color("002427"))
	circle(x,y+3,22,Color("053438"))
	if value=="empty": return
	var progress = 1.0
	if value=="cut":
		if g.final_round(): return
		progress = 0.0
	elif keeping:
		progress = 1.0-c.gold_timer/c.GOLD_TIME
	var fill = smoothstep(0.1,0.72,progress)
	if fill<1:
		for j in 12:
			var a = TAU*j/12
			c.draw_arc(center,24,a,a+0.34,6,GOLD,3,true)
	if fill>0:
		circle(x,y,27*fill,GOLD)
		circle(x,y,25*fill,INK)
		circle(x,y,23*fill,GOLD)
		c.draw_arc(center,21*fill,PI,TAU,24,CREAM,2,true)
		var flash = sin(PI*smoothstep(0.45,1.0,progress))
		if flash>0:
			circle(x,y,23*fill,Color(1,1,0.86,flash*0.68))
			c.draw_arc(center,27+4*flash,0,TAU,40,CREAM,2*flash,true)
	var color = INK if fill>0.6 else GOLD
	label("×%d"%(g.Rules.BONUS_FACTOR+int(boosted)),x,y,roundi(21+6*fill),GREEN if boosted else color,HEAD,40)

func printed_amount(v,x,y,small=false):
	var size = 19 if small else 30
	var width = 33 if small else 46
	if v.begins_with("x"):
		label(v.replace("x","×"),x,y,size,INK,HEAD,width)
		return
	var base = int(v)
	var amount = g.Rules.printed_cash(base,s.gear)
	if amount==base:
		label("$%d"%base,x,y,size,INK,HEAD,width)
		return
	circle(x,y,17 if small else 24,GREEN)
	if not small:
		label("$%d"%base,x,y-11,14,CREAM)
		c.draw_line(Vector2(x-10,y-9),Vector2(x+10,y-13),GOLD,2,true)
	label("$%d"%amount,x,y if small else y+6,18 if small else 24,Color.WHITE,HEAD,29 if small else 39)

func field_mark(i,p,v,line):
	if line and line.marks.get(i)=="safety": return "OK"
	if line and line.void:
		if v=="void" and "ink" in s.gear and i==first_void(p,line): return "+$5"
		return ""
	if v=="die" and "loaded" in s.gear and c.timer<=0: return "1→4"
	if v=="crown" and "royal" in s.gear: return "×2"
	if i==0 and p in [0,2,6,8] and "corner" in s.gear: return "+$3"
	if i==0 and p==4 and "center" in s.gear and (not s.flags.has("center") or (line and "center" in shown.effects)): return "×2"
	if i==1 and p==c.selected and line and "clean" in s.gear:
		var n = 0
		for card in cards: n += int(g.Rules.printed(card[p]))
		return "+$%d"%(2*n)
	if i==2 and "fine" in s.gear:
		var count = 0
		for card in cards: count += int(str(card[p]).begins_with("x"))
		if count>=2: return "+$10"
	return ""

func first_void(p,line):
	for i in 3:
		if str(cards[i][p])=="void" and not line.marks.has(i): return i
	return -1

func mark_label(x,y,text):
	box(x-16,y-8,32,16,INK,4)
	box(x-15,y-7,30,14,GREEN,3)
	label(text,x,y,12,Color.WHITE,HEAD,28)

func special_title(id,i,x,y,keeping,values):
	var tint = [Color("194465"),Color("78410c"),Color("531e55")][id-g.SILVER]
	for j in 11:
		var left = x+16+20*j
		c.draw_line(Vector2(left,y+24),Vector2(left-9,y+44),Color(Color.WHITE,0.27),4,true)
	var note = c.t("special_short")[id-g.SILVER]
	if id==g.SILVER and g.boss()=="jam" and not keeping: note = c.t("silver_blocked")
	if id==g.CURSED and (not values.has("x5") or values.count("void")!=3):
		note = c.t("curse_left" if values.has("x5") else "curse_spent")%values.count("void")
	if id==g.GOLD:
		if not values.any(func(v): return str(v).is_valid_float()): note = c.t("gold_spent")
		if not keeping and s.flags.get("gold_ticket",false): note = c.t("gold_earned")
	box(x+16,y+47,214,18,tint,4)
	label(c.t("families")[id],x+123,y+34,25,tint,LOGO,156)
	label(note,x+123,y+56,13,Color.WHITE,HEAD,204)
	for dx in [31,215]:
		star(x+dx,y+35,10,tint)
		star(x+dx,y+35,5,CREAM)
	if not keeping and not c.timer: target("rare"+str(i),x+14,y+22,218,44)

func ticket(i,x,y,keeping):
	var id = int(s.ids[i])
	var color = Color("c2accf") if g.blind() and i==2 else PAPER[id]
	var chosen = (c.keyboard and c.ticket==i) or c.hover=="keep"+str(i)
	var values = g.carry(i) if keeping else cards[i]
	rect(x+3,y+6,246,325,Color(0,0,0,0.39))
	if chosen:
		c.draw_rect(Rect2(x-3,y-3,252,331),GOLD,false,3)
	rect(x,y,246,325,color)
	for side in [0,246]:
		for j in 24:
			circle(x+side,y+7+13.5*j,3,Color("042f31"))
		for h in [0,325]:
			circle(x+side,y+h,13,Color("042f31"))
	for j in 22:
		for h in [0,325]:
			circle(x+18+j*10,y+h,2,Color("042f31"))
	circle(x+123,y,12,Color("042f31"))
	c.draw_polyline(PackedVector2Array([Vector2(x+34 if keeping else x+63,y+304),Vector2(x+19,y+304),
		Vector2(x+11,y+296),Vector2(x+11,y+30),Vector2(x+19,y+22),Vector2(x+227,y+22),
		Vector2(x+235,y+30),Vector2(x+235,y+296),Vector2(x+227,y+304),Vector2(x+212 if keeping else x+183,y+304)]),INK,2)
	for j in 13:
		rect(x+159+j*5,y+8,1+j%3,8,INK)
	var serial = g.config.tickets[id][0] if s.tutorial else "%06d"%((int(s.seed)+g.number()*413+i*8351)%1000000)
	label("№ "+serial,x+61,y+12,13)
	if id>=g.SILVER and not (g.blind() and i==2):
		special_title(id,i,x,y,keeping,values)
	else:
		star(x+30,y+44,11)
		star(x+216,y+44,11)
		label("???" if g.blind() and i==2 else c.t("names" if s.tutorial else "families")[id],x+123,y+43,34,INK,LOGO,160)
		stripes(x+20,y+67,206,RED)
	# Fit the rotating grid between the nameplate and turn controls.
	var center = Vector2(x+122,y+174)
	var angle = -c.direction*PI/2*smoothstep(0.0,0.19,c.spin) if c.ticket==i else 0.0
	# The model already turned the right ticket. Show the punch at the old
	# position first, then catch up with the committed orientation.
	var carousel = i==2 and g.boss()=="carousel" and c.timer>0 and c.timer<=c.PUNCH_TIME
	if carousel: angle = -PI/2*smoothstep(0.05,0.53,c.timer/c.PUNCH_TIME)
	var extent = absf(cos(angle))+absf(sin(angle))
	var zoom = 95.0/(65*extent+30)
	c.draw_set_transform(center*(1-zoom),0,Vector2.ONE*zoom)
	for p in 9:
		var offset = Vector2(p%3-1,p/3-1).rotated(angle)*Vector2(68,65)
		var cx = center.x+offset.x
		var cy = center.y+offset.y
		var v = str(values[p])
		var key = "cell%d%d"%[i,p]
		if not keeping and c.spin<=0 and c.timer<=0:
			target(key,cx-31,cy-31,62,62)
		var hits = s.history[-1].hits if c.timer>0 else preview.hits
		var active = not carousel and not keeping and c.spin<=0 and (p==c.selected or p in hits)
		if active and p==c.selected:
			circle(cx,cy,32,Color("ffde00"))
			for dx in [-1,1]:
				for dy in [-1,1]:
					var corner = Vector2(cx+dx*30,cy+dy*30)
					c.draw_polyline(PackedVector2Array([corner-Vector2(dx*10,0),corner,corner-Vector2(0,dy*10)]),INK,3)
			circle(cx,cy,29,Color("fffbd9"))
			circle(cx,cy,28,INK)
		elif active:
			circle(cx,cy,32,INK)
			for quadrant in 4:
				var arc_start = quadrant*PI/2
				c.draw_arc(Vector2(cx,cy),28,arc_start+0.09,arc_start+PI/2-0.09,16,EXTRA_HIT,4,true)
		else:
			circle(cx,cy,28,INK)
		var line = marked.get(p) if not keeping and c.timer<=0 else null
		if g.blind() and i==2:
			circle(cx,cy,25,Color("35274d"))
			label("?",cx,cy,32,GOLD,LOGO)
			continue
		if v in ["bonus","aged","cut","empty"]:
			var fresh = c.timer>c.PUNCH_TIME and p in hits
			hole(cx,cy,"empty" if fresh else v,keeping,line and line.marks.get(i)=="window")
			if fresh and not striking and shown.rolls and str(c.before[i][p])=="die":
				die_at(i,p,cx,cy)
		else:
			circle(cx,cy,25,Color("fff7c7") if active or key==c.hover else CREAM)
			if v in ["star","die","bomb","crown"]:
				symbol(v,cx,cy)
			elif v=="x2" and "foil" in s.gear and g.Rules.adjacent(values,p):
				circle(cx,cy,24,GREEN)
				label("×4",cx,cy,29,CREAM)
			elif v=="x5" and id==g.CURSED:
				circle(cx,cy,24,Color("531e55"))
				c.draw_arc(Vector2(cx,cy),22,0,TAU,32,GOLD,2,true)
				label("×5",cx,cy,29,GOLD,LOGO,40)
			elif v=="void":
				label(c.t("void"),cx,cy,20,RED,HEAD,46)
			else:
				printed_amount(v,cx,cy)
		if not g.blind() and not keeping and s.gear and c.spin<=0 and c.timer<=0 and g.Rules.legal(cards,p):
			var mark = field_mark(i,p,v,line)
			if mark: mark_label(cx+16,cy+24,mark)
		if not g.blind() and not keeping and c.spin<=0 and c.timer==0 and not s.tutorial:
			var bank_corner = g.boss()=="house" and p in [0,2,6,8]
			if bank_corner:
				circle(cx-19,cy-18,11,INK)
				circle(cx-19,cy-18,9,RED)
				label("½",cx-19,cy-18,15,CREAM)
			var skill_x = cx+19 if bank_corner else cx-19
			if i==0 and g.has(Skill.TRACE) and s.get("trace",[]).has(p): circle(skill_x,cy-20,5,RED)
			if i==1 and (g.has(Skill.CASH_PAIR) or g.has(Skill.FINDER)):
				var money = cards.filter(func(card): return str(card[p]).is_valid_float()).size()
				var hole_match = money>0 and cards.any(func(card): return str(card[p]) in ["bonus","aged"])
				if (g.has(Skill.CASH_PAIR) and money>=2) or (g.has(Skill.FINDER) and hole_match):
					star(skill_x,cy-20,9,INK)
					star(skill_x,cy-20,7,GOLD)
		if step and p==step.pos and (not step.tickets or i in step.tickets or -1 in step.tickets):
			pulse_source(cx,cy)
		elif step and step.pos<9:
			circle(cx,cy,28,Color(0.02,0.09,0.13,0.26))
	c.draw_set_transform(Vector2.ZERO)
	if keeping:
		var first = s.get("first_keep",-1)==i
		var caption = c.t("kept_label" if first else "hold_extra" if s.has("first_keep") else "keep")
		if g.locked() and i!=0:
			box(x+42,y+276,162,34,INK,4)
			label(c.t("sealed"),x+123,y+293,19,CREAM)
			return
		button("keep"+str(i),caption,x+42,y+276,162,34,GREEN if first else RED,22)
		target("keep"+str(i),x,y,246,325)
	else:
		for side in [-1,1]:
			var cx = x+123+side*32
			var cy = y+294
			var key = ("left" if side<0 else "right")+str(i)
			var enabled = g.available()>0 or g.staged[i]!=0
			if enabled:
				target(key,cx-24,cy-23,48,47)
			circle(cx,cy+1,23,INK)
			var suggested = lesson.get("turn","")==key
			if suggested: circle(cx,cy,21,RED)
			circle(cx,cy,19 if suggested else 20,GOLD if suggested or c.hover==key else CREAM if enabled else color)
			var col = INK if enabled else Color(0,0,0,0.35)
			var arc = PackedVector2Array()
			for j in 32:
				var arc_angle = 0.14+j*4.62/31
				arc.append(Vector2(cx+cos(arc_angle)*side*11,cy+sin(arc_angle)*11))
			c.draw_polyline(arc,col,3.5,true)
			c.draw_colored_polygon(PackedVector2Array([Vector2(cx+side*9,cy-11),Vector2(cx-side,cy-17),Vector2(cx-side,cy-5)]),col)
			if g.boss()=="jam":
				c.draw_line(Vector2(cx-14,cy-14),Vector2(cx+14,cy+14),RED,5,true)
			star(x+123+side*87,cy-4,9)

# Animation reads the committed receipt. It never rolls the dice again.
func die_at(ticket_index,p,x,y):
	for roll in s.history[-1].rolls:
		if roll.pos!=p or roll.ticket!=ticket_index: continue
		var left = c.roll_time_left()
		if left>0:
			var phase = 1.0-left/c.ROLL_TIME
			var angle = TAU*1.5*(1.0-phase)*(1.0-phase)
			var tumble = 1.0-absf(sin(phase*PI*6))*0.34
			c.draw_set_transform(Vector2(x,y-4*sin(phase*PI)),angle,Vector2(tumble,1))
			box(-15,-15,30,30,RED,4)
			var face = [3,2,4,1,2,3][mini(5,int(phase*6))]
			if face%2: circle(0,0,3,CREAM)
			for side in [-1,1]:
				if face>1: circle(side*8,side*8,3,CREAM)
				if face>3: circle(side*8,-side*8,3,CREAM)
			c.draw_set_transform(Vector2.ZERO)
		else:
			var elapsed = c.PUNCH_TIME+c.payout.duration+c.REVEAL_TIME-c.timer
			var size = 1.0+0.1*sin(PI*minf(elapsed/0.18,1))
			c.draw_set_transform(Vector2(x,y),0,Vector2.ONE*size)
			box(-20,-16,40,34,INK,6)
			box(-20,-18,40,34,RED,6)
			label("×%d"%roll.factor,0,-1,23,CREAM,HEAD,37)
			c.draw_set_transform(Vector2.ZERO)
		return

func roll_text(roll):
	if roll.raw!=roll.factor: return "%d → ×%d"%[roll.raw,roll.factor]
	return "×%d"%roll.factor

func roll_banner():
	var r = s.history[-1]
	var rolling = c.roll_time_left()>0
	box(24,422,912,76,INK,9)
	box(27,425,906,70,CREAM,7)
	stripes(42,462,23,RED)
	stripes(895,462,23,RED)
	if rolling:
		label(c.t("rolling"),480,459,32,RED,LOGO)
	else:
		# Group dice by position, keeping chain payouts separate.
		var entries = []
		for line in r.lines:
			var factors = []
			for roll in r.rolls:
				if roll.pos==line.pos: factors.append(roll_text(roll))
			if not factors: continue
			var pos = "ABC"[int(line.pos)%3]+str(1+int(line.pos)/3)
			entries.append([pos,"  ·  ".join(factors),line])
		var width = 808.0/entries.size()
		for i in entries.size():
			var x = 76+width*(i+0.5)
			var e = entries[i]
			var line = e[2]
			var sum_text = "%s = $%d"%[line.formula,line.gross]
			if line.get("halved",r.tax): sum_text += " → "+c.t("net")+" $%d"%line.pay
			if i: rect(76+i*width,433,2,54,RED)
			var caption = c.t("die") if entries.size()==1 else e[0]
			label(caption+"   "+e[1],x,444,25,RED,HEAD,width-14)
			label(sum_text,x,475,23,INK,HEAD,width-14)
	rect(0,506,960,34,Color(0.01,0.09,0.1,0.67))
	label(c.t("roll_hint"),480,522,16,CREAM,BODY,920)

func symbol(v,x,y):
	match v:
		"star": star(x,y,21)
		"bomb":
			circle(x-2,y+4,15,INK)
			circle(x-7,y,4,CREAM)
			c.draw_line(Vector2(x+3,y-8),Vector2(x+8,y-15),INK,4)
			star(x+10,y-15,7)
		"die":
			rect(x-15,y-15,30,30,RED)
			for a in [-8,8]:
				for b in [-8,8]: circle(x+a,y+b,3,CREAM)
		"crown":
			c.draw_colored_polygon(PackedVector2Array([Vector2(x-18,y-11),Vector2(x-8,y-3),Vector2(x,y-17),Vector2(x+8,y-3),Vector2(x+18,y-11),Vector2(x+13,y+8),Vector2(x-13,y+8)]),RED)
			rect(x-13,y+10,26,4,RED)

func count_banner():
	var pulse = sin(PI*smoothstep(0.52,0.94,step_phase))
	var pos = "ABC"[int(step.pos)%3]+str(1+int(step.pos)/3) if step.pos!=9 else c.t("milled")
	box(21,423,918,77,INK,8)
	box(24,425,912,70,CREAM,6)
	box(32,432,184,56,RED,5)
	label(c.t(step.caption),124,449,21,CREAM,HEAD,171)
	label(pos+"    ·    %d / %d"%[step_index+1,c.payout.steps.size()],124,476,16,CREAM)
	label(step.expression+" =",372,459,30,INK,HEAD,282)
	var tint = RED if step.caption=="tax" else GREEN
	if pulse>0.01: box(526,431,162,57,Color(GOLD,pulse*0.38),5)
	label("$%d"%step.value,607,459,roundi(37+10*pulse),tint,LOGO,145)
	box(706,432,222,56,INK,5)
	label(c.t("total"),817,446,16,CREAM)
	label("$%d"%(step.subtotal+step.value),817,473,27,GOLD,HEAD,206)
	rect(0,506,960,34,Color(0.01,0.09,0.1,0.67))
	var names = fx.active_names(self)
	if names:
		label(names,346,522,16,GOLD,BODY,654)
	label(c.t("skip_count"),810 if names else 480,522,15,CREAM,BODY,267 if names else 910)

func pulse_source(x,y):
	var wave = sin(PI*step_phase)
	var center = Vector2(x,y)
	c.draw_arc(center,29,0,TAU,40,RED,8,true)
	c.draw_arc(center,29,0,TAU,40,GOLD,4,true)
	for j in 4:
		var ray = center+Vector2.from_angle(PI*(j*0.5+0.25))*(32+wave*6)
		star(ray.x,ray.y,5+wave*3,RED)
		star(ray.x,ray.y,3+wave*2,GOLD)

func celebrate(progress):
	if progress<0.54: return
	var t = (progress-0.54)/0.46
	for side in [-1,1]:
		for j in 24:
			var vx = 65+(j*67)%255
			var vy = 95+(j*83)%265
			var pos = Vector2(480+side*(105+vx*t),78-vy*t*0.58+192*t*t)
			c.draw_set_transform(pos,t*(8+j%8)*side)
			var fade = 1-smoothstep(0.74,1.0,t)
			rect(-3,-5,6,10,Color(PAPER[j%PAPER.size()].lerp(GOLD,0.25),fade))
	c.draw_set_transform(Vector2.ZERO)
	if progress<0.55 or displayed_score()<s.goal: return
	var w = 145*smoothstep(0.18,0.4,t)
	box(480-w,82,w*2,37,INK,5)
	if w>12: label(c.t("goal_hit"),480,100,25,GOLD,LOGO,w*2-16)

func deposit(progress):
	var r = s.history[-1]
	if not r.pay: return
	var t = smoothstep(0.22,0.68,progress)
	if t>0 and t<1:
		var pos = Vector2(344,458).lerp(Vector2(412,91),t)+Vector2(-95*sin(PI*t),0)
		for j in 5:
			circle(pos.x+j*3,pos.y+j*7,6-j,GOLD)
		box(pos.x-61,pos.y-20,122,40,INK,8)
		box(pos.x-58,pos.y-17,116,34,GOLD,6)
		label("+$%d"%r.pay,pos.x,pos.y,24,INK,HEAD,106)
	if c.prior_score<s.goal and s.score>=s.goal: celebrate(progress)

func punch_head(pos,progress):
	# Start at full compression and spring back off the cut edge.
	var contact = 1-smoothstep(0.06,0.5,progress)
	if contact<=0: return
	var radius = 29+7*(1-contact)
	var center = pos-Vector2(0,10*(1-contact))
	c.draw_arc(pos+Vector2(0,4),radius,0,TAU,44,Color(0,0,0,0.45*contact),10,true)
	c.draw_arc(center,radius,0,TAU,44,Color(INK,contact),10,true)
	c.draw_arc(center,radius,0,TAU,44,Color(Color.SILVER,contact),6,true)
	c.draw_arc(center,radius-1,PI,PI*1.75,24,Color(Color.WHITE,contact),3,true)
	c.draw_arc(center,radius+1,0,PI*0.75,24,Color(Color.DIM_GRAY,contact),3,true)

func paper_disc(pos,i,p,t):
	var v = str(c.before[i][p])
	if not g.Rules.printed(v): return
	var side = -1 if (i+p)%2 else 1
	var point = pos+Vector2(side*(13+(48+8*i)*t),-21+145*t*t-170*t)
	var size = 0.82*(1.0-smoothstep(0.04,0.96,t))
	if size<=0: return
	var tilt = 0.12+0.88*absf(cos(TAU*t))
	c.draw_set_transform(point,side*t*3.4,Vector2(size,size*tilt))
	circle(0,3,24,PAPER[int(s.ids[i])])
	circle(0,0,24,CREAM)
	if v=="void": label(c.t("void"),0,0,18,RED,HEAD,44)
	elif v in ["star","die","bomb","crown"]: symbol(v,0,0)
	else: printed_amount(v,0,0)
	c.draw_set_transform(Vector2.ZERO)

func impact(t):
	for i in 3:
		for p in shown.hits:
			if str(c.before[i][p]) in ["empty","cut"]: continue
			var pos = fx.origin(self,"",i,p)
			punch_head(pos,t)
			if p==s.last: paper_disc(pos,i,p,t)
			for j in 7:
				var a = j*2.4+p+i
				var ray = Vector2.from_angle(a)
				var dot = pos+ray*(30+(52+j*6)*t)+Vector2.DOWN*(105*t*t-40*t)
				c.draw_set_transform(dot,a+8*t)
				var radius = 5*(1-t)
				rect(-radius,-radius*0.6,2*radius,1.2*radius,PAPER[(j+i)%PAPER.size()])
			c.draw_set_transform(Vector2.ZERO)

func amount(lo,hi):
	return "$%d"%lo if lo==hi else "$%d–$%d"%[lo,hi]

func tip():
	if g.blind(): return c.t("blind_hint")
	var key = "cell%d%d"%[c.ticket,c.selected] if c.keyboard else c.hover
	if key.begins_with("rare") and int(s.ids[int(key.right(1))])>=g.SILVER:
		return c.t("special_long")[int(s.ids[int(key.right(1))])-g.SILVER]
	if key.begins_with("cell"):
		var v = str(cards[int(key[4])][int(key[5])])
		var i = int(key[4])
		var p = int(key[5])
		var special = marked[p].marks.get(i,"") if marked.has(p) else ""
		if v=="x2" and "foil" in s.gear and g.Rules.adjacent(cards[i],p): special = "foil"
		if v=="crown" and "royal" in s.gear: special = "royal"
		if v=="void" and not special and "ink" in s.gear: special = "ink"
		if v=="die":
			if g.has(Skill.PEEK) and not s.flags.get("presses",0):
				var peek = c.prizes.info(Skill.PEEK)
				return peek[c.lang]+"   ·   "+peek[2+c.lang]
			if "loaded" in s.gear: special = "loaded"
		if v=="crown" and "royal" in s.gear: special = "royal"
		if special: return g.kiosk.catalog[special][1+c.lang]+"   ·   "+g.kiosk.catalog[special][3+c.lang]
		if v=="cut" and g.final_round(): v = "empty"
		if v.begins_with("x"): v = "factor"
		elif v.is_valid_float():
			var amount = g.Rules.printed_cash(int(v),s.gear)
			if amount!=int(v): return c.t("tip_big")%[int(v),amount]
			v = "money"
		return c.t("tip_"+v)
	for part in ["left","right","receipt"]:
		if key.begins_with(part): return c.t("tip_"+part)
	return ""

func practice_hint():
	if not lesson or lesson.pay<=0: return c.t("hint")
	var spot = c.t("spots")[lesson.pos]
	if lesson.turn:
		var i = int(lesson.turn.right(1))
		var direction = c.t("rotate_left" if lesson.turn.begins_with("left") else "rotate_right")
		return c.t("practice_turn")%[c.t("names")[s.ids[i]],direction,spot,lesson.formula,lesson.pay]
	if lesson.pos!=c.selected:
		return c.t("practice_pick")%[spot,lesson.formula,lesson.pay]
	if s.score+lesson.pay>=s.goal:
		return c.t("practice_win")%[lesson.pay,s.score,s.score+lesson.pay,s.goal]
	if s.left==1: return c.t("practice_short")%[lesson.pay,s.goal-s.score]
	return c.t("practice_hit")%[lesson.pay,s.goal-s.score-lesson.pay]

func effect_names(r):
	var names = []
	for id in r.get("skills",[]): names.append(c.prizes.info(id)[c.lang])
	for id in r.get("effects",{}):
		names.append(g.kiosk.catalog[id][1+c.lang])
	return "   ·   ".join(names)

func footer():
	if step:
		count_banner()
		return
	if not striking and c.timer>c.PUNCH_TIME and shown.rolls:
		roll_banner()
		return
	var r = preview
	var last = c.timer>0 or (not r.legal and s.history and s.history[-1].round==g.number() and c.selected==s.last and g.available()==s.turns)
	if last: r = s.history[-1]
	if striking:
		r = c.punch_preview
		last = false
	rect(23,424,419,76,Color(0,0,0,0.5))
	rect(20,420,419,76,CREAM)
	for i in 2:
		for j in 2: rect(30+i*389+j*5,425,3,66,RED)
		for j in 7: circle(20+i*419,425+j*11,3,Color("042f31"))
	if g.blind() or (striking and not r):
		label(c.t("blind_receipt"),230,458,24,INK,HEAD,370)
	elif r.legal or last:
		target("lastbon" if last else "receipt",20,420,419,76)
		var formula = c.t("void")+(" + "+r.formula if r.pay else "") if r.void else r.formula
		if r.lines.size()>1:
			formula = "%d %s"%[r.lines.size(),c.t("fields")]
		var net = g.boss()=="tax" or r.gross_high!=r.high
		if net:
			formula = c.t("gross")+" "+amount(r.gross,r.gross_high)+" → "+c.t("net")
		label(formula+("" if net else " ="),155,450,28,RED if r.void and r.lines.size()==1 else INK,HEAD,209)
		var status = c.t("paid" if last else "preview")
		if r.get("refund",false): status = c.t("refund" if last else "refundnext")
		label(status+"   ·   "+c.t("receipt")+" [B]",155,481,14,RED,HEAD,214)
		var stamp = RED if r.pay==0 else GREEN
		c.draw_set_transform(Vector2(344,458),-0.05)
		c.draw_rect(Rect2(-69,-26,138,52),stamp,false,3)
		label(amount(r.pay,r.high),0,0,38,stamp,HEAD,122)
		c.draw_set_transform(Vector2.ZERO)
	else:
		label(c.t("spent"),229,458,27,RED)
	var down = roundi(8*(1-smoothstep(0.035,c.IMPACT_TIME,c.punch_age()))) if striking else 0
	patch(451,414+down,279,91,861,738,472,191)
	rect(572,431+down,141,48,Color("ac100c") if c.hover!="punch" else RED)
	label(c.t("punch"),641,455+down,35,CREAM,HEAD,137)
	if striking or preview.legal:
		target("punch",451,418,277,81)
	else:
		rect(451,414+down,279,91,Color(0,0.16,0.17,0.58))
	var hint = practice_hint() if s.tutorial else c.t("turnhint")
	if c.timer>0:
		if striking: patch(747,413,190,89,1344,745,315,176)
		hint = c.t("skip_count")
	elif s.score>=s.goal:
		button("collect",c.t("collect")+"  +%d"%g.reward(),749,434,188,47,GREEN,23)
		hint = c.t("last" if g.final_round() else "ready_bank" if g.bank() else "ready")
		if g.has(Skill.EARLY) and not s.get("early_paid",false) and not g.final_round(): hint = c.prizes.info(Skill.EARLY)[2+c.lang]
		if c.keyboard:
			hint += "   ·   "+c.t("skip")
	elif g.available()<s.turns:
		button("undo",c.t("undo")+"  (Esc)",755,434,170,47,INK,21)
	else:
		patch(747,413,190,89,1344,745,315,176)
	var coaching = lesson and (c.keyboard or c.hover==lesson.turn or c.hover.ends_with(str(c.selected)) and c.hover.begins_with("cell"))
	if not s.tutorial and s.score<s.goal and c.timer==0 and (preview.effects or preview.skills):
		hint = c.t("active_extras")+"   ·   "+effect_names(preview)
	if g.boss() in ["carousel","house"] and s.score<s.goal and c.timer==0 and c.spin==0:
		hint = c.t(g.boss()+"_hint")
	if tip() and not coaching and (s.score<s.goal or not c.keyboard): hint = tip()
	if c.timer==0:
		if s.score>=s.goal and g.market_reward():
			hint = c.t("market_bonus")
		elif s.score<s.goal and s.has("second_double") and s.turns>0:
			match int(s.flags.get("presses",0)):
				0: hint = c.t("double_plan")
				1: hint = c.t("double_ready" if g.available()<s.turns else "double_rotate")
		elif s.score<s.goal and s.round==s.get("lock_until",-1) and not tip():
			hint = c.t("curse_last")
	if not c.timer and not g.blind() and g.gold_hit(preview): hint = c.t("gold_ready")
	if gear_hint: hint = gear_hint
	rect(0,506,960,34,Color(0.01,0.09,0.1,0.67))
	label(hint,480,522,16,GOLD if s.score>=s.goal else CREAM,BODY,924)

func unlock_panel():
	var y = 270-42*(c.notices.size()-1)
	box(174,y-139,612,296+84*(c.notices.size()-1),INK,14)
	box(179,y-134,602,286+84*(c.notices.size()-1),GOLD,10)
	box(185,y-128,590,274+84*(c.notices.size()-1),CREAM,7)
	for side in [-1,1]: star(480+side*225,y-91,18)
	label(c.t("unlock").to_upper(),480,y-92,36,GREEN,LOGO,400)
	for i in c.notices:
		stripes(221,y-61,518,RED)
		label(c.t("tools")[i],480,y-33,29,RED,LOGO)
		var reason = c.t("office_earned") if i==1 else c.t("star_earned")%s.history[-1].hits.size()
		label(reason,480,y+1,19,INK,BODY,550)
		y += 84
	label(c.t("tool_available"),480,y-32,17,GREEN,BODY,550)
	button("dismiss_unlock",c.t("proceed")+"  [Enter]",360,y-6,240,46,GREEN,21)

func panel():
	burst()
	box(135,63,696,432,Color(0,0,0,0.38),10)
	rect(135,55,690,430,CREAM)
	c.draw_rect(Rect2(146,66,668,408),RED,false,2)
	c.draw_rect(Rect2(150,70,660,400),RED,false,1)
	for x in [167,793]:
		for y in [86,454]: star(x,y,8)
	for x in range(180,788,10):
		rect(x,129,5,1,Color("a26f53"))
	for i in 21:
		for x in [135,825]:
			circle(x,70+i*20,5,Color("053234"))

func welcome():
	label(c.t("welcome"),462,99,32,RED,LOGO,480)
	label(c.t("intro_spot"),480,154,18,INK,BODY,598)
	# Show the actual opening punch, including the gold hole on the first ticket.
	var example = demo.preview(2)
	for i in 3:
		var x = 294+i*132
		box(x-55,181,110,100,INK,6)
		box(x-53,183,106,96,PAPER[i],5)
		for side in [-55,55]:
			for j in 7: circle(x+side,191+j*13,3,CREAM)
		for pos in 9:
			var cx = x+(pos%3-1)*32
			var cy = 231+(pos/3-1)*29
			if pos==2:
				circle(cx,cy,16,RED)
				circle(cx,cy,14,GOLD if i==0 else CREAM)
				var v = str(demo.s.board[i][pos])
				var text = "×%d"%g.Rules.BONUS_FACTOR if v=="bonus" else v.replace("x","×") if v.begins_with("x") else "$%d"%int(v)
				label(text,cx,cy,15,INK,HEAD,25)
			else:
				circle(cx,cy,10,INK)
				circle(cx,cy,8,CREAM)
	label("=",646,232,32)
	label("$%d"%example.pay,712,230,42,GREEN,LOGO)
	label(example.formula+" = $%d"%example.pay,480,302,24,GREEN,HEAD,570)
	label(c.t("intro_goal"),480,337,17,INK,BODY,595)
	label(c.t("intro_cash"),480,360,17,INK,BODY,595)
	button("training",c.t("intro_play"),223,389,267,44,RED,23)
	label(c.t("intro_length"),356,452,14,GREEN,BODY)
	button("menu",c.t("intro_skip"),513,389,224,44,INK,21)
	button("lang","DE / EN" if not c.lang else "EN / DE",704,86,76,27)

func skill_panel():
	label(c.t("perk_title"),480,99,32,RED,LOGO,440)
	var point = "ABC"[c.selected%3]+str(1+c.selected/3)
	var title = c.t("choose_skill")%[c.ticket+1,point]
	label("%s    ·    %d %s    ·    %d %s"%[title,s.coins,c.t("coins"),s.scraps,c.t("scraps")],480,150,18,INK,HEAD,590)
	var choices = []
	for id in [Skill.REROLL,Skill.PATCH,Skill.SALE,Skill.BUY_TURN,Skill.OVERPRINT]:
		if g.has(id): choices.append(id)
	var index = 0
	for id in choices:
		var y = 179+index*42
		var name = c.prizes.info(id)[c.lang]
		button("skill_"+str(id),name,177,y,208,31,RED if c.skill_choice==id else INK,17)
		index += 1
	if not choices: label(c.t("no_skill"),279,218,17,INK,BODY,212)
	var choice = c.skill_choice
	if choice in choices:
		var info = c.prizes.info(choice)
		label(info[c.lang],599,195,24,RED,LOGO,338)
		c.wall.skill_text(self,info[2+c.lang],599,252,339)
		var reason = g.skill_blocker(choice,c.ticket,c.selected)
		if reason.is_empty():
			var before = g.preview(c.selected)
			var prior = g.s
			g.s = prior.duplicate(true)
			g.skill(choice,c.ticket,c.selected)
			var after = g.preview(c.selected)
			g.s = prior
			if choice!=Skill.REROLL:
				label(amount(before.pay,before.high)+"   →   "+amount(after.pay,after.high),599,317,21,GREEN,HEAD,338)
			button("use_skill",c.t("skill_confirm"),492,345,214,36,GREEN,20)
		else:
			label(c.t(reason),599,330,19,RED,HEAD,337)
	else:
		var names = []
		for id in s.powers: names.append(c.prizes.info(id)[c.lang])
		c.wall.skill_text(self," · ".join(names),594,279,364,13)
	var note = ""
	if g.has(Skill.WARNING): note = c.t(g.venue_boss())
	if g.has(Skill.WINDOW) and not g.final_round():
		var offers = []
		for key in g.peek_shop(): offers.append(g.kiosk.catalog[key][1+c.lang])
		note += "   ·   "+c.t("shop_peek")+"   "+" / ".join(offers)
	label(note.trim_prefix("   ·   "),480,407,16,GREEN,HEAD,604)
	button("back",c.t("back"),382,428,196,32,INK,18)

func records_panel():
	var totals = c.records.totals
	label(c.t("records").to_upper(),480,100,32,RED,LOGO,500)
	var keys = ["best","round_pay","chain","runs","wins","losses","clears","bosses","exact","tickets","punches","income"]
	for i in keys.size():
		var key = keys[i]
		var value = ("$" if key in ["best","round_pay","income"] else "")+str(totals[key])
		var x = 275+205*(i%3)
		var y = 170+66*(i/3)
		var paper = GREEN if i<3 else Color("f4d7a1")
		box(x-97,y-30,194,59,paper,4)
		label(c.t("metrics")[i],x,y-15,16,CREAM if i<3 else INK,BODY,182)
		label(value,x,y+10,27,GOLD if i<3 else GREEN,HEAD,182)
	label(c.t("record_tip"),480,405,15,INK,BODY,601)
	button("back",c.t("back"),380,425,200,34,RED)
	button("lang","DE" if c.lang else "EN",717,83,55,28)

func tool_pattern(x,y,tool,press):
	var extra = press>0 and tool!=0
	for p in 9:
		var px = x+(p%3-1)*18
		var py = y+(p/3-1)*18
		var hit = p==4 or (extra and (p==5 if tool==1 else p%2==0))
		if hit:
			circle(px,py+1,8,CREAM)
			circle(px,py,8,INK)
			circle(px,py,5,RED if p==4 else Color("f47823"))
		else:
			circle(px,py,7,Color(INK,0.17))
			circle(px,py+1,5,Color(CREAM,0.8))

func tool_card(i,x):
	var available = c.unlocked[i]
	var key = "tool"+str(i)
	var paper = [Color("ffda86"),Color("ade1cb"),Color("ffab91")][i] if available else Color("d8cebb")
	var y = 151
	var left = x-132
	var ink = INK if available else Color("48423c")
	box(left+3,y+5,264,318,Color(0,0,0,0.42),9)
	box(left,y,264,318,paper,8)
	c.draw_rect(Rect2(left+8,y+8,248,302),ink,false,1)
	for side in [-1,1]:
		for j in 16:
			circle(x+side*132,y+10+j*20,3,Color("053234"))
		circle(x+side*132,y+194,10,Color("053234"))
		star(x+side*105,y+30,9,RED if available else ink)
	label(c.t("tools")[i],x,y+29,30,ink,LOGO,180)
	var turns = g.campaign.turns[i]
	var presses = int(g.campaign.presses[i])
	var turn_text = c.t("tool_turn") if turns==1 else "%d "%turns+c.t("turns")
	label("%d %s   ·   %s"%[presses,c.t("presses"),turn_text],x,y+57,16,ink,BODY,229)
	stripes(left+20,y+75,224,ink)
	for j in presses:
		var px = x+(j-(presses-1)*0.5)*(74 if presses==3 else 112)
		label(c.t("punch_number")%(j+1),px,y+94,14,ink,HEAD,72)
		tool_pattern(px,y+132,i,j)
	if i==0:
		label(c.t("toolinfo")[0],x,y+175,16,ink,BODY,228)
	else:
		label(c.t("target_only"),x-56,y+175,15,ink,BODY,106)
		label(c.t("toolinfo")[i],x+56,y+175,15,ink,BODY,111)
	for j in 24: rect(left+15+j*10,y+194,5,1,ink)
	var status = c.t("unlock" if available else "unlock_goal")
	if i==0: status = c.t("starter_tool")
	label(status.to_upper(),x,y+212,15,GREEN if available else RED,HEAD,218)
	var hint = c.t("tool_earned" if available else "locks")[i]
	if i==2 and not available and c.unlocked[1]: hint = c.t("star_goal")
	var lines = hint.split("\n")
	for j in lines.size():
		label(lines[j],x,y+234+j*17,14,ink,BODY,232)
	if available:
		button(key,c.t("start"),x-98,y+270,196,32,RED,20)
	else:
		box(x-98,y+270,196,32,Color("b9ac96"),5)
		c.draw_arc(Vector2(x-53,y+284),5,PI,TAU,16,ink,3,true)
		box(x-60,y+284,14,10,ink,2)
		label(c.t("tool_locked"),x+11,y+286,17,ink)

func tool_selection():
	for side in [-1,1]:
		for j in 5:
			star(480+side*450,90+j*92,5 if j%2 else 8,GOLD if j%2 else CREAM)
	label(c.t("choose_run"),480,33,35,CREAM,LOGO,595)
	for side in [-1,1]:
		star(480+side*307,34,11,GOLD)
	for level in 3:
		var x = 64+284*level
		var title = c.t("levels")[level]
		if level<=c.records.totals.difficulty:
			button("level"+str(level),title,x,65,264,42,GREEN if level==c.difficulty else INK,22)
		else:
			box(x,65,264,42,Color("132c32"),6)
			label(title,x+132,77,18,CREAM)
			label(c.t("level_lock")%c.t("levels")[level-1],x+132,96,14,Color("dcc5a4"),BODY,242)
	box(153,114,654,30,Color("062e31"),6)
	label(c.t("level_help")[c.difficulty],480,129,17,GOLD,BODY,630)
	for i in 3: tool_card(i,196+284*i)
	if c.running:
		box(270,488,626,35,INK,5)
		label(c.t("overwrite"),583,505,16,CREAM,BODY,601)
	button("menu",c.t("back"),64 if c.running else 389,489,182,32)
	button("lang","EN" if c.lang==0 else "DE",843,20,53,27)

func overlay():
	c.targets.clear()
	if c.screen=="tools":
		tool_selection()
		return
	panel()
	match c.screen:
		"records": records_panel()
		"welcome": welcome()
		"skills": skill_panel()
		"confirm":
			label(c.t("new") if c.pending!="training" else c.t("training"),480,154,38,RED,LOGO)
			label(c.t("overwrite"),480,230,22,INK,BODY,610)
			button("back",c.t("back"),226,321,238,54)
			button("confirm",c.t("start"),496,321,238,54,RED)
		"settings":
			label(c.t("settings"),480,100,35,RED,LOGO)
			for i in 4:
				var key = ["lang","music","volume","motion"][i]
				var value = [["Deutsch","English"][c.lang],"%d %%"%c.music_volume,"%d %%"%c.volume,c.t("on" if c.motion else "off")][i]
				label(c.t("language" if i==0 else key),349,165+i*49,23)
				button(key,value,503,147+i*49,192,36,INK,22)
			button("reset_intro",c.t("reset_intro"),213,353,254,38,GREEN,19)
			button("reset_all",c.t("reset_all"),493,353,254,38,RED,19)
			button("back",c.t("back"),380,414,200,36,INK,21)
		"reset":
			label(c.t("reset_title"),480,101,32,RED,LOGO,580)
			for i in 3:
				label(c.t("reset_details")[i],480,175+32*i,19,INK,BODY,594)
			stripes(253,271,454,RED)
			label(c.t("reset_warning"),480,304,21,RED,HEAD,585)
			if c.reset_failed: label(c.t("reset_failed"),480,340,16,RED,BODY,588)
			button("cancel_reset",c.t("cancel_reset"),207,402,250,44,INK,21)
			button("confirm_reset",c.t("reset_all"),503,402,250,44,RED,20)
		"help":
			label(version_label,735,435,16,INK,BODY,100)
			label(c.t("help"),480,100,32,RED,LOGO)
			for i in 9:
				var y = 153+i*28
				if i in [0,3,6]: star(189,y,8)
				label(c.t("pro_reward") if i==6 and g.level()==2 else c.t("rules")[i],484,y,17,RED if i>=7 else INK,BODY,546)
			button("back",c.t("back"),380,415,200,40,RED,24)
		"receipt":
			var r = c.receipt
			var tax = r.get("tax",g.boss()=="tax")
			var title = c.t("receipt")+"   ·   "+c.t("preview")
			if c.reviewing:
				title = "%s %d/%d    ·    %s %02d"%[c.t("receipt"),c.history_index+1,s.history.size(),c.t("round"),r.round]
			label(title,480,100,28,RED,LOGO)
			for i in r.lines.size():
				var line = r.lines[i]
				var y = 141+i*22
				if i%2==0: rect(175,y-11,610,23,Color(0.45,0.18,0.03,0.06))
				var pos = "ABC"[int(line.pos)%3]+str(1+int(line.pos)/3) if line.pos!=9 else c.t("milled")
				label(pos,194,y,17,RED,HEAD,50)
				var formula = line.formula
				if line.void: formula = c.t("void")+(" + "+formula if line.gross else "")
				label(formula,359,y,18,INK,HEAD,258)
				if line.get("halved",tax): label(amount(line.gross,line.gross_high)+" × ½",566,y,16,RED,HEAD,127)
				label(amount(line.pay,line.high),711,y,19,GREEN,HEAD,136)
			var names = effect_names(r)
			if names:
				label(names,480,345,14,GREEN,HEAD,602)
			var note = ""
			if r.get("rolls",[]):
				note = c.t("roll_key")
				for roll in r.rolls:
					if roll.raw!=roll.factor:
						note += "   ·   "+g.kiosk.catalog.loaded[1+c.lang]+"  "+roll_text(roll)
						break
			if r.get("refund",false): note += "   "+c.t("refund" if c.reviewing else "refundnext")
			if note: label(note,480,359,14,RED,HEAD,600)
			rect(177,371,606,2,RED)
			var total = c.t("net")+"  "+amount(r.pay,r.high)
			if tax or r.gross!=r.pay: total = c.t("gross")+"  "+amount(r.gross,r.gross_high)+"    ·    "+total
			label(total,480,391,22,GREEN,HEAD,600)
			button("back",c.t("back"),380,418,200,36,RED)
			if c.reviewing and c.history_index>0: button("older","<",304,418,54,36)
			if c.reviewing and c.history_index<s.history.size()-1: button("newer",">",602,418,54,36)
	if c.screen not in ["settings","welcome","reset"]: button("lang","EN" if c.lang==0 else "DE",727,86,49,27)

func practice_complete():
	label(c.t("practice_done"),480,99,34,GREEN,LOGO,468)
	label(c.t("practice_success"),480,160,21,INK,BODY,590)
	var scores = [int(g.config.start),0]
	for entry in s.history:
		scores[int(entry.round)-1] += int(entry.pay)
	for i in 2:
		var x = 348+264*i
		box(x-118,192,236,103,INK,5)
		box(x-116,194,232,99,PAPER[i],4)
		for side in [-118,118]:
			for j in 7: circle(x+side,201+14*j,4,CREAM)
		label("%s %d"%[c.t("round").to_upper(),i+1],x+26,218,18)
		stripes(x-42,235,136,RED)
		label("$%d / $%d"%[scores[i],g.config.goals[i]],x+26,260,26,INK,HEAD,144)
		circle(x-75,243,25,INK)
		circle(x-75,243,22,GREEN)
		c.draw_polyline(PackedVector2Array([Vector2(x-87,243),Vector2(x-78,252),Vector2(x-62,233)]),CREAM,5,true)
	star(480,322,10)
	stripes(374,323,83,RED)
	stripes(503,323,83,RED)
	label(c.t("practice_next"),480,362,18,INK,BODY,595)
	button("menu",c.t("practice_menu"),318,395,324,50,RED,24)
	button("lang","EN" if c.lang==0 else "DE",727,86,49,27)

func results():
	c.targets.clear()
	panel()
	if s.tutorial and s.phase=="won":
		practice_complete()
		return
	label(c.t("win" if s.phase=="won" else "loss"),480,100,36,GREEN if s.phase=="won" else RED,LOGO)
	var result_level = "" if s.tutorial else c.t("levels")[g.level()]+"   ·   "
	label(result_level+"%s %02d    ·    $%d / $%d"%[c.t("round"),g.number(),s.score,s.goal],480,155,24,INK,HEAD,570)
	if s.phase=="lost": label(c.t("short")%(s.goal-s.score),480,193,21,RED)
	elif s.has("new_level"): label(c.t("level_won")%c.t("levels")[s.new_level],480,193,22,GREEN)
	if not s.tutorial:
		var clears = s.round+int(s.phase=="won")
		var total = int(s.get("earned",0))
		var count = roundi(total*(1-pow(c.award_time/0.9,2)))
		var note = "%s +%d   ·   %s +%d"%[c.t("clears"),clears,c.t("bosses"),(2+g.level())*int(clears/4)]
		if s.get("best_receipt",false): note += "   ★   "+c.t("new_receipt")%c.records.totals.best
		if s.get("consolation",0): note += "   ·   "+c.t("firstloss")+" +1"
		label(note,480,232,18,INK,BODY,575)
		box(249,256,462,60,GREEN,6)
		label("+%d  "%count+c.t("stubs_one" if count==1 else "stubs")+"    ·    "+c.t("total")+" %d"%(c.prizes.data.wallet-total+count),480,285,25,GOLD,HEAD,440)
		button("wall",c.t("wall"),194,338,191,38,GREEN,18)
		button("records",c.t("records"),396,338,176,38,INK,18)
	button("lastbon",c.t("lastbon"),583 if not s.tutorial else 388,338,184,38,INK,18)
	button("retry",c.t("retry"),227,400,235,43,RED,24)
	button("menu",c.t("again"),498,400,235,43,INK,24)
	button("lang","EN" if c.lang==0 else "DE",727,86,49,27)
