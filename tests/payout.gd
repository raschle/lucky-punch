extends SceneTree
const Game = preload("res://src/game.gd")
const Payout = preload("res://src/payout.gd")

func _initialize():
	var g = Game.new()
	var show = Payout.new()
	g.start(0,10)
	g.s.board = [[5,5,5,5,5,5,5,5,5],["x2",5,5,5,5,5,5,5,5],["x3",5,5,5,5,5,5,5,5]]
	g.s.gear = ["fine","gold","opposite","shift","corner","mill"]
	g.s.flags = {"wins":2,"presses":2}
	g.s.scraps = 20
	g.s.round = 7
	g.s.goal = 10000
	assert(g.punch(0))
	var r = g.s.history[-1]
	for id in g.s.gear: assert(r.effects.has(id))
	assert(r.lines.size()==3 and r.lines[2].pos==9)
	var before = r.duplicate(true)
	show.prepare(r,0.62,0.55,g.punch_cues)
	assert(show.steps[0].effects=={"corner":"+$3","fine":"+$10"})
	assert(show.steps[1].effects.is_empty() and show.steps[2].effects.is_empty())
	assert(show.steps[3].effects=={"gold":"×2"})
	assert(show.steps[4].effects=={"shift":"×2"})
	assert(show.steps[6].effects.has("opposite") and show.steps[-2].effects.has("mill"))
	assert(r==before)
	assert(r.lines[0].sources==[1,2,-1,-1])
	assert(show.steps[0].tickets==[0])
	assert(show.steps[0].value==18 and show.steps[1].value==36)
	assert(show.steps[4].value==432 and show.steps[5].value==216)
	assert(show.steps[6].subtotal==216)
	assert(show.steps[-1].value+show.steps[-1].subtotal==r.pay)
	g.s.board = [["void",5,5,5,5,5,5,5,5],["die",5,5,5,5,5,5,5,5],["bonus",5,5,5,5,5,5,5,5]]
	g.s.gear = ["insurance"]
	assert(g.punch(0))
	show.prepare(g.s.history[-1],0.62,0.55)
	assert(show.steps.is_empty() and show.duration==0 and show.dice_time==0)
	assert(g.s.history[-1].effects.has("insurance"))
	check_receipts()
	print("Payout trace, chained spots, stacked extras, mill, tax and void OK")
	quit()


# Stress the trace with combinations beyond the normal six-slot limit.
func check_receipts():
	var g = Game.new()
	var show = Payout.new()
	for seed_id in 32:
		g.start(0,seed_id,range(40))
		g.s.round = [3,7,11,15,5][seed_id%5]
		g.s.gear = g.kiosk.catalog.keys()
		g.s.scraps = 30
		g.s.claim = 10
		g.s.goal = 10000000
		g.s.turns = 4
		g.s.second_double = true
		g.s.board = [g.shuffled(seed_id%8,g.random_source(0)),g.shuffled(4,g.random_source(1)),g.shuffled(3,g.random_source(2))]
		for j in 3:
			if g.s.phase!="play": break
			g.rotate_ticket(j,1)
			for k in 9:
				var pos = (j+seed_id+k)%9
				if not g.preview(pos).legal: continue
				var expected = g.preview(pos,g.roll_source())
				expected.erase("board")
				assert(g.punch(pos))
				var actual = g.s.history[-1]
				for key in expected: assert(actual[key]==expected[key],str(key))
				show.prepare(actual,0.62,0.55,g.punch_cues)
				break
