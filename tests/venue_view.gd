extends SceneTree

var scene
func _initialize():
	run.call_deferred()

func capture(key):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	for target in scene.targets:
		assert(Rect2(0,0,960,540).encloses(scene.targets[target]),target)
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/venue-"+key+".png")

func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	scene.volume = 0
	root.add_child(scene)
	scene.set_process(false)
	scene.action("tool0")
	var g = scene.game
	scene._process(1)
	for stage in [8,11,12,15]:
		g.start(0,345)
		g.s.round = stage
		g.generate([35,25,"bonus",15,"x2","void",25,40,15],1)
		scene.selected = 2
		for language in 2:
			scene.lang = language
			await capture(str(stage+1)+"-"+str(language))
		if stage==11:
			scene.lang = 0
			scene.action("punch")
			var snapshot = g.s.duplicate(true)
			scene._process(scene.timer-scene.PUNCH_TIME)
			for i in 19:
				await capture("spin%02d"%i)
				scene._process(1.0/24)
			assert(scene.timer==0 and g.s==snapshot)
	print("Venue layouts in DE/EN and carousel animation OK")
	quit()
