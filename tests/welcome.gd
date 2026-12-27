extends SceneTree

# Run with an isolated XDG_DATA_HOME so the test never edits a player's saves.
func _initialize():
	if not OS.get_user_data_dir().begins_with("/tmp/gl-welcome-"):
		push_error("Use XDG_DATA_HOME=$(mktemp -d /tmp/gl-welcome-XXXXXX)")
		quit(1)
		return
	run.call_deferred()

func capture(scene,id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/welcome-"+id+".png")

func run():
	var main = load("res://main.tscn")
	var scene = main.instantiate()
	root.add_child(scene)
	scene.music.set_process(false)
	scene.volume = 0
	scene.music_volume = 0
	assert(scene.screen=="welcome" and scene.lang==0)
	await capture(scene,"de")
	assert(scene.targets.keys()==["training","menu","lang"])
	scene.action("lang")
	await capture(scene,"en")
	scene.free()
	scene = main.instantiate()
	root.add_child(scene)
	scene.music.set_process(false)
	scene.volume = 0
	scene.music_volume = 0
	assert(scene.screen=="welcome" and scene.lang==1)
	await capture(scene,"return")
	scene.keypress(KEY_ESCAPE)
	assert(scene.screen=="home")
	scene.free()
	scene = main.instantiate()
	root.add_child(scene)
	scene.music.set_process(false)
	scene.volume = 0
	scene.music_volume = 0
	assert(scene.screen=="home" and not scene.running)
	scene.action("settings")
	await capture(scene,"settings-en")
	assert(scene.targets.has("reset_intro"))
	scene.action("reset_intro")
	assert(scene.screen=="welcome")
	await capture(scene,"start")
	scene.keypress(KEY_ENTER)
	assert(scene.screen=="" and scene.game.s.tutorial and scene.running)
	scene.free()
	scene = main.instantiate()
	root.add_child(scene)
	scene.music.set_process(false)
	scene.volume = 0
	scene.music_volume = 0
	assert(scene.screen=="home" and scene.running)
	scene.action("resume")
	scene.motion = false
	scene.action("punch")
	scene.action("menu")
	var saved = scene.game.s.duplicate(true)
	scene.action("settings")
	scene.action("lang")
	await capture(scene,"settings-de")
	scene.action("reset_intro")
	await capture(scene,"replay")
	assert(scene.screen=="welcome" and scene.game.s==saved)
	scene.free()
	scene = main.instantiate()
	root.add_child(scene)
	scene.music.set_process(false)
	scene.volume = 0
	scene.music_volume = 0
	assert(scene.screen=="welcome" and scene.running)
	scene.action("training")
	assert(scene.screen=="confirm")
	scene.action("back")
	scene.action("menu")
	scene.action("resume")
	assert(scene.game.s.score==saved.score and scene.game.s.history.size()==1)
	scene.motion = false
	for id in ["collect","keep2","right1","punch","collect"]: scene.action(id)
	await capture(scene,"won")
	assert(scene.targets.keys()==["menu","lang"])
	scene.action("lang")
	await capture(scene,"won-en")
	scene.keypress(KEY_ENTER)
	assert(scene.screen=="home" and not scene.running)
	await capture(scene,"after-tutorial")
	assert(scene.targets.has("new") and not scene.targets.has("resume"))
	scene.action("new")
	assert(scene.screen=="tools")
	print("Welcome, skip, resume and campaign handoff OK")
	await scene.close_game()
