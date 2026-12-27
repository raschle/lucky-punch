extends SceneTree
const Storage = preload("res://src/storage.gd")
const Main = preload("res://main.tscn")

func _initialize():
	if not OS.get_user_data_dir().begins_with("/tmp/gl-profile-"):
		quit(1)
		return
	run.call_deferred()

func launch():
	var c = Main.instantiate()
	root.add_child(c)
	c.motion = false
	c.volume = 0
	return c

func run():
	var c = launch()
	c.action("menu")
	c.action("tool0")
	c.game.s.score = c.game.s.goal
	c.action("collect")
	assert(c.prizes.data.wallet==1)
	c.action("menu")
	c.action("wall")
	c.action("node0")
	c.action("unlock_node")
	assert(c.prizes.data.wallet==0 and c.game.s.powers.is_empty())
	c.free()
	c = launch()
	assert(c.running and c.game.s.phase=="keep" and c.prizes.data.wallet==0)
	assert(c.prizes.active()==[0])
	c.action("resume")
	c.action("keep0")
	c.action("proceed")
	c.game.s.left = 1
	c.game.s.goal = 100000
	c.action("punch")
	assert(c.game.s.phase=="lost" and c.prizes.data.wallet==1)
	c.free()
	c = launch()
	assert(not c.running and c.prizes.data.wallet==1)
	c.action("tool0")
	assert(c.game.has(0))
	c.game.s.left = 1
	c.game.s.goal = 100000
	c.action("punch")
	assert(c.prizes.data.wallet==1)
	print("Save/restart, spending during paused run, activation, consolation and no duplicate credit OK")
	quit()
