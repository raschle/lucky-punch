extends SceneTree

const Game = preload("res://src/game.gd")
const Payout = preload("res://src/payout.gd")

func setup_deal(tool, stage):
	var game = Game.new()
	game.start(tool,21,[29])
	game.s.round = stage
	game.s.goal = 10000
	game.s.board = []
	for i in 3: game.s.board.append([1,2,3,4,5,6,7,8,9])
	return game

func _initialize():
	for tool in [1,2]:
		var g = setup_deal(tool,1)
		assert(g.preview(0).hits==[0])
		assert(g.punch(0))
		assert(g.preview(4).hits==([4,5] if tool==1 else [4,2,6,8]))
	var g = setup_deal(0,11)
	assert(g.boss()=="carousel" and not g.final_round())
	g.s.scraps=20
	var before = g.s.duplicate(true)
	assert(g.preview(0).pay==3 and g.s==before)
	assert(g.punch(0) and g.s.turns==2)
	assert(g.s.board[2]==[7,4,"cut",8,5,2,9,6,3])
	assert(g.s.board[1][0]=="cut")
	assert(g.skill(29,2,2) and g.s.board[2][2]==1)
	assert(g.rotate_ticket(2,-1))
	assert(g.punch(1) and g.s.board[2][5]=="cut" and g.s.turns==1)
	g = setup_deal(0,15)
	assert(g.boss()=="house" and g.final_round())
	g.s.board[0][0]="star"
	g.s.board[1][0]=2
	var preview = g.preview(0)
	assert(preview.lines[0].gross==3 and preview.lines[0].pay==1)
	assert(preview.pay==1+6+12 and g.punch(0))
	var trace = Payout.new()
	trace.prepare(g.s.history[-1],0.62,0.55)
	assert(trace.steps.filter(func(step): return step.caption=="tax").size()==1)
	assert(trace.steps[-1].subtotal+trace.steps[-1].value==preview.pay)
	g = setup_deal(0,2)
	g.s.gear=["one","gold"]
	g.s.board[0][0]="star"
	assert(g.preview(0).pay==4+6+12)
	g.s.left=1
	assert(g.preview(0).pay==12+6+12)
	assert(g.punch(0) and g.s.score==30)
	g = setup_deal(2,7)
	g.s.erase("length")
	assert(g.final_round() and g.preview(4).hits.size()==5)
	print("Carousel, repair, corner tax, tool activation, targeted bonuses and legacy finale OK")
	quit()
