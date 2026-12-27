extends SceneTree
var scene
func _initialize(): run.call_deferred()
func snap(snapshot_name):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	for id in scene.targets:
		assert(Rect2(0,0,960,540).encloses(scene.targets[id]),id)
	if scene.screen=="wall":
		var wall = scene.wall
		var active = wall.point(scene.prizes.selected)
		assert(wall.VIEW.grow(-wall.BADGE_RADIUS*wall.zoom-5).has_point(active))
		if wall.zoom==1.0:
			for i in 40:
				var key = "node"+str(i)
				assert(wall.VIEW.encloses(scene.targets[key]))
				for other in scene.targets:
					if key!=other: assert(not scene.targets[key].intersects(scene.targets[other]),key+" / "+other)
				for n in scene.prizes.requirements(i):
					var reach = wall.BADGE_RADIUS if i%5==4 else wall.NODE_RADIUS
					assert(wall.point(i).distance_to(wall.point(n))>reach+wall.NODE_RADIUS+12)
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/wall-"+snapshot_name+".png")
func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	scene.volume = 0
	scene.motion = false
	root.add_child(scene)
	await snap("home")
	scene.action("wall")
	await snap("first")
	scene.action("node15")
	await snap("peek")
	scene.action("lang")
	await snap("peek-en")
	scene.action("lang")
	scene.action("node9")
	await snap("fork")
	var p = scene.prizes
	p.data.wallet = 17
	for i in [5,6,7]:
		scene.action("node"+str(i))
		scene.action("unlock_node")
	scene.action("node9")
	await snap("carbon")
	assert(p.data.wallet==12)
	scene.action("unlock_node")
	assert(p.data.wallet==5 and 9 in p.active())
	scene.action("lang")
	await snap("en")
	scene.action("plus")
	scene.action("node14")
	await snap("zoom")
	for i in 6: scene.action("plus")
	await snap("max")
	scene.action("recenter")
	await snap("center")
	scene.action("back")
	scene.action("lang")
	scene.action("tool0")
	await snap("resumeplay")
	var g = scene.game
	g.s.powers = [0,1,2,5,6,7,9,10,11,13,15,16,17,20,21,22,25,26,27,29,30,31,32,35,36,37]
	scene.action("skills")
	await snap("powers")
	scene.action("skill_37")
	await snap("trade")
	scene.action("use_skill")
	assert(g.s.flags.extra_base)
	g.s.score = g.s.goal
	scene.action("collect")
	scene.action("keep0")
	await snap("keep")
	scene.action("keep1")
	await snap("shop")
	scene.action("family")
	scene.action("proceed")
	scene.action("menu")
	await snap("resume")
	scene.action("resume")
	g.s.phase="lost"
	g.s.round=4
	scene.save_run()
	await snap("end")
	scene.action("wall")
	scene.action("back")
	assert(scene.screen=="")
	print("Wall, purchase, navigation and result OK")
	quit()
