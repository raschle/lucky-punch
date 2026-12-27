extends RefCounted

const ART = preload("res://mockups/prize-wall.png")
# Circular crops from the supplied concept art, in the mockup's 860px coordinate space.
const ICONS = [Vector2(338,66),Vector2(566,219),Vector2(131,334),Vector2(236,411),Vector2(429,407),Vector2(164,110),Vector2(98,219),Vector2(535,333)]
const COLORS = ["f58b67","ffce58","94d7be","fa9771","b1d5ff","ffce58","e6b2ee","a3e3c4"]
const VIEW = Rect2(0,43,606,447)
const CENTER = Vector2(303,266)
const HUB_RADIUS = 26
const BADGE_RADIUS = 23
const NODE_RADIUS = 14
const LOCKED = Color("89ada8")
const OWNED = Color("60dbb3")
const LABELS = [Vector2(390,75),Vector2(506,67),Vector2(554,321),Vector2(506,465),
	Vector2(379,457),Vector2(101,465),Vector2(77,321),Vector2(103,67)]
const DISTANCES = [
	[57,100,142,142,191], # vertical
	[63,120,180,180,252], # diagonal
	[69,130,191,191,257], # horizontal
]
var zoom := 1.0
var offset := Vector2.ZERO
var dragging := false
var drag_from := Vector2.ZERO
var dragged := false
var b
var c
var pr

func move_zoom(change,anchor=CENTER):
	var new_zoom = clampf(zoom+change,1.0,1.8)
	offset = anchor-CENTER-(anchor-CENTER-offset)*new_zoom/zoom
	zoom = new_zoom
	if is_equal_approx(zoom,1.0): offset = Vector2.ZERO
	clamp_pan()

func clamp_pan():
	var limit = VIEW.size*0.5*(zoom-1.0)
	offset = offset.clamp(-limit,limit)

func input_event(controller,event):
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT and not event.pressed and dragging:
			dragging = false
			if not dragged: controller.action(controller.hit(event.position))
			return true
		if not VIEW.has_point(event.position): return false
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			move_zoom(0.15 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -0.15,event.position)
			controller.queue_redraw()
			return true
		if event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			dragging = true
			dragged = false
			drag_from = event.position
			return true
	if event is InputEventMouseMotion and dragging:
		if drag_from.distance_to(event.position)>4: dragged = true
		if dragged:
			offset += event.relative
			clamp_pan()
			controller.queue_redraw()
		return true
	return false

# Stretch each spoke along its axis while keeping the forks evenly spaced.
func point(id):
	var branch = id/5
	var index = id%5
	var direction = Vector2.from_angle(-PI/2+branch*PI/4)
	var distances = DISTANCES[1 if branch%2 else branch%4]
	if branch%2:
		direction = Vector2(direction.x*1.3,direction.y).normalized()
	var spread = 23 if branch%4==2 else 30
	var split = [0,0,spread,-spread,0][index]
	return CENTER+offset+(direction*distances[index]+direction.orthogonal()*split)*zoom

func focus(id):
	var pos = point(id)
	var bounds = VIEW.grow(-BADGE_RADIUS*zoom-7)
	offset += pos.clamp(bounds.position,bounds.end)-pos
	clamp_pan()

func medal(at,src,r,source_radius):
	var pts = PackedVector2Array()
	var uv = PackedVector2Array()
	for i in 48:
		var d = Vector2.from_angle(TAU*i/48)
		pts.append(at+d*r)
		uv.append((src+d*source_radius)/Vector2(860,484))
	c.draw_polygon(pts,PackedColorArray([Color.WHITE]),uv,ART)

func link(from,to,on_path,owned):
	var color = b.GOLD if on_path else OWNED if owned else LOCKED
	var width = 6 if on_path else 4
	c.draw_line(from,to,b.INK,(width+5)*zoom,true)
	c.draw_line(from,to,color,width*zoom,true)

func node(id,route):
	var pos = point(id)
	var major = id%5==4
	var r = (BADGE_RADIUS if major else NODE_RADIUS)*zoom
	var bought = id in pr.data.owned
	var ready = pr.ready(id)
	var selected = pr.selected==id
	var key = "node"+str(id)
	var rim = OWNED if bought else Color(COLORS[id/5]) if ready else LOCKED
	if selected or c.hover==key:
		b.circle(pos.x,pos.y,r+6,b.INK)
		b.circle(pos.x,pos.y,r+5,b.GOLD if selected else b.CREAM)
	b.circle(pos.x,pos.y,r+2,b.INK)
	b.circle(pos.x,pos.y,r,b.GOLD if id in route else rim)
	if major:
		medal(pos,ICONS[id/5],r-2,45)
		if id in pr.data.badges:
			var pin = pos+Vector2(0.65,0.59)*r
			b.circle(pin.x,pin.y,9*zoom,b.INK)
			b.star(pin.x,pin.y,8*zoom,b.GOLD)
	else:
		b.circle(pos.x,pos.y,r-2.5*zoom,b.GREEN if bought else b.CREAM if ready else b.INK)
		if bought and id%5 in [2,3] and id not in pr.data.forks:
			b.circle(pos.x,pos.y,r-3*zoom,b.INK)
			b.circle(pos.x,pos.y,4*zoom,b.CREAM)
		elif bought:
			c.draw_polyline(PackedVector2Array([pos+Vector2(-6,0)*zoom,pos+Vector2(-2,5)*zoom,pos+Vector2(7,-5)*zoom]),b.CREAM,3*zoom,true)
		else:
			b.label(str(pr.price(id)),pos.x,pos.y,roundi(17*zoom),b.INK if ready else b.CREAM)
	var hit = Rect2(pos-Vector2.ONE*r,Vector2.ONE*2*r).intersection(VIEW)
	if hit.has_area(): b.target(key,hit.position.x,hit.position.y,hit.size.x,hit.size.y)

func skill_text(booth,text,x,y,width,size=16):
	b = booth
	paragraph(text,y,size,width,b.INK,x)
	b = null

func paragraph(text,y,size,width,color,x=777):
	var line = ""
	var lines = []
	for word in text.split(" "):
		if line and b.BODY.get_string_size(line+" "+word,0,-1,size).x>width:
			lines.append(line)
			line = ""
		line += (" " if line else "")+word
	lines.append(line)
	for i in lines.size():
		b.label(lines[i],x,y+(i-(lines.size()-1)*0.5)*(size+2),size,color,b.BODY,width)

func detail():
	var id = pr.selected
	var owned = id in pr.data.owned
	var item = pr.info(id)
	var cost = pr.price(id)
	var major = id%5==4
	var fork = id%5 in [2,3]
	var slot = id in pr.data.badges or id in pr.data.forks
	var color = Color(COLORS[id/5])
	b.box(618,58,322,419,Color("001e20"),8)
	b.rect(615,52,324,419,b.CREAM)
	for j in 25:
		for x in [615,939]: b.circle(x,61+j*16.7,4,Color("042f31"))
	c.draw_rect(Rect2(626,62,302,398),b.RED,false,2)
	b.rect(629,65,296,32,color)
	b.label(pr.branches[id/5][c.lang].to_upper(),777,80,18,b.INK,b.HEAD,278)
	b.label(item[c.lang],777,122,29,b.RED,b.LOGO,280)
	medal(Vector2(777,181),ICONS[id/5],37,45)
	b.label(c.t("badge" if major else "fork" if fork else "passive"),777,234,16,b.GREEN)
	paragraph(item[2+c.lang],279,15,278,b.INK)
	b.stripes(641,324,272,b.RED)
	var hint = c.t("fork_rule" if fork else "next_run")
	if major and not owned: hint = c.t("badge_rule")
	if not owned and not pr.ready(id):
		var req = []
		for n in pr.requirements(id): req.append(pr.info(n)[c.lang])
		paragraph(c.t("need")+" · "+c.t("either").join(req),351,14,273,b.RED)
		b.label(c.t("allcost")%pr.route_cost(id),777,393,18,b.INK,b.HEAD,276)
		b.label(c.t("node_price")%cost,777,414,14,b.GREEN,b.BODY,276)
	elif owned:
		b.label(c.t("equipped" if slot else "owned"),777,351,18,b.GREEN)
		if fork and not slot: b.button("equip",c.t("wear"),650,378,254,39,b.GREEN,21)
		elif major and (slot or pr.data.badges.size()<2):
			b.button("equip",c.t("unwear" if slot else "wear"),650,378,254,39,b.GREEN,21)
		elif major: b.label(c.t("fullslots"),777,397,16,b.RED,b.BODY,272)
		else: b.star(777,396,16,b.RED)
	elif pr.can_buy(id):
		b.label(c.t("afterprice")%(pr.data.wallet-cost),777,351,16,b.GREEN,b.BODY,275)
		b.button("unlock_node",c.t("unlockprice")+"  ·  "+str(cost),650,378,254,39,b.RED,21)
	else:
		b.label(c.t("missing")%(cost-pr.data.wallet),777,351,18,b.RED,b.BODY,272)
		paragraph(c.t("tree_guide"),395,15,265,b.INK)
	b.label(hint,777,440,14,b.GREEN,b.BODY,275)

func draw(booth):
	b = booth
	c = b.c
	pr = c.prizes
	c.draw_rect(VIEW,Color("04212780"))
	var hub = CENTER+offset
	var route = pr.path(pr.selected)
	# Either fork unlocks the badge. Show both until one has been bought.
	if pr.selected%5==4 and not pr.ready(pr.selected):
		route.append(pr.selected-1)
	for id in 40:
		var needs = pr.requirements(id)
		if not needs: link(hub,point(id),id in route,id in pr.data.owned)
		for prev in needs:
			link(point(prev),point(id),id in route and prev in route,id in pr.data.owned and prev in pr.data.owned)
	for id in 40: node(id,route)
	b.circle(hub.x,hub.y,(HUB_RADIUS+2)*zoom,b.INK)
	b.circle(hub.x,hub.y,HUB_RADIUS*zoom,b.GOLD)
	medal(hub,Vector2(336,244),(HUB_RADIUS-2)*zoom,69)
	if is_equal_approx(zoom,1.0):
		for i in 8:
			var pos = LABELS[i]
			var title = pr.branches[i][c.lang]
			var w = clampf(b.HEAD.get_string_size(title,0,-1,16).x+18,74,158)
			var active = i==pr.selected/5
			b.box(pos.x-w/2,pos.y-12,w,24,b.GOLD if active else b.INK,5)
			b.label(title,pos.x,pos.y,16,b.INK if active else Color(COLORS[i]),b.HEAD,w-10)
			b.target("node"+str(i*5+4)+"_name",pos.x-w/2,pos.y-12,w,24)
	b.rect(606,43,354,447,Color("042f31"))
	b.rect(0,0,960,43,b.INK)
	b.rect(0,490,960,50,b.INK)
	b.label(c.t("wall").to_upper(),138,20,29,b.CREAM,b.LOGO,252)
	b.label("%d / 40"%pr.data.owned.size(),332,20,19,b.GOLD)
	b.label("%d / 2  "%pr.data.badges.size()+c.t("equipped"),490,20,17,b.CREAM,b.HEAD,198)
	b.label("%d  "%pr.data.wallet+c.t("stubs"),777,20,24,b.GOLD,b.HEAD,304)
	detail()
	b.button("minus","−",14,501,34,28)
	b.button("recenter","%d %%"%roundi(zoom*100),56,501,67,28)
	b.button("plus","+",132,501,34,28)
	b.label(c.t("route_help" if c.keyboard else "wall_keys"),392,515,15,b.CREAM,b.BODY,421)
	b.button("lang","EN" if c.lang==0 else "DE",628,501,58,28)
	b.button("back",c.t("back"),701,499,223,32,b.RED,20)
	c = null
	b = null
