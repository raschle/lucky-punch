extends SceneTree

var c

func _initialize(): run.call_deferred()

func capture(key):
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/unlock-"+key+".png")

func run():
	c = load("res://main.tscn").instantiate()
	c.persistent = false
	c.volume = 0
	c.motion = false
	root.add_child(c)
	c.set_process(false)
	c.unlocked = [true,false,false]
	c.action("new")
	await capture("locked")
	assert(c.targets.has("tool0") and not c.targets.has("tool1") and not c.targets.has("tool2"))
	c.unlocked[1] = true
	await capture("office-only")
	assert(c.targets.has("tool1") and not c.targets.has("tool2"))
	c.unlocked[1] = false
	c.action("tool0")
	var g = c.game
	g.s.goal = 10
	g.s.board = []
	for i in 3: g.s.board.append([5,5,5,5,5,5,5,5,5])
	g.s.board[0][1] = "bomb"
	c.selected = 1
	c.action("punch")
	assert(c.notices==[1] and g.s.history[-1].hits.size()==6)
	await capture("office")
	assert(c.targets.keys()==["dismiss_unlock"])
	c.keypress(KEY_ENTER)
	assert(not c.showing_unlock() and g.s.history.size()==1)
	assert(c.unlocked==[true,true,false])
	# A later punch can unlock Star even with the standard tool.
	g.start(0,42)
	g.s.goal = 10
	g.s.board = []
	for i in 3: g.s.board.append([5,5,5,5,5,5,5,5,5])
	g.s.board[0][4] = "star"
	c.selected = 4
	c.action("punch")
	assert(c.notices==[2] and g.s.history[-1].hits.size()==5)
	await capture("star")
	c.action("dismiss_unlock")
	c.action("collect")
	assert(g.s.phase=="keep" and c.unlocked==[true,true,true])
	c.action("menu")
	c.action("new")
	await capture("available")
	assert(c.targets.has("tool2"))
	c.action("lang")
	await capture("english")
	print("Tool unlocks and selection OK")
	quit()
