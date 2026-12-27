extends SceneTree

var scene
var frame = Rect2(0,0,960,540)

func _initialize():
	run.call_deferred()

func snapshot(name_id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	for key in scene.targets:
		var bounds = scene.targets[key]
		assert(frame.encloses(bounds),key)
		for other in scene.targets:
			if key!=other:
				assert(not bounds.intersects(scene.targets[other]),key+" / "+other)
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/los-"+name_id+".png")

func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	scene.volume = 0
	root.add_child(scene)
	scene.set_process(false)
	scene.running = true
	for lang in 2:
		var suffix = str(lang)
		scene.lang = lang
		scene.screen = "home"
		await snapshot("home"+suffix)
		scene.screen = "tools"
		await snapshot("tools"+suffix)
		scene.screen = ""
		scene.game = scene.Game.new()
		scene.game.start(0,345)
		scene.ticket = 0
		scene.spin = 0.19*sqrt(0.5)
		await snapshot("spin"+suffix)
		scene.spin = 0
		var s = scene.game.s
		s.round = 7
		s.score = 1234567
		s.goal = 200
		s.ids = [3,4,5]
		s.power = 8
		s.board = [[30,30,30,30,"bomb",30,30,30,30],["die","die","die","die","die","die","die","die","die"],["die","die","die","die","die","die","die","die","die"]]
		scene.selected = 4
		await snapshot("chain"+suffix)
		scene.action("receipt")
		assert(scene.receipt.lines.size()==9)
		await snapshot("all"+suffix)
		scene.action("back")
		scene.selected = 2
		scene.action("menu")
	quit()
