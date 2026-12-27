extends SceneTree
const Game = preload("res://src/game.gd")
func _initialize():
	var turning = OS.has_environment("TURN_TEST")
	var full = [0,1,2,5,6,7,10,11,13,15,16,17,20,21,22,25,26,27,30,31,32,35,36,37]
	var variants = {"base":[],"dice":[15,16,17,19],"cash":[20,21,22,24],"strong":full+[4,34],"lucky":full+[14,19]}
	for name in variants:
		if OS.has_environment("BUILD_TEST") and OS.get_environment("BUILD_TEST")!=name: continue
		var g = Game.new()
		var wins = 0
		var rounds = 0
		var coins = 0
		var first = 0
		var solo = 0
		var safety = 0
		var halfway = 0
		var early = 0
		var instant = 0
		var tools = [0,0,0]
		for i in 60:
			g.start(i/20,i%20,variants[name])
			while g.s.phase in ["play","keep","shop"]:
				if g.s.phase=="keep":
					g.keep(i%3)
					continue
				if g.s.phase=="shop":
					if g.s.shop.free: g.kiosk.buy(g,0,0)
					for slot in [2,1,0]: g.kiosk.buy(g,slot,i%6)
					assert(g.kiosk.perform(g,"proceed"))
					continue
				var best = -1
				var choice = -1
				var plan = [0,0,0]
				for move in (7 if turning and g.s.turns>0 else 1):
					g.undo()
					if move: g.rotate_ticket((move-1)/2,1 if move%2 else -1)
					for pos in 9:
						var r = g.preview(pos)
						if r.legal and r.pay>best:
							best = r.pay
							choice = pos
							plan = g.staged.duplicate()
				g.staged = plan
				var opening = not g.s.flags.has("presses")
				if opening:
					first += 1
					if g.s.round<8: early += 1
					if g.s.get("relief",false): safety += 1
				var before = g.s.coins
				assert(g.punch(choice))
				if g.s.score>=g.s.goal:
					if g.s.round==7: halfway += 1
					if opening:
						solo += 1
						if g.s.round<8:
							instant += 1
							tools[g.s.tool] += 1
					rounds += 1
					if g.s.phase=="play": g.collect()
					coins += g.s.coins-before
			if g.s.phase=="won": wins += 1
		print("first 8: ",halfway,"/60; single ",instant,"/",early," tools ",tools," ",name," turning=" ,turning," wins ",wins,"/60; clears ",rounds,"; single punch ",solo,"/",first,"; income/clear ",snappedf(float(coins)/rounds,0.01)," fallback ",safety)
	quit()
