extends SceneTree
var c
func _initialize(): run.call_deferred()
func capture(key):
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	for id in c.targets:
		assert(Rect2(0,0,960,540).encloses(c.targets[id]),id)
		for other in c.targets:
			if other!=id: assert(not c.targets[other].intersects(c.targets[id]),id+" / "+other)
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/hof-"+key+".png")
func run():
	c = load("res://main.tscn").instantiate()
	c.persistent = false
	c.volume = 0
	c.motion = false
	root.add_child(c)
	c.set_process(false)
	c.action("tool0")
	var g = c.game
	for seed_id in 30:
		g.start(0,seed_id,[0,4,5,9,15])
		g.s.round = 3
		g.s.score = g.s.goal
		c.action("collect")
		c.action("keep0")
		c.action("keep0")
		c.action("skipgift")
		c.action("proceed")
		assert(c.screen=="market")
		if g.s.market.size()==3: break
		c.action("leave_market")
	await capture("de")
	c.action("trade0")
	await capture("chosen")
	c.action("lang")
	await capture("en")
	c.action("lang")
	var state = g.s.duplicate(true)
	for key in g.Market.DEALS:
		g.s = state.duplicate(true)
		c.screen="market"
		var choice = g.Market.candidate(g,key)
		if not choice: continue
		g.s.market=[choice]
		await capture(key+"-one")
		c.action("trade0")
		c.action("take_trade")
		await capture(key)
		if key=="double":
			c.action("punch")
			c.action("right0")
			await capture("double-ready")
		if key=="blind":
			assert(not c.targets.has("skills") and not c.targets.has("receipt"))
		if key=="time":
			c.action("punch")
			await capture("review")
			c.action("rewind")
		if key=="curse":
			g.s.score=g.s.goal
			c.action("collect")
			await capture("locked")
			assert(not c.targets.has("keep1"))
	print("Black market, translations, controls, masking and review OK")
	quit()
