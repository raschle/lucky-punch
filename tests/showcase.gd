extends SceneTree
var scene
func _initialize(): run.call_deferred()

func snap(name_id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	for key in scene.targets:
		assert(Rect2(0,0,960,540).encloses(scene.targets[key]),key)
		for other in scene.targets:
			if key!=other: assert(not scene.targets[key].intersects(scene.targets[other]),key+" / "+other)
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/new-"+name_id+".png")

func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	scene.volume = 0
	root.add_child(scene)
	scene.set_process(false)
	await snap("home")
	scene.action("tool0")
	scene._process(1)
	scene.action("menu")
	await snap("resume")
	scene.action("records")
	await snap("records")
	scene.action("lang")
	await snap("records-en")
	scene.action("lang")
	scene.action("back")
	scene.action("resume")
	for i in 4:
		scene.game.s.round = 3+i*4
		scene.game.s.goal = scene.game.campaign.goals[scene.game.s.round]
		scene.screen = "boss_intro"
		scene.intro_time = 0.8
		await snap("intro"+str(i))
		scene.action("lang")
		await snap("intro-en"+str(i))
		scene.action("lang")
		scene.action("face_boss")
		scene._process(1)
		await snap("venue"+str(i))
	print("Boss scenes, venue and records layouts OK")
	quit()
