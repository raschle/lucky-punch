extends SceneTree
var scene
func _initialize():
	run.call_deferred()

func capture(id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	for key in scene.targets:
		for other in scene.targets:
			if key!=other: assert(not scene.targets[key].intersects(scene.targets[other]),key+" / "+other)
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/pay-"+id+".png")

func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	scene.volume = 0
	root.add_child(scene)
	scene.set_process(false)
	scene.action("tool0")
	var g = scene.game
	g.start(0,43)
	scene._process(0.3)
	g.s.ids = [1,4,2]
	g.s.board = [[8,5,10,3,"x2","void",5,8,3],[8,3,"x3",5,8,"die","x2","bonus",3],[3,8,"x4","void",3,5,"x3",8,"x2"]]
	g.s.goal = 100
	g.s.gear = ["corner","center","big","loaded","window","fine"]
	await capture("slots")
	scene.hover = "badge5"
	await capture("hover")
	scene.hover = ""
	scene.action("receipt")
	await capture("receipt")
	scene.action("back")
	g.s.gear = ["spring","center","big","loaded","window","foil"]
	await capture("before")
	var press = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.position = scene.targets.punch.get_center()
	press.pressed = true
	scene._input(press)
	await capture("impact")
	assert(scene.booth.striking and not scene.booth.step)
	assert(scene.prior_score==0 and scene.targets.is_empty())
	for card in scene.booth.cards: assert(card[scene.selected]=="cut")
	assert(g.s.score==120)
	var saved = g.s.duplicate(true)
	if OS.get_environment("PAYOUT_FRAMES"):
		for i in 54:
			await capture("frame%03d"%i)
			scene._process(1.0/24)
		assert(scene.timer==0 and g.s==saved)
		quit()
		return
	for i in 3:
		scene._process(0.22 if i==0 else 0.44)
		await capture("step"+str(i))
		assert(scene.booth.step.value==[10,30,120][i])
	scene._process(0.56)
	await capture("flight")
	scene._process(0.26)
	await capture("goal")
	scene._process(0.3)
	await capture("after")
	assert(g.s==saved and scene.timer==0)
	var keys = g.kiosk.catalog.keys()
	for i in range(0,25,6):
		g.s.gear = keys.slice(i,i+6)
		await capture("set"+str(i))
	scene.selected = 0
	scene.action("right0")
	assert(scene.spin>0)
	var rotated = g.board()
	scene.keypress(KEY_ENTER)
	assert(scene.spin==0 and scene.before==rotated and scene.timer>0)
	var skip = InputEventKey.new()
	skip.pressed = true
	skip.keycode = KEY_SPACE
	scene._input(skip)
	assert(scene.timer==0 and g.s.history.size()==2)
	print("Payout, gear, animations and skip OK")
	quit()
