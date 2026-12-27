extends SceneTree
const Game = preload("res://src/game.gd")
const Rules = preload("res://src/rules.gd")
const Storage = preload("res://src/storage.gd")

func _initialize():
	var g = Game.new()
	g.start(0,1234)
	var cards = [[5,5,5,5,5,5,5,5,5],["die","bomb","bomb","void","star","crown","empty","empty","empty"],["x2",3,3,"bomb",3,3,3,3,3]]
	g.s.board = cards
	var before = g.s.duplicate(true)
	var r = g.preview(0)
	assert(r.pay==10 and r.high==40 and g.s==before)
	assert(g.preview(3).hits==[3])
	r = g.preview(4)
	assert(r.hits.size()==7 and r.power==2)
	assert(Rules.resolve(cards,2,1,1,false).hits.size()==7)
	assert(Rules.neighbors(2,"office").is_empty())
	assert(Rules.neighbors(4,"diagonal")==[0,2,6,8])
	assert(Rules.resolve([[25],["cut"],["empty"]],0,0,1,true).pay==12)
	Storage.save_file("campaign-test.json",g.s)
	var restored = Game.new()
	restored.s = Storage.load_file("campaign-test.json")
	assert(g.punch(0) and restored.punch(0))
	assert(g.s.score==restored.s.score and g.s.score>=10 and g.s.score<=40)
	assert(g.punch(4) and g.s.power==2)
	assert(g.preview(6).pay==16)
	var families = {}
	var needs_turn = 0
	var relief = 0
	for tool in 3:
		for run_id in 20:
			g.start(tool,run_id)
			for round_id in g.campaign.goals.size():
				assert(g.s.round==round_id)
				if g.s.get("relief",false): relief += 1
				var route = g.opening_route()
				assert(route and g.staged==[0,0,0],str([tool,run_id,round_id,g.s.board]))
				if route!=[0,0,0]:
					assert(round_id!=3)
					needs_turn += 1
				for ticket in 3:
					if route[ticket]: assert(g.rotate_ticket(ticket,route[ticket]))
				for id in g.s.ids: families[id]=true
				if round_id==3: assert(not g.rotate_ticket(0,1))
				if round_id==7: assert(g.boss()=="tax")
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
				if not g.final_round():
					assert(g.s.phase=="keep")
					var card = g.carry(run_id%3)
					g.keep(run_id%3)
					if g.s.shop.free: assert(g.kiosk.perform(g,"skipgift"))
					assert(g.kiosk.perform(g,"proceed"))
					assert(g.s.board[0]==card)
			assert(g.s.phase=="won" and g.s.coins>=28)
	assert(families.size()==g.campaign.families.size())
	assert(needs_turn>0)
	print("60 campaign runs OK, conservative strategy turned in ",needs_turn,"/960 rounds, adjusted ",relief)
	quit()
