extends SceneTree
const Game = preload("res://src/game.gd")
const Storage = preload("res://src/storage.gd")
const Rules = preload("res://src/rules.gd")

func fresh(gear=[]):
	var g = Game.new()
	g.start(0,47)
	g.s.gear = gear.duplicate()
	g.s.board = []
	for i in 3:
		g.s.board.append([5,5,5,5,5,5,5,5,5])
	g.s.goal = 500
	return g

func visit(g,round_id=0):
	g.s.round = round_id
	g.s.score = g.s.goal
	assert(g.collect())
	g.keep(0)
	assert(g.s.phase=="shop")

func _initialize():
	var g = fresh()
	assert(g.kiosk.catalog.size()==25)
	visit(g)
	var sh = g.s.shop
	assert(g.s.coins==6 and sh.offers.size()==3)
	assert(g.kiosk.price(g.s,sh.offers[0])==3)
	assert(g.kiosk.buy(g,0) and g.s.coins==3)
	assert(not g.kiosk.buy(g,0))
	assert(g.kiosk.perform(g,"purchase") and not g.kiosk.perform(g,"purchase"))
	var bought = sh.grid.duplicate()
	assert(g.kiosk.perform(g,"reroll") and g.s.coins==0 and sh.cost==2)
	assert(not g.kiosk.perform(g,"reroll") and sh.grid==bought)
	Storage.save_file("shop-test.json",g.s)
	var restored = Game.new()
	restored.s = Storage.load_file("shop-test.json")
	assert(restored.s.shop==JSON.parse_string(JSON.stringify(g.s.shop)))
	assert(restored.kiosk.perform(restored,"proceed"))
	assert(restored.s.board[1]==bought and restored.s.board[0]==JSON.parse_string(JSON.stringify(sh.kept)))
	assert(not restored.kiosk.perform(restored,"proceed"))
	g = fresh(["copy"])
	visit(g)
	g.s.shop.kept.fill("empty")
	g.s.shop.grid.fill(3)
	g.s.shop.grid[2] = "void"
	assert(g.kiosk.perform(g,"purchase") and g.kiosk.perform(g,"duplicate"))
	assert(not g.s.shop.safe and not g.kiosk.perform(g,"proceed"))
	assert(g.kiosk.perform(g,"duplicate") and g.kiosk.perform(g,"proceed"))
	assert(g.s.board[1][2]=="void")
	for offset in [-1,0,1]:
		g = fresh(["exact"])
		g.s.left = 0
		g.s.score = g.s.goal+offset
		assert(g.collect()==(offset>=0))
		assert(g.s.coins==[0,6,3][offset+1])
		assert(not g.collect())
	g = fresh(["spring","carry","exact","dealer","copy","one"])
	g.s.scraps = 25
	visit(g,3)
	assert(g.s.coins==10 and g.s.carry==1)
	assert(g.s.shop.free and not g.kiosk.perform(g,"reroll"))
	assert(not g.kiosk.buy(g,0))
	assert(g.kiosk.buy(g,0,2) and g.s.coins==10 and not g.s.shop.free)
	assert(g.kiosk.perform(g,"sell") and not g.kiosk.perform(g,"sell"))
	assert(g.s.scraps==15 and g.s.coins==11)
	assert(g.kiosk.perform(g,"duplicate"))
	assert(g.kiosk.perform(g,"proceed"))
	assert(g.s.board[0]==g.s.board[2] and not is_same(g.s.board[0],g.s.board[2]))
	assert(g.s.turns==3 and g.s.left==4 and g.s.power==1)
	g = fresh(["spring"])
	visit(g,2)
	g.kiosk.perform(g,"proceed")
	assert(g.s.turns==0)
	g = fresh(["big"])
	g.s.board[0][0] = 3
	g.s.board[2][0] = 8
	assert(g.preview(0).pay==24 and g.s.board[0][0]==3)
	assert(g.punch(0) and g.s.score==24)
	g = fresh(["corner","center","clean","big","opposite"])
	assert(g.preview(0).pay==72)
	assert(g.preview(4).pay==72)
	g = fresh(["safety","ink","claim","insurance"])
	g.s.board[0][0] = "void"
	g.s.board[0][1] = "void"
	g.s.board[0][2] = "x3"
	assert(g.punch(0) and g.s.score==10)
	var before = g.s.duplicate(true)
	assert(g.preview(1).refund and g.preview(1).pay==5 and before==g.s)
	assert(g.punch(1) and g.s.left==2 and g.s.claim==5)
	assert(g.punch(2) and g.s.history[-1].pay==45 and not g.s.claim)
	g = fresh(["sweep","mill"])
	g.s.scraps = 15
	var r = g.preview(0)
	assert(r.mill>0 and r.pay==15+r.mill)
	assert(g.punch(0) and g.s.score==r.pay and g.s.scraps==1)
	g = fresh(["window"])
	g.s.board[0][0] = "bonus"
	g.s.board[0][1] = "bonus"
	assert(g.preview(0).pay==40 and g.punch(0))
	assert(g.preview(1).pay==30)
	g = fresh(["window","horizon"])
	g.s.board[0][0] = "bonus"
	g.s.board[0][1] = "bonus"
	r = g.preview(0)
	assert(r.pay==100 and r.scraps==5 and r.board[0][1]=="empty")
	g = fresh(["fine","foil","gold"])
	g.s.board[0][0] = "x2"
	g.s.board[0][1] = "bonus"
	g.s.board[1][0] = "x3"
	assert(g.punch(0) and g.s.score==360 and g.preview(3).pay==15)
	g = fresh(["loaded","royal","shift"])
	g.s.board[0][0] = "crown"
	g.s.board[0][1] = "die"
	assert(g.punch(0) and g.s.score==20)
	assert(g.preview(1).pay==40 and g.preview(1).high==80)
	assert(g.punch(1) and g.preview(2).pay==60)
	for run_id in 30:
		g.start(run_id%3,run_id)
		var route = g.opening_route()
		assert(route)
		for ticket in 3:
			if route[ticket]: assert(g.rotate_ticket(ticket,route[ticket]))
		while g.s.phase!="won":
			if g.s.phase=="play":
				var best = -1
				var pick = 0
				for p in 9:
					var option = g.preview(p)
					if option.legal and option.pay>best:
						pick = p
						best = option.pay
				var draft = g.preview(pick)
				assert(g.punch(pick))
				var paid = g.s.history[-1].pay
				assert(paid>=draft.pay and paid<=draft.high)
				if g.s.phase=="play" and g.s.score>=g.s.goal: g.collect()
			elif g.s.phase=="keep":
				g.keep(run_id%3)
			elif g.s.phase=="shop":
				if g.s.shop.free: assert(g.kiosk.buy(g,0,0))
				for i in [2,1,0]:
					g.kiosk.buy(g,i,run_id%6)
				assert(g.kiosk.perform(g,"proceed"))
				route = g.opening_route()
				assert(route)
				for ticket in 3:
					if route[ticket]: assert(g.rotate_ticket(ticket,route[ticket]))
			else:
				assert(false,"Unsolvable campaign deal")
				break
	print("25 upgrades and 30 shopping runs OK")
	quit()
