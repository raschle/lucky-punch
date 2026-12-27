extends SceneTree
const Game = preload("res://src/game.gd")
func _initialize():
	var g = Game.new()
	var badges = [[4,34],[9,14],[19,24],[29,39]]
	for run_id in 48:
		var powers = badges[run_id%4].duplicate()
		for i in 8: powers.append_array([5*i,5*i+1,5*i+2+(run_id/4+i)%2])
		g.start(run_id%3,run_id,powers)
		for stage in g.campaign.goals.size():
			var route = g.opening_route()
			assert(route,"No solution %d/%d"%[run_id,stage])
			for i in 3:
				if route[i]: assert(g.rotate_ticket(i,route[i]))
			while g.s.phase=="play":
				var best = -1
				var pick = -1
				for p in 9:
					var option = g.preview(p)
					if option.legal and option.pay>best:
						best = option.pay
						pick = p
				assert(pick>=0 and g.punch(pick))
				if g.s.phase=="play" and g.s.score>=g.s.goal: g.collect()
			assert(g.s.phase!="lost","Lost %d/%d"%[run_id,stage])
			if not g.final_round():
				g.keep(run_id%3)
				if g.s.phase=="keep": g.keep((run_id+1)%3)
				if g.s.shop.free: g.kiosk.buy(g,0)
				for i in [2,1,0]: g.kiosk.buy(g,i,run_id%6)
				assert(g.kiosk.perform(g,"proceed"))
		assert(g.s.phase=="won")
	print("48 campaigns with permanent skills, all eight badges and kiosk upgrades OK")
	quit()
