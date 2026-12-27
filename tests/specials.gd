extends SceneTree
const Main = preload("res://main.tscn")
const Game = preload("res://src/game.gd")
const Records = preload("res://src/records.gd")
const Prizes = preload("res://src/prizes.gd")

func _initialize(): run.call_deferred()

func launch():
	var c = Main.instantiate()
	root.add_child(c)
	c.volume = 0
	c.motion = false
	return c

func run():
	if not OS.get_user_data_dir().begins_with("/tmp/gl-profile-"):
		quit(1)
		return
	var old = Records.new()
	old.restore({"wins":1})
	assert(old.totals.difficulty==1)
	var g = Game.new()
	g.start(0,5,[9])
	g.s.ids = [g.GOLD,g.GOLD,g.SILVER]
	g.s.board = []
	for i in 3: g.s.board.append([5,5,5,5,5,5,5,5,5])
	g.s.goal = 30
	assert(not g.gold_hit(g.preview(0)))
	assert(g.rotate_ticket(1,1) and g.gold_hit(g.preview(0)))
	assert(g.punch(0) and g.s.flags.gold_ticket)
	assert(g.rotate_ticket(0,1) and not g.gold_hit(g.preview(4)))
	assert(g.punch(4) and g.collect() and g.s.coins==5)
	g.keep(0)
	g.keep(2)
	assert(g.kiosk.perform(g,"proceed") and g.s.ids[1]==g.SILVER and g.s.turns==3)
	g.s.score = g.s.goal
	assert(g.collect())
	g.keep(1)
	g.keep(1)
	g.s.gear = ["copy"]
	assert(g.kiosk.perform(g,"duplicate") and g.kiosk.perform(g,"proceed"))
	assert(g.s.ids[0]==g.SILVER and g.s.ids[2]==g.SILVER and g.s.turns==3)
	g.s.round = 3
	g.generate(g.s.board[0],g.SILVER)
	assert(g.s.turns==0)
	g.start(0,1)
	g.s.score = g.s.goal
	assert(g.collect())
	g.keep(0)
	g.s.shop.ticket = g.CURSED
	g.s.shop.grid = g.shuffled(g.CURSED,g.random_source(98),1)
	var printed = g.s.shop.grid.duplicate()
	assert(printed.count("void")==3 and printed.has("x5"))
	assert(g.kiosk.perform(g,"purchase") and g.kiosk.perform(g,"proceed"))
	assert(g.s.ids[1]==g.CURSED and g.s.board[1]==printed and not g.locked())
	for level in 3:
		var p = Prizes.new()
		g.start(0,0,[],level)
		p.begin(g)
		g.s.round = 15
		g.s.phase = "won"
		p.settle(g.s)
		p.settle(g.s)
		assert(p.data.wallet==24+4*level)
	var c = launch()
	c.action("menu")
	for level in 3:
		c.action("new")
		c.action("level2")
		assert(c.difficulty<=level)
		c.action("level"+str(level))
		c.action("tool0")
		g = c.game
		assert(g.level()==level and g.s.goal==[60,69,78][level])
		assert(g.reward()==(5 if level==2 else 6))
		c.free()
		c = launch()
		c.action("resume")
		assert(c.game.level()==level and c.difficulty==level)
		c.game.s.round = 15
		c.game.s.score = c.game.s.goal
		c.action("collect")
		assert(c.records.totals.difficulty==mini(level+1,2))
		c.action("menu")
	c.action("new")
	c.action("level1")
	c.action("tool0")
	c.action("retry")
	assert(c.game.level()==1)
	print("Specials, copies, keeps, prices, turns, level rewards, legacy wins, unlocks and resume OK")
	quit()
