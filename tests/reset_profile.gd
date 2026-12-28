extends SceneTree

const Storage = preload("res://src/storage.gd")

func _initialize():
	if not OS.get_user_data_dir().begins_with("/tmp/gl-profile-"):
		quit(1)
		return
	run.call_deferred()

func run():
	var c = load("res://main.tscn").instantiate()
	root.add_child(c)
	current_scene = c
	c.volume = 0
	c.action("menu")
	c.action("tool0")
	c.unlock(1)
	c.unlock(2)
	c.records.totals.difficulty = 2
	c.prizes.data.wallet = 25
	c.prizes.data.owned = [0]
	c.save_run()
	Storage.save_file("run.json",c.game.s)
	c.action("menu")
	c.action("settings")
	c.action("lang")
	c.action("motion")
	c.action("reset_all")
	c.keypress(KEY_ESCAPE)
	assert(c.screen=="settings" and c.running and c.unlocked[2])
	assert(Storage.load_file("progress.json").profile.wallet==25)
	c.action("reset_all")
	c.action("confirm_reset")
	await scene_changed
	c = current_scene
	c.volume = 0
	assert(c.screen=="welcome" and not c.running and c.lang==0 and c.motion)
	assert(c.unlocked==[true,false,false] and c.difficulty==0)
	assert(c.prizes.data.wallet==0 and c.prizes.data.owned.is_empty())
	assert(c.records.totals.runs==0 and c.records.totals.difficulty==0)
	assert(Storage.load_file("run.json").is_empty())
	c.action("menu")
	c.action("tool0")
	c.game.s.board = []
	for i in 3: c.game.s.board.append([5,5,5,5,5,5,5,5,5])
	c.game.s.board[0][0] = "star"
	c.selected = 0
	c.action("punch")
	assert(c.notices==[1] and c.unlocked==[true,true,false])
	print("Reset, cancellation, restart and fresh Office Punch unlock OK")
	quit()
