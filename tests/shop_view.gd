extends SceneTree
var scene
func _initialize():
	run.call_deferred()

func capture(id):
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	for key in scene.targets:
		for other in scene.targets:
			if key!=other: assert(not scene.targets[key].intersects(scene.targets[other]))
	root.get_texture().get_image().save_png(OS.get_cache_dir()+"/los-"+id+".png")

func run():
	scene = load("res://main.tscn").instantiate()
	scene.persistent = false
	scene.volume = 0
	root.add_child(scene)
	scene.action("tool0")
	var g = scene.game
	g.start(0,24)
	g.s.gear = ["big"]
	g.s.board[0][2] = 5
	scene.hover = "cell02"
	await capture("big")
	scene.hover = ""
	g.s.score = g.s.goal
	scene.action("collect")
	await capture("bigkeep")
	scene.action("keep1")
	assert(scene.screen=="shop")
	await capture("first")
	g.s.gear.clear()
	scene.action("offer0")
	scene.action("purchase")
	scene.action("menu")
	scene.action("resume")
	await capture("shopresume")
	scene.action("proceed")
	assert(g.s.gear.size()==1)
	g.s.score = g.s.goal
	scene.action("collect")
	scene.action("keep0")
	g.s.coins = 50
	g.s.scraps = 24
	g.s.gear = ["spring","mill","dealer","copy","horizon","insurance"]
	g.s.shop.offers = ["center","opposite","gold"]
	await capture("stock")
	scene.action("offer2")
	scene.action("slot5")
	await capture("swap")
	scene.action("swap")
	scene.action("gear")
	await capture("gear")
	scene.action("back")
	scene.action("lang")
	scene.action("duplicate")
	scene.action("purchase")
	await capture("copy")
	var keys = g.kiosk.catalog.keys()
	for lang in 2:
		scene.lang = lang
		for i in range(0,25,3):
			g.s.shop.offers = [keys[i],keys[(i+1)%25],keys[(i+2)%25]]
			await capture("offers"+str(i)+("-de" if lang==0 else ""))
	print("25 shop cards in German and English OK")
	quit()
