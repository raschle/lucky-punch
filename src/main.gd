extends Node2D

const Skill = preload("res://src/prizes.gd").Skill

const Game = preload("res://src/game.gd")
const Storage = preload("res://src/storage.gd")
const Booth = preload("res://src/booth.gd")
const Effects = preload("res://src/sfx.gd")
var game := Game.new()
var records = preload("res://src/records.gd").new()
var intro_time := 0.0
var prizes = preload("res://src/prizes.gd").new()
var wall = preload("res://src/wall.gd").new()
var trade_choice := -1
var skill_choice := -1
var difficulty := 0
var award_time := 0.0
var booth := Booth.new()
var words: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/text.json"))
var lang := 0
var volume := 75
var music_volume := 50
var music := preload("res://src/music.gd").new()
var motion := true
var unlocked := [true,false,false]
var notices := []
var history_index := -1
var reset_failed := false
var pending := ""
var screen := "home"
var previous := ""
var running := false
var selected := 2
var ticket := 0
var keyboard := false
# Contact starts on press. The last part of the timer is the score transfer.
const IMPACT_TIME := 0.12
const PUNCH_TIME := 0.62
var payout = preload("res://src/payout.gd").new()
const ROLL_TIME := 0.62
const REVEAL_TIME := 0.55
const GOLD_TIME := 0.72
const VICTORY_TIME := 1.85
var victory_timer := 0.0
var gold_timer := 0.0
var timer := 0.0
var spin := 0.0
var marquee := 0.0
var deal_time := 0.0
var direction := 1
var before := []
var punch_preview := {}
var prior_score := 0
var player := Effects.new()
var hover := ""
var targets := {}
var persistent := true
var receipt := {}
var reviewing := false
var offer := -1
var replacement := -1

func _ready():
	add_child(player)
	add_child(music)
	if not persistent: return
	var prefs = Storage.load_file("settings.json")
	set_language(int(prefs.get("lang",0)))
	if OS.has_feature("web"):
		var query = JavaScriptBridge.get_interface("location").search
		if query in ["?lang=de","?lang=en"]: set_language(int(query == "?lang=en"))
	volume = int(prefs.get("volume",75 if prefs.get("sound",true) else 0))
	music_volume = int(prefs.get("music",50 if volume else 0))
	motion = prefs.get("motion",true)
	var tools = Storage.load_file("tools.json")
	unlocked = tools.get("tools",unlocked)
	var progress = Storage.load_file("progress.json")
	prizes.restore(progress.get("profile",{}))
	records.restore(progress.get("records",{}))
	var saved = progress.get("run",{}) if progress.has("run") else Storage.load_file("run.json")
	var returning = not (prefs.is_empty() and saved.is_empty() and tools.is_empty())
	if not prefs.get("introduced",returning):
		screen = "welcome"
	if saved.has("board") and saved.phase in ["play","keep","shop"]:
		# Older two-deal saves used an array per receipt.
		if not saved.has("tutorial"):
			for key in ["tutorial","power","tool","scraps","seed"]:
				saved[key] = game.s[key]
			for i in saved.history.size():
				var h = saved.history[i]
				saved.history[i] = {"round":h[0]+3,"formula":h[1],"pay":h[3],"high":h[3],
					"void":h[2],"lines":[],"hits":[],"tax":false}
		# Previous practice receipts numbered the two rounds 3 and 4.
		if saved.tutorial:
			for entry in saved.history:
				if entry.round in [3,4]: entry.round -= 2
		for key in ["gear","flags","claim","carry"]:
			if not saved.has(key): saved[key] = game.s[key]
		saved.powers = saved.get("powers",[]).map(func(id): return int(id))
		if saved.has("trace"): saved.trace = saved.trace.map(func(id): return int(id))
		saved.round = int(saved.round)
		saved.ids = saved.ids.map(func(id): return int(id))
		game.s = saved
		difficulty = game.level()
		if saved.has("market") and saved.get("market_version",0)!=game.Market.VERSION:
			saved.erase("market")
			game.Market.open(game)
		if not progress.has("records"): records.begin(saved)
		running = true
	if DisplayServer.get_name()!="headless":
		music.select(screen,previous,game,music_volume)
		if not OS.has_feature("web"):
			get_tree().auto_accept_quit = false
			get_window().close_requested.connect(close_game,CONNECT_ONE_SHOT)

func close_game():
	# Let the mixer finish releasing the loop before shutting down.
	music.set_process(false)
	for voice in music.players.values(): voice.stop()
	player.stop()
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()

func set_language(index:int):
	lang = index
	get_window().title = t("window_title")

func t(key):
	return words[key][lang]

func showing_unlock():
	return not notices.is_empty() and screen=="" and timer<=0 and victory_timer<=0

func _draw():
	targets.clear()
	booth.paint(self)

func punch_age() -> float:
	return maxf(0,IMPACT_TIME+payout.dice_time+payout.duration+PUNCH_TIME-timer)

func roll_time_left() -> float:
	return clampf(timer-PUNCH_TIME-payout.duration-REVEAL_TIME,0,ROLL_TIME) if payout.dice_time>0 else 0.0

func _process(delta):
	if screen in ["boss_intro","market"] and motion:
		if screen=="boss_intro":
			var cue = [0.69,0.91,0.98,0.81][int(game.s.round)/4]
			if intro_time<cue and intro_time+delta>=cue:
				player.effect(["snap","stamp","spin","chips"][int(game.s.round)/4],volume)
		intro_time += delta
		queue_redraw()
	if victory_timer>0 and timer<=0:
		var elapsed = VICTORY_TIME-victory_timer
		if elapsed<0.48 and elapsed+delta>=0.48:
			player.effect("stamp",volume)
		victory_timer = maxf(0,victory_timer-delta)
		queue_redraw()
		return
	if showing_unlock(): return
	if award_time>0 and timer<=0 and screen=="":
		award_time = maxf(0,award_time-delta)
		queue_redraw()
	if motion and screen=="home":
		marquee += delta
		if marquee>=0.46:
			marquee = fmod(marquee,0.46)
			booth.lamp_phase = 1-booth.lamp_phase
			queue_redraw()
	if deal_time>0:
		deal_time = maxf(deal_time-delta,0)
		queue_redraw()
	# Let the final punch finish before filling the holes. Selection stays live.
	if gold_timer>0 and timer<=0:
		gold_timer = maxf(gold_timer-delta,0)
		queue_redraw()
	if timer>0 or spin>0:
		var old = timer
		var rolling = roll_time_left()
		timer = maxf(timer-delta,0)
		spin = maxf(spin-delta,0)
		if rolling>0 and ceili(rolling*9)!=ceili(roll_time_left()*9):
			player.effect("tick",volume)
		var index = payout.index(timer-PUNCH_TIME)
		if index>=0:
			var impact = PUNCH_TIME+payout.duration-(index+0.58)*payout.interval
			if old>impact and timer<=impact:
				var beat = payout.steps[index]
				player.effect("stamp" if beat.caption=="tax" else "boost" if beat.badge else "chips" if beat.effects else "tick",volume)
		if game.s.history and game.s.history[-1].pay>0 and old>0.20 and timer<=0.44 and int(old*21)!=int(timer*21):
			player.effect("tick",volume)
		if old>0.42 and timer<=0.42 and game.s.history[-1].pay>0:
			player.effect("coin",volume)
		if old>0.15 and timer<=0.15 and game.s.score>=game.s.goal and prior_score<game.s.goal:
			player.effect("bell",volume)
		queue_redraw()

func hit(pos):
	for id in targets:
		if targets[id].has_point(pos): return id
	return ""

func _input(event):
	if screen=="wall" and wall.input_event(self,event): return
	var click = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var skip_key = event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
	if victory_timer>0 and timer<=0:
		if click or skip_key or (event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE):
			victory_timer = 0
			queue_redraw()
		return
	if timer>0 and (click or skip_key):
		timer = 0
		queue_redraw()
		return
	if event is InputEventMouseMotion:
		var next = hit(event.position)
		if next!=hover:
			hover = next
			keyboard = false
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hover else Input.CURSOR_ARROW)
			queue_redraw()
	elif click:
		keyboard = false
		action(hit(event.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		keyboard = true
		keypress(event.keycode)
		queue_redraw()

func keypress(key):
	if showing_unlock():
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_ESCAPE]: action("dismiss_unlock")
		return
	if key==KEY_L:
		action("lang")
		return
	if timer>0 or (spin>0 and key not in [KEY_ENTER,KEY_KP_ENTER]): return
	if screen=="reset" and key==KEY_ESCAPE:
		action("cancel_reset")
		return
	if screen=="market" and key==KEY_ESCAPE:
		action("leave_market")
		return
	if screen=="" and game.s.has("review"):
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: action("accept_hit")
		elif key==KEY_R: action("rewind")
		return
	if screen=="boss_intro" and key in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
		action("face_boss")
		return
	if screen=="wall":
		match key:
			KEY_ESCAPE: action("back")
			KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_TAB:
				var delta = {KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-5,KEY_DOWN:5,KEY_TAB:1}[key]
				prizes.selected = posmod(prizes.selected+delta,40)
				wall.focus(prizes.selected)
				queue_redraw()
			KEY_ENTER,KEY_KP_ENTER: action("unlock_node" if prizes.can_buy(prizes.selected) else "equip")
			KEY_EQUAL,KEY_PLUS: action("plus")
			KEY_MINUS: action("minus")
		return
	if screen!="" or game.s.phase in ["won","lost"]:
		if targets.is_empty(): return
		if key==KEY_ESCAPE or (screen=="receipt" and key==KEY_B) or (screen=="help" and key in [KEY_H,KEY_F1]):
			if screen in ["receipt","help","settings","confirm","gear","skills","records"]: action("back")
			elif screen=="shop": action("menu")
			elif screen=="swap": action("cancel")
			elif screen in ["tools","welcome"]: action("menu")
			elif screen=="home" and running: action("resume")
			elif screen=="": action("menu")
		elif key in [KEY_TAB,KEY_DOWN,KEY_RIGHT,KEY_UP,KEY_LEFT]:
			var ids = targets.keys()
			var step = -1 if key in [KEY_LEFT,KEY_UP] else 1
			hover = ids[posmod(ids.find(hover)+step,ids.size())]
		elif key in [KEY_ENTER,KEY_KP_ENTER]:
			if screen=="tools" and not targets.has(hover):
				action("tool0")
			elif screen=="shop" and not targets.has(hover):
				hover = targets.keys()[0]
			else:
				action(hover if targets.has(hover) else targets.keys()[0])
		return
	hover = ""
	match key:
		KEY_H,KEY_F1: action("help")
		KEY_T: if game.s.get("powers",[]) and game.s.phase=="play": action("skills")
		KEY_G: if not game.s.tutorial: action("gear")
		KEY_B: action("receipt" if targets.has("receipt") else "lastbon")
		KEY_TAB: ticket = (ticket+1)%3
		KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN:
			var step = -1 if key in [KEY_LEFT,KEY_UP] else 1
			if game.s.phase=="keep":
				ticket = posmod(ticket+step,3)
			elif key in [KEY_LEFT,KEY_RIGHT]:
				selected += posmod(selected%3+step,3)-selected%3
			else:
				selected = posmod(selected+3*step,9)
		KEY_Q,KEY_E: action(("left" if key==KEY_Q else "right")+str(ticket))
		KEY_ESCAPE: action("undo" if game.available()<game.s.turns else "menu")
		KEY_SPACE: action("collect")
		KEY_ENTER,KEY_KP_ENTER: action("punch" if game.s.phase=="play" else "keep"+str(ticket))

func save_settings():
	if persistent:
		Storage.save_file("settings.json",{"lang":lang,"volume":volume,"music":music_volume,
			"motion":motion,"introduced":screen!="welcome"})

func save_progress():
	# The wallet and the exact run that earned it share a single commit.
	if persistent: Storage.save_file("progress.json",{"profile":prizes.data,"records":records.totals,"run":game.s if running else {}})

func save_run():
	running = game.s.phase in ["play","keep","shop"]
	prizes.settle(game.s)
	if motion and not game.s.tutorial and not running: award_time = 0.9
	save_progress()

func unlock(i):
	if not unlocked[i]:
		unlocked[i] = true
		notices.append(i)
		targets.clear()
		if persistent: Storage.save_file("tools.json",{"tools":unlocked})

func commit_hit(punched):
	if punched:
		var hits = game.s.history[-1].hits
		var pos = int(game.s.last)
		if unlocked[1]:
			if hits.size()>=5: unlock(2)
		elif pos%3!=2 and pos+1 in hits:
			unlock(1)
	records.record(game.s,punched)
	if motion and game.boss() and game.s.phase in ["keep","won"]:
		victory_timer = VICTORY_TIME
		targets.clear()
	if motion and game.s.phase=="keep": gold_timer = GOLD_TIME
	save_run()

func action(id:String):
	if not id or timer>0 or victory_timer>0 or (spin>0 and id!="punch"): return
	if id=="confirm":
		id = pending
	elif running and id in ["training","tool0","tool1","tool2"]:
		pending = id
		previous = screen
		screen = "confirm"
		hover = ""
		queue_redraw()
		return
	var i = int(id.right(1)) if id.right(1).is_valid_int() else 0
	var effect = "tick"
	var old_screen = screen
	if screen=="market" and id not in ["lang","menu","take_trade","leave_market","trade0","trade1","trade2"]: return
	if screen=="" and game.s.has("review") and id not in ["accept_hit","rewind","lang","menu"]: return
	if game.blind() and id in ["receipt","skills"]: return
	if screen=="boss_intro" and id not in ["face_boss","lang","menu"]: return
	match id:
		"dismiss_unlock":
			notices.clear()
			targets.clear()
			hover = ""
		"trade0","trade1","trade2":
			if screen!="market" or i>=game.s.market.size(): return
			trade_choice = i
		"take_trade","leave_market":
			if screen!="market" or (id=="take_trade" and trade_choice<0): return
			if not game.Market.choose(game.s,trade_choice if id=="take_trade" else -1): return
			screen = ""
			save_run()
		"accept_hit","rewind":
			if not game.Market.resolve(game,id=="rewind"): return
			if id=="rewind":
				save_progress()
				effect = "paper"
			else: commit_hit(true)
			targets.clear()
		"face_boss":
			if screen!="boss_intro": return
			game.s.erase("intro")
			screen = ""
			save_progress()
			effect = "paper"
		"wall":
			award_time = 0.0
			previous = screen
			screen = "wall"
			wall.dragging = false
			wall.focus(prizes.selected)
		"plus","minus":
			wall.move_zoom(0.15 if id=="plus" else -0.15)
			wall.focus(prizes.selected)
		"recenter":
			wall.zoom = 1.0
			wall.offset = Vector2.ZERO
		"unlock_node","equip":
			if screen!="wall": return
			var success = prizes.buy() if id=="unlock_node" else prizes.equip()
			if success:
				save_progress()
				effect = "bell" if id=="unlock_node" else "paper"
		"skills":
			previous = screen
			screen = "skills"
			skill_choice = -1
		"use_skill":
			if screen=="skills" and game.skill(skill_choice,ticket,selected):
				screen = previous
				save_run()
				effect = "paper"
		"reset_all":
			if screen!="settings": return
			reset_failed = false
			screen = "reset"
		"cancel_reset":
			if screen!="reset": return
			screen = "settings"
		"confirm_reset":
			if screen!="reset" or not persistent: return
			if Storage.reset_profile() and get_tree().reload_current_scene()==OK: return
			reset_failed = true
		"reset_intro":
			screen = "welcome"
			save_settings()
		"lang","volume","music","motion":
			if id=="lang": set_language(1-lang)
			if id=="volume": volume = (volume+25)%125
			if id=="music": music_volume = (music_volume+25)%125
			if id=="motion": motion = not motion
			save_settings()
		"help","settings","receipt","lastbon","records":
			previous = screen
			screen = id
			if id in ["receipt","lastbon"]:
				screen = "receipt"
				reviewing = id=="lastbon"
				if reviewing:
					if game.s.history.is_empty():
						screen = previous
						return
					history_index = game.s.history.size()-1
					receipt = game.s.history[history_index]
				else:
					receipt = game.preview(selected)
		"older","newer":
			history_index += -1 if id=="older" else 1
			history_index = clampi(history_index,0,game.s.history.size()-1)
			receipt = game.s.history[history_index]
		"back": screen = previous
		"menu": screen = "home"
		"resume":
			screen = "shop" if game.s.phase=="shop" else ""
			if game.s.has("market"):
				screen = "market"
				trade_choice = -1
				intro_time = 0.0
			if game.s.get("intro",false):
				screen = "boss_intro"
				intro_time = 0.0
		"gear","badge0","badge1","badge2","badge3","badge4","badge5":
			previous = screen
			screen = "gear"
		"cancel": screen = "shop"
		"offer0","offer1","offer2":
			if game.s.phase!="shop": return
			if game.s.gear.size()==6:
				offer = i
				replacement = -1
				screen = "swap"
			elif game.kiosk.buy(game,i):
				effect = "coin"
				save_run()
		"slot0","slot1","slot2","slot3","slot4","slot5":
			replacement = i
		"swap":
			if game.kiosk.buy(game,offer,replacement):
				effect = "coin"
				screen = "shop"
				save_run()
		"family","release","reroll","skipgift","proceed","purchase","duplicate","sell":
			var kept_two = game.s.get("shop",{}).has("second")
			if game.kiosk.perform(game,id):
				effect = "coin" if id in ["purchase","sell"] else "paper"
				if id=="proceed":
					records.deal(kept_two)
					screen = ""
					game.Market.open(game)
					if game.s.has("market"):
						trade_choice = -1
						intro_time = 0.0
						screen = "market"
					if game.boss():
						game.s.intro = true
						screen = "boss_intro"
						intro_time = 0.0
						effect = "bell"
				save_run()
		"new":
			difficulty = mini(difficulty,records.totals.difficulty)
			screen = "tools"
		"level0","level1","level2":
			if screen!="tools" or i>records.totals.difficulty: return
			difficulty = i
		"training","tool0","tool1","tool2","retry":
			if id=="retry":
				i = game.s.tool
				difficulty = game.level()
			if not unlocked[i]: return
			var tutorial = id=="training" or (id=="retry" and game.s.tutorial)
			game = Game.new()
			award_time = 0.0
			if not tutorial:
				game.start(i,randi(),prizes.active(),mini(difficulty,records.totals.difficulty))
				prizes.begin(game)
				records.begin(game.s)
			selected = 2
			ticket = 0
			notices.clear()
			screen = ""
			save_run()
		"undo":
			game.undo()
			effect = "paper"
		"punch","collect":
			notices.clear()
			if id=="punch":
				prior_score = game.s.score
				before = game.board()
				if motion: punch_preview = {} if game.blind() else game.preview(selected)
				if not game.punch(selected): return
				spin = 0.0
				player.effect("snap",volume)
				effect = ""
				var receipt_data = game.s.history[-1]
				if motion:
					payout.prepare(receipt_data,ROLL_TIME,REVEAL_TIME,game.punch_cues)
					timer = IMPACT_TIME+payout.dice_time+payout.duration+PUNCH_TIME
				elif prior_score<game.s.goal and game.s.score>=game.s.goal:
					effect = "bell"
			elif not game.collect(): return
			if game.s.has("review"): save_progress()
			else: commit_hit(id=="punch")
		_:
			if screen=="skills" and id.begins_with("skill_"):
				skill_choice = int(id.substr(6))
			elif screen=="wall" and id.begins_with("node"):
				prizes.selected = int(id.substr(4).trim_suffix("_name"))
				wall.focus(prizes.selected)
			elif id.begins_with("cell"):
				selected = i
				ticket = int(id[4])
			elif id.begins_with("left") or id.begins_with("right"):
				ticket = i
				direction = -1 if id.begins_with("left") else 1
				if not game.rotate_ticket(i,direction): return
				spin = 0.19 if motion else 0.0
				effect = "paper"
			elif id.begins_with("keep"):
				game.keep(i)
				if game.s.phase=="shop": screen = "shop"
				ticket = 1
				if not game.has(Skill.REMEMBER): selected = 2
				notices.clear()
				save_run()
				effect = "paper"
	if game.s.phase=="keep" and game.locked(): ticket = 0
	if motion and screen=="" and id in ["take_trade","leave_market","face_boss","proceed","training","tool0","tool1","tool2","retry","keep0","keep1","keep2"]:
		deal_time = 0.26
		effect = "paper"
	elif screen!="" or id=="punch" or spin>0 or not motion:
		deal_time = 0.0
	if game.s.phase!="keep" or not motion: gold_timer = 0
	if old_screen=="welcome" and screen!=old_screen: save_settings()
	if old_screen!=screen or screen=="shop":
		hover = ""
		targets.clear()
	if persistent and DisplayServer.get_name()!="headless": music.select(screen,previous,game,music_volume)
	if effect: player.effect(effect,volume)
	queue_redraw()
