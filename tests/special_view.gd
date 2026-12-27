extends SceneTree
var c
func _initialize(): run.call_deferred()
func snap(id):
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	for key in c.targets:
		assert(Rect2(0,0,960,540).encloses(c.targets[key]),key)
		for other in c.targets:
			if key!=other: assert(not c.targets[key].intersects(c.targets[other]),key+" / "+other)
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/rare-"+id+".png")
func run():
	c = load("res://main.tscn").instantiate()
	c.persistent = false
	c.volume = 0
	c.motion = false
	root.add_child(c)
	c.set_process(false)
	c.action("new")
	await snap("first")
	c.records.totals.difficulty = 2
	c.unlocked = [true,true,true]
	c.action("level2")
	await snap("levels")
	c.action("tool0")
	var g = c.game
	g.s.ids = [8,9,10]
	g.s.turns = 3
	for i in 3: g.s.board[i]=g.shuffled(8+i,g.random_source(47+i))
	c.selected = 7
	c.hover = "rare1"
	await snap("specials")
	c.action("lang")
	await snap("english")
	c.action("lang")
	c.hover = ""
	g.s.score = g.s.goal
	c.action("collect")
	c.action("keep0")
	g.s.shop.ticket = 9
	g.s.shop.grid = g.shuffled(9,g.random_source(67))
	c.hover = "purchase"
	await snap("kiosk")
	c.action("proceed")
	g.s.round = 15
	g.s.score = g.s.goal
	c.action("collect")
	await snap("win")
	print("Difficulty and special layouts OK")
	quit()
