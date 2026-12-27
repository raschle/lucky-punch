extends SceneTree
const Main = preload("res://main.tscn")
const Game = preload("res://src/game.gd")
const Market = preload("res://src/market.gd")
func _initialize(): run.call_deferred()

func launch():
	var c = Main.instantiate()
	root.add_child(c)
	c.volume = 0
	c.motion = false
	return c

func run():
	if not OS.get_user_data_dir().begins_with("/tmp/gl-profile-"):
		quit(1)
		return
	var g = Game.new()
	g.start(0,54)
	Market.open(g)
	assert(not g.s.has("market"))
	g.s.round = 4
	g.s.coins = 1
	assert(not Market.candidate(g,"time"))
	g.s.coins = 2
	assert(Market.candidate(g,"time"))
	g.s.board = [[3,5,5,5,5,5,5,5,5],[5,5,5,5,5,5,5,5,5],[5,5,5,5,5,5,5,5,5]]
	g.s.goal = 50
	var clean = g.s.duplicate(true)
	var fake = Market.candidate(g,"fake")
	assert(fake and g.s==clean)
	Market.apply_trade(g.s,fake)
	assert(g.s.board[1].count("void")+g.s.board[2].count("void")==2)
	assert(g.rotate_ticket(0,1))
	var spot = 0
	while g.preview(spot).void: spot+=1
	assert(g.preview(spot).pay==(37 if spot==2 else 39))
	for i in 3:
		if not g.preview(i).void and i!=2:
			spot = i
			break
	assert(g.punch(spot))
	for i in 3:
		var restored = g.carry(i)
		assert(not restored.has("void") and restored[spot]=="bonus")
		assert(restored[2]==(3 if i==0 and spot!=2 else 5) or spot==2)
	g.s = clean.duplicate(true)
	Market.apply_trade(g.s,{"id":"double"})
	assert(g.s.left==3 and g.s.turns==1 and g.preview(1).pay==15)
	assert(g.punch(1) and g.preview(4).pay==15)
	assert(g.rotate_ticket(0,1) and g.preview(4).pay==30)
	assert(g.punch(4) and g.s.score==45 and g.preview(8).pay==15)
	g.s = clean.duplicate(true)
	g.s.goal = 45
	Market.apply_trade(g.s,{"id":"double"})
	assert(g.punch(1) and g.rotate_ticket(0,1))
	assert(g.rotate_ticket(0,-1) and g.preview(4).pay==15)
	assert(g.rotate_ticket(0,1) and g.punch(4))
	assert(g.market_reward()==2 and g.reward()==6 and g.collect() and g.s.coins==8)
	g.s = clean.duplicate(true)
	g.s.goal = 15
	Market.apply_trade(g.s,{"id":"double"})
	assert(g.punch(1) and g.rotate_ticket(0,1) and g.punch(4))
	assert(g.market_reward()==0)
	g.s = clean.duplicate(true)
	g.s.turns = 1
	assert(not Market.candidate(g,"double"))
	g.s = clean.duplicate(true)
	g.s.powers = [9]
	Market.apply_trade(g.s,{"id":"curse","spots":[0]})
	assert(g.preview(0).pay==40 and g.carry(0)[0]==3)
	for i in 3:
		g.s.score = g.s.goal
		assert(g.collect())
		assert(g.locked()==(i<2))
		assert(g.market_reward()==(2 if i==2 else 0))
		if i<2:
			g.keep(2)
			assert(not g.s.has("first_keep"))
			g.keep(0)
			assert(not g.locked())
			g.keep(1)
			assert(g.s.shop.family==0 and g.s.shop.has("second"))
			assert(g.kiosk.perform(g,"proceed"))
	g = Game.new()
	g.start(0,27)
	g.s.round = 4
	g.s.coins = 5
	Market.apply_trade(g.s,{"id":"blind"})
	assert(g.s.coins==8 and g.blind() and g.punch(0) and not g.blind())
	var c = launch()
	c.action("tool0")
	g = c.game
	g.s.round = 3
	g.s.score = g.s.goal
	c.action("collect")
	c.action("keep1")
	c.action("skipgift")
	c.action("proceed")
	assert(c.screen=="market" and g.s.market.size()>=1)
	var offers = JSON.parse_string(JSON.stringify(g.s.market))
	c.free()
	c = launch()
	c.action("resume")
	assert(c.screen=="market" and c.game.s.market==offers)
	g = c.game
	g.s.coins = 2
	g.s.market = [{"id":"time"}]
	g.s.left = 1
	g.s.goal = 10000
	g.s.board[0][4]="die"
	g.s.board[1][4]=5
	g.s.board[2][4]=3
	c.action("trade0")
	c.action("take_trade")
	assert(g.s.coins==0)
	c.action("right0")
	c.action("cell04")
	c.action("punch")
	assert(g.s.has("review") and g.s.review.outcome=="lost" and c.records.totals.losses==0)
	var score = g.s.score
	c.free()
	c = launch()
	c.action("resume")
	c.action("rewind")
	g = c.game
	assert(g.s.history.is_empty() and g.s.coins==0 and g.s.left==1 and g.staged[0]==1)
	c.action("cell04")
	c.action("punch")
	assert(g.s.score==score and not g.s.has("review") and c.records.totals.losses==1 and c.records.totals.punches==1)
	c.action("retry")
	g = c.game
	g.s.coins = 6
	Market.apply_trade(g.s,{"id":"time"})
	g.s.goal = 1
	g.s.left = 1
	g.s.board[0][2]=5
	g.s.board[1][2]=5
	g.s.board[2][2]=5
	c.action("punch")
	assert(g.s.review.outcome=="keep")
	c.action("accept_hit")
	assert(g.s.phase=="keep" and c.records.totals.punches==2)
	print("Market effects, curse with Carbon Copy, replay, terminal decisions and save OK")
	quit()
