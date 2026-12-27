extends SceneTree
const Game = preload("res://src/game.gd")

# Choose by minimum payout. With the blindfold, use only the two visible tickets.
func play(game, turns):
	while game.s.phase=="play":
		var best = -1
		var target = -1
		var rotation = []
		for move in (7 if turns and game.s.turns and not game.blind() else 1):
			game.undo()
			if move: game.rotate_ticket((move-1)/2,1 if move%2 else -1)
			for p in 9:
				var r = game.preview(p)
				if game.blind():
					var visible = game.board()
					visible[2].fill("empty")
					r = game.Rules.resolve(visible,p,0,1,false)
				if r.legal and r.pay>best:
					best = r.pay
					target = p
					rotation = game.staged.duplicate()
		game.staged = rotation
		assert(game.punch(target))
		if game.s.has("review"): game.Market.resolve(game,false)
		if game.s.score>=game.s.goal: game.collect()
	return game.s.phase=="keep"

func follow_up(game):
	for step in 2:
		var keep = 0
		if not game.locked():
			for i in [1,2]:
				if game.carry(i).count("bonus")>game.carry(keep).count("bonus"): keep = i
		game.keep(keep)
		assert(game.kiosk.perform(game,"proceed"))
		if not play(game,true): return false
	return true

func _initialize():
	var game = Game.new()
	var stats = {}
	for key in ["pass"]+game.Market.DEALS: stats[key] = [0,0,0,0,0,0,0,0,0,0]
	for stage in [4,8,12]:
		for i in 60:
			game.start(i%3,i)
			game.s.round = stage
			game.s.coins = 6
			game.s.gear = [] if "--bare" in OS.get_cmdline_user_args() else ["spring","corner","clean"]
			var kept = game.shuffled(i%6,game.random_source(23),stage-1)
			kept[i%9] = "bonus"
			game.generate(kept,i%6)
			var original = game.s
			var baseline = []
			for key in stats:
				game.undo()
				game.s = original.duplicate(true)
				if key!="pass":
					var choice = game.Market.candidate(game,key)
					if not choice: continue
					game.Market.apply_trade(game.s,choice)
				var tally = stats[key]
				tally[0] += 1
				if key!="pass":
					tally[8] += baseline[0]
					tally[9] += baseline[1]
				assert(game.opening_route())
				var start = game.s.duplicate(true)
				if play(game,false): tally[1] += 1
				game.s = start
				game.undo()
				var won = play(game,true)
				if key=="pass": baseline = [int(won and game.s.flags.presses==1),0]
				if not won: continue
				tally[2] += 1
				if game.s.flags.presses==1: tally[3] += 1
				tally[4] += game.s.coins-6
				if game.market_reward(): tally[7]+=1
				if follow_up(game):
					if key=="pass": baseline[1]=1
					tally[5] += 1
					tally[6] += game.s.coins-6
	print("Eligible, no-turn clears, clears, instant, net coins, three clears, three-round coins, double bonus, paired pass instant, paired pass three ",stats)
	quit()
