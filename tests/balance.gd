extends SceneTree

const Game = preload("res://src/game.gd")

# Compare identical seeds, tools, keep choices and shopping policies without turning.
func _initialize():
	for shopping in [false,true]:
		for risk in [false,true]:
			var g = Game.new()
			var clears = []
			clears.resize(g.campaign.goals.size())
			clears.fill(0)
			var wins = [0,0,0]
			var dice = 0
			var solo = 0
			for tool in 3:
				for seed_id in 20:
					g.start(tool,seed_id)
					while g.s.phase in ["play","keep","shop"]:
						match g.s.phase:
							"play":
								var best = -1
								var pick = -1
								for p in 9:
									var r = g.preview(p)
									var value = (r.pay+r.high)*0.5 if risk else r.pay
									if r.legal and value>best:
										best = value
										pick = p
								assert(pick>=0)
								g.punch(pick)
								var receipt = g.s.history[-1]
								if receipt.rolls:
									dice += 1
									if receipt.pay>=g.s.goal: solo += 1
								if g.s.score>=g.s.goal:
									clears[g.s.round] += 1
									g.collect()
							"keep": g.keep(seed_id%3)
							"shop":
								if g.s.shop.free:
									if shopping: g.kiosk.buy(g,0,0)
									else: g.kiosk.perform(g,"skipgift")
								if shopping:
									for i in [2,1,0]: g.kiosk.buy(g,i,seed_id%6)
								g.kiosk.perform(g,"proceed")
					if g.s.phase=="won": wins[tool] += 1
			print("shop=",shopping," midpoint=",risk," wins by tool=",wins," clears=",clears," dice presses covering quota=",solo,"/",dice)
	quit()
