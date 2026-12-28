extends SceneTree

var scene
func _initialize():
	run.call_deferred()

func capture(id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/dice-"+str(id)+".png")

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
	g.s.board = [[8,5,5,3,"x2","void",5,8,3],[8,3,"die",5,8,"die","x2","void",3],[3,8,"x2","void",3,5,"x3",8,"x2"]]
	g.s.goal = 100
	scene.selected = 2
	await capture("before")
	scene.action("punch")
	await capture("impact")
	assert(scene.booth.striking and scene.roll_time_left()==scene.ROLL_TIME)
	assert(scene.booth.cards[1][2]=="cut" and not scene.booth.step)
	var factor = g.s.history[-1].rolls[0].factor
	assert(g.s.score==10*factor)
	assert(scene.timer>2)
	scene.action("punch")
	assert(g.s.history.size()==1)
	for i in 82:
		if OS.get_environment("DICE_FRAMES") or i in [6,20,60]:
			await capture("%03d"%i)
		scene._process(1.0/24)
	assert(scene.timer==0 and g.s.score==10*factor)
	scene.action("lastbon")
	await capture("receipt")
	scene.action("back")
	scene.action("lang")
	g.s.board[0][4] = "die"
	g.s.board[1][4] = "die"
	g.s.board[2][4] = 5
	scene.selected = 4
	scene.action("punch")
	scene._process(0.9)
	await capture("double")
	scene._process(scene.timer+0.01)
	scene.motion = false
	scene.selected = 5
	scene.action("punch")
	assert(scene.timer==0 and g.s.history[-1].rolls.is_empty())
	quit()
