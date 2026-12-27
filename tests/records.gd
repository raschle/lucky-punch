extends SceneTree
const Main = preload("res://main.tscn")
func _initialize(): run.call_deferred()

func launch():
	var scene = Main.instantiate()
	root.add_child(scene)
	scene.motion = false
	scene.volume = 0
	return scene

func run():
	assert(OS.get_user_data_dir().begins_with("/tmp/gl-profile-"))
	var c = launch()
	c.action("training")
	c.action("punch")
	c.action("collect")
	assert(c.records.totals.punches==0 and c.records.totals.clears==0)
	c.action("menu")
	c.action("tool0")
	c.action("confirm")
	var g = c.game
	var stats = c.records.totals
	assert(stats.runs==1 and stats.tickets==3)
	g.s.board = [[5,5,5,5,5,5,5,5,5],["star",5,5,5,5,5,5,5,5],[5,5,5,5,5,5,5,5,5]]
	g.s.round = 2
	g.s.goal = 40
	c.selected = 0
	c.action("punch")
	assert(stats.income==40 and stats.best==40 and stats.chain==3 and stats.round_pay==40)
	c.action("collect")
	assert(stats.exact==1 and stats.clears==1)
	c.action("keep1")
	c.action("proceed")
	assert(c.screen=="boss_intro" and stats.tickets==5)
	c.action("punch")
	assert(stats.punches==1)
	c.free()
	c = launch()
	c.action("resume")
	assert(c.screen=="boss_intro" and c.records.totals==stats)
	c.keypress(KEY_SPACE)
	assert(c.screen=="" and not c.game.s.has("intro"))
	c.free()
	c = launch()
	c.action("resume")
	assert(c.screen=="")
	c.game.s.round = 15
	c.game.s.goal = 1
	c.game.s.score = 1
	c.action("collect")
	stats = c.records.totals
	assert(stats.wins==1 and stats.bosses==1)
	c.action("records")
	c.action("back")
	assert(c.screen=="")
	c.action("retry")
	c.game.s.left = 1
	c.game.s.goal = 100000
	c.action("punch")
	c.free()
	c = launch()
	assert(c.records.totals.losses==1 and c.records.totals.wins==1 and c.records.totals.runs==2)
	print("Records, practice exclusion, boss intro save and resume OK")
	quit()
