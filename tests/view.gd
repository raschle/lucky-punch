extends SceneTree
var scene
func _initialize():
	run.call_deferred()

func capture(id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/los-"+id+".png")

func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	root.add_child(scene)
	scene.unlocked = [true,false,false]
	await capture("home")
	for id in ["settings","motion","back","new","tool0","lang","receipt","back","menu","training","confirm","punch","collect","keep2","right1","punch","collect","menu","help"]:
		scene.action(id)
		await capture(id)
		if id=="collect" and scene.game.s.round==0:
			assert(scene.game.s.left==1 and not scene.unlocked[1])
		if id=="keep2":
			assert(scene.booth.lesson.turn=="right1")
			scene.action("lang")
			await capture("tutorial-turn")
			scene.action("lang")
		if id=="right1":
			assert(scene.booth.lesson.pay==180 and scene.booth.lesson.turn=="")
			scene.action("lang")
			await capture("tutorial-hit")
			scene.action("lang")
		if id in ["punch","collect"] and scene.game.s.round==0: await capture("bonus-"+id)
	assert(not scene.unlocked[1])
	# The abandoned campaign dealt three tickets before the tutorial.
	var initial_tickets = scene.records.totals.tickets
	assert(initial_tickets==3 and scene.records.totals.punches==0)
	scene.action("back")
	scene.action("lang")
	scene.action("new")
	scene.action("tool0")
	scene.game.start(0,345)
	for i in scene.game.campaign.goals.size():
		if i in [4,8,12]:
			assert(scene.screen=="market")
			await capture("market"+str(i))
			scene.action("leave_market")
		if scene.game.boss():
			assert(scene.screen=="boss_intro")
			await capture("boss"+str(i))
			scene.action("face_boss")
		await capture("stage"+str(i))
		var route = scene.game.opening_route()
		assert(route)
		for ticket in 3:
			if route[ticket]: assert(scene.game.rotate_ticket(ticket,route[ticket]))
		while scene.game.s.phase=="play":
			var best = -1
			for p in 9:
				var r = scene.game.preview(p)
				if r.legal and r.pay>best:
					best = r.pay
					scene.selected = p
			scene.action("punch")
			if scene.game.s.phase=="play" and scene.game.s.score>=scene.game.s.goal:
				scene.action("collect")
		assert(scene.game.s.phase!="lost")
		if scene.game.final_round(): break
		await capture("carry"+str(i))
		scene.action("keep1")
		await capture("kiosk"+str(i))
		if scene.game.s.shop.free: scene.action("skipgift")
		scene.action("proceed")
	await capture("won")
	scene.action("records")
	await capture("records")
	assert(scene.records.totals.wins==1 and scene.records.totals.clears==16)
	assert(scene.records.totals.tickets-initial_tickets==33 and scene.records.totals.bosses==4)
	scene.action("back")
	scene.action("lastbon")
	await capture("net")
	scene.action("older")
	await capture("older")
	scene.action("back")
	scene.action("menu")
	scene.action("new")
	scene.action("tool0")
	scene.motion = true
	scene.action("right1")
	await create_timer(0.25).timeout
	scene.action("punch")
	await create_timer(scene.timer+0.1).timeout
	assert(scene.game.s.history.size()==1)
	await capture("after")
	print("16 rounds with all boss cards and campaign records OK")
	quit()
