extends SceneTree
const Game = preload("res://src/game.gd")

# Use the same seeds, tools and keep policy across all levels. No shopping.
func _initialize():
	var g = Game.new()
	for level in 3:
		var turns = 0
		var instant = 0
		var adjusted = 0
		var coins = 0
		var special = 0
		for seed_id in 18:
			g.start(seed_id%3,seed_id,[],level)
			for stage in 16:
				var route = g.opening_route()
				assert(route, str([level,seed_id,stage]))
				if route!=[0,0,0]: turns+=1
				if g.s.get("relief",false): adjusted+=1
				if g.s.ids.any(func(id): return id>=Game.SILVER): special+=1
				for i in 3:
					if route[i]: assert(g.rotate_ticket(i,route[i]))
				while g.s.phase=="play":
					var best = -1
					var spot = -1
					for p in 9:
						var r = g.preview(p)
						if r.legal and r.pay>best:
							best = r.pay
							spot = p
					assert(spot>=0 and g.punch(spot))
					if g.s.score>=g.s.goal: g.collect()
				if g.s.flags.presses==1: instant+=1
				if stage<15:
					g.keep(seed_id%3)
					if g.s.shop.free: g.kiosk.perform(g,"skipgift")
					assert(g.kiosk.perform(g,"proceed"))
			assert(g.s.phase=="won")
			coins+=g.s.coins
		print("Level ",level," / 288 rounds: turned ",turns,", instant ",instant,", relief ",adjusted,", special ",special,", coins ",coins)
	quit()
