extends SceneTree

var scene
var frames = OS.get_environment("SHOW_FRAMES")=="1"

func _initialize(): run.call_deferred()

func snap(id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/lp-show-"+id+".png")

func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	scene.volume = 0
	scene.motion = true
	root.add_child(scene)
	scene.set_process(false)
	scene.action("tool0")
	scene._process(1)
	var g = scene.game
	for i in 4:
		g.start(0,21)
		g.s.round = i*4+3
		g.generate([],0)
		scene.screen = "boss_intro"
		scene.lang = 0
		scene.intro_time = 0
		var original = g.s.duplicate(true)
		for j in (32 if frames else 4):
			scene.intro_time = j/20.0 if frames else j*0.42
			await snap("boss%d-%02d"%[i,j])
			assert(scene.targets.face_boss.has_point(Vector2(550,385)))
		scene.lang = 1
		scene.motion = false
		scene.intro_time = 0
		await snap("static%d"%i)
		assert(g.s==original)
		scene.motion = true
		scene.action("face_boss")
		assert(scene.screen=="")
		scene.motion = true
		g.s.goal = 1
		if i%2:
			g.s.left = 1
			g.s.board = []
			for j in 3: g.s.board.append([5,5,5,5,5,5,5,5,5])
			scene.action("punch")
			assert(scene.timer>0)
			scene._process(scene.timer)
		else:
			g.s.score = 10
			scene.action("collect")
		assert(scene.victory_timer==scene.VICTORY_TIME)
		var cleared = g.s.duplicate(true)
		scene._process(0.86)
		scene.lang = i%2
		await snap("victory%d"%i)
		assert(scene.targets.is_empty())
		if i==3:
			var skip = InputEventKey.new()
			skip.pressed = true
			skip.keycode = KEY_ENTER
			scene._input(skip)
		else: scene._process(1.1)
		assert(scene.victory_timer==0 and g.s==cleared)
	scene._process(1)
	scene.lang = 0
	g.start(0,42)
	g.s.gear = ["corner","fine","gold","center","sweep"]
	g.s.board = [[5,5,5,5,5,5,5,5,5],["x2",5,5,5,5,5,5,5,5],["x3",5,5,5,5,5,5,5,5]]
	g.s.goal = 200
	scene.selected = 0
	scene.action("punch")
	assert(g.s.score==216)
	var after = g.s.duplicate(true)
	var length = scene.timer
	var count = ceili(length*24) if frames else 16
	for j in count:
		await snap("pay%03d"%j)
		scene._process(1.0/24 if frames else length/count)
	scene._process(1)
	assert(scene.timer==0 and g.s==after)
	# Skill zero is a valid source ID alongside named extras.
	g.start(0,7,[0])
	g.s.gear = ["clean"]
	g.s.board = []
	for i in 3: g.s.board.append([5,5,5,5,5,5,5,5,5])
	scene.selected = 4
	assert(g.rotate_ticket(0,1))
	scene.action("punch")
	scene._process(0.14)
	await snap("skills")
	assert(scene.booth.step.effects=={0:"+$1","clean":"+$6"})
	var click = InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	scene._input(click)
	assert(scene.timer==0 and g.s.score==22 and g.s.history.size()==1)
	scene.motion = false
	scene.selected = 2
	scene.action("punch")
	assert(scene.timer==0 and g.s.score==43)
	print("Animated bosses, static English rules, stacked bonuses, skill zero, skip and score OK")
	quit()
