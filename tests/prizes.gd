extends SceneTree
const Game = preload("res://src/game.gd")
const Prizes = preload("res://src/prizes.gd")
const Rules = preload("res://src/rules.gd")

func _initialize():
	var pr = Prizes.new()
	var g = Game.new()
	pr.settle(g.s)
	assert(pr.data.wallet==0)
	g.start(0,123)
	pr.begin(g)
	for r in g.campaign.goals.size():
		g.s.round=r
		g.s.phase="won" if g.final_round() else "keep"
		pr.settle(g.s)
		pr.settle(g.s)
		if r==3: assert(pr.data.wallet==6)
	assert(pr.data.wallet==24)
	for i in 2:
		g.start(0,123)
		pr.begin(g)
		g.s.phase="lost"
		pr.settle(g.s)
		assert(pr.data.wallet==25)
	pr.selected=4
	assert(not pr.buy())
	pr.data.wallet = 200
	for i in 40:
		pr.selected=i
		assert(pr.buy() and not pr.buy())
	assert(pr.data.badges.size()==2 and pr.data.forks.size()==8)
	assert(not pr.equip())
	pr.selected=4
	assert(pr.equip())
	pr.selected=39
	assert(pr.equip())
	pr.selected=22
	pr.equip()
	pr.selected=17
	pr.equip()
	assert(17 in pr.path(19) and 18 not in pr.path(19))
	assert(22 in pr.path(24) and 23 not in pr.path(24))
	var other = Prizes.new()
	other.restore(JSON.parse_string(JSON.stringify(pr.data)))
	assert(other.active().size()==26 and 17 in other.active() and 18 not in other.active())
	assert(39 in other.active() and not other.can_buy(0))
	var skills = other.active()+[29,14,19]
	g.start(0,23,skills)
	assert(g.s.coins==1 and g.s.scraps==3 and g.s.board[0][2]=="bonus")
	g.s.board = [[5,5,5,5,5,5,5,5,5],["die",3,5,5,5,5,5,5,5],["bonus","bonus",5,5,5,5,5,5,"void"]]
	g.s.goal=1000
	var demo = Game.new()
	demo.start(0,23,[Prizes.Skill.PEEK])
	demo.s.board = [[5,5,5,5,5,5,5,5,5],["die","die",5,5,5,5,5,5,5],["die",5,5,5,5,5,5,5,5]]
	var formula = demo.preview(0).formula
	assert(formula.count("[1–4]")==1 and formula.count("[")==2)
	assert(demo.rotate_ticket(0,1) and demo.preview(0).formula==formula)
	assert(demo.punch(0))
	assert(formula.contains("[%d]"%demo.s.history[-1].rolls[0].factor))
	assert(demo.preview(1).formula.contains("[1–4]"))
	var peek = g.preview(0)
	assert(peek.pay==peek.high and peek.pay>=10)
	assert(g.skill(16,0,0) and not g.skill(16,0,0))
	peek = g.preview(0)
	assert(g.punch(0) and g.s.score==peek.pay and g.s.coins==2)
	assert(g.carry(2)[1]=="aged")
	g.s.scraps=10
	assert(g.skill(29,0,0) and g.s.board[0][0]==5)
	assert(g.skill(39,2,8) and g.s.coins==0)
	g.s.score=1000
	var preview_shop = g.peek_shop()
	assert(g.collect())
	g.keep(0)
	assert(g.s.phase=="keep")
	g.keep(1)
	assert(g.s.shop.offers==preview_shop and g.s.shop.second and g.s.shop.cost==0)
	var second=g.s.shop.second
	var family=g.s.shop.family_choice
	assert(g.kiosk.perform(g,"family") and g.s.shop.family_choice!=family)
	assert(g.kiosk.perform(g,"proceed") and g.s.board[1]==second)
	assert(g.kiosk.ticket_price(g)==1)
	g.start(0,13,[0,2,37,38])
	g.s.coins=2
	assert(g.skill(38,0,0) and g.s.turns==3)
	assert(g.skill(37,0,0) and g.s.turns==2)
	g.s.board=[[5,5,5,5,5,5,5,5,5],[5,5,5,5,5,5,5,5,5],[5,5,5,5,5,5,5,5,5]]
	assert(g.rotate_ticket(1,1) and g.preview(0).pay==20)
	var hits=Rules.resolve(g.s.board,1,0,1,false,null,{"powers":[4,34],"turned":true})
	assert(hits.hits.size()==2)
	var next=Rules.resolve(g.s.board,0,0,1,false,null,{"powers":[4,34],"flags":hits.flags,"turned":true})
	assert(next.hits.size()==2)
	print("40 purchases, wallet, saves, forks, badges, dice, trades, shop and two retained tickets OK")
	quit()
