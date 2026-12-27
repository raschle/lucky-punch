extends SceneTree

var scene

func _initialize():
	run.call_deferred()

func capture(id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/holes-"+id+".png")

func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	scene.volume = 0
	root.add_child(scene)
	scene.set_process(false)
	for mode in ["manual","auto","still"]:
		scene.motion = mode!="still"
		scene.running = false
		scene.action("training")
		var g = scene.game
		if mode=="auto": g.s.left = 1
		scene.action("punch")
		scene._process(scene.timer+0.01)
		assert(g.s.board[0][2]=="empty" and g.s.board[1][2]=="cut")
		if mode!="auto":
			await capture("before-"+mode)
			scene.action("collect")
		assert(g.s.phase=="keep" and (scene.gold_timer>0)==scene.motion)
		var saved = g.s.duplicate(true)
		scene._process(0.4)
		await capture("fill-"+mode)
		scene._process(0.5)
		await capture("after-"+mode)
		assert(scene.gold_timer==0 and g.s==saved)
		scene.action("keep1")
		assert(g.s.board[0][2]=="bonus")
	print("Gold transition OK")
	quit()
