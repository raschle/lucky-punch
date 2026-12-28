extends RefCounted

const DEALS = ["double","blind","fake","time","curse"]
const CURSE_ROUNDS = 3
const TIME_COST = 2
const BLIND_COINS = 3
const CASH_BONUS = 8
const PAYOUT_BONUS = 2
const VERSION = 2

# Use the same layout for every offer and on reload. Never redeal to make
# a trade work. The untouched board is always available by walking away.
static func open(game):
	var s = game.s
	if s.tutorial or s.round not in [4,8,12] or s.has("market") or s.has("deal"): return
	s.market_version = VERSION
	s.market = []
	var pool = DEALS.duplicate()
	var rng = game.random_source(833)
	while pool and s.market.size()<3:
		var key = pool.pop_at(rng.randi_range(0,pool.size()-1))
		var choice = candidate(game,key)
		if choice: s.market.append(choice)

static func candidate(game,key):
	var current = game.s
	var rng = game.random_source(837+DEALS.find(key))
	var choice = {"id":key,"spots":[]}
	if key=="time" and current.coins<TIME_COST: return {}
	if key in ["blind","time"]: return choice
	var slots = []
	if key=="fake":
		for i in [1,2]:
			for p in 9:
				if str(current.board[i][p]).is_valid_float(): slots.append(i*9+p)
		if slots.size()<2: return {}
	elif key=="curse":
		for p in 9:
			if str(current.board[0][p]).is_valid_float(): slots.append(p)
		if not slots: return {}
	elif key!="double" or current.left<2 or current.turns<2: return {}
	for attempt in (1 if key=="double" else mini(6,slots.size())):
		if key=="fake":
			var a = rng.randi_range(0,slots.size()-1)
			choice.spots = [slots[a],slots[(a+1+rng.randi_range(0,slots.size()-2))%slots.size()]]
		elif key=="curse": choice.spots = [slots[attempt]]
		game.s = current.duplicate(true)
		apply_trade(game.s,choice)
		var safe = not game.opening_route().is_empty()
		# Keep windfalls that need a rotation or a lucky roll.
		if safe and key in ["fake","curse"]:
			for p in 9:
				if game.preview(p).pay>=game.s.goal:
					safe = false
					break
		game.s = current
		if safe: return choice
	return {}

static func choose(s,index:int) -> bool:
	if not s.has("market") or index < -1 or index>=s.market.size(): return false
	if index>=0:
		var choice = s.market[index]
		if choice.id=="time" and s.coins<TIME_COST: return false
		apply_trade(s,choice)
	s.erase("market")
	return true

static func apply_trade(s,choice):
	s.deal = choice.id
	match choice.id:
		"double":
			s.turns -= 1
			s.second_double = true
		"blind": s.coins += BLIND_COINS
		"time": s.coins -= TIME_COST
		"fake","curse":
			s.paper = s.board.duplicate(true)
			if choice.id=="curse":
				s.board[0][int(choice.spots[0])] = "x4"
				s.lock_until = int(s.round)+CURSE_ROUNDS-1
			else:
				for card in s.board:
					for p in 9:
						if str(card[p]).is_valid_float(): card[p] += CASH_BONUS
				for spot in choice.spots:
					s.board[int(spot)/9][int(spot)%9] = "void"

# A time-machine punch is provisional. Keep a single snapshot without
# copying the whole receipt log into the saved game.
static func snapshot(s,staged):
	var previous = s.duplicate()
	previous.erase("history")
	return {"state":previous.duplicate(true),"turns":staged.duplicate()}

static func resolve(game,rewind:bool):
	var s = game.s
	if not s.has("review"): return false
	var review = s.review
	if rewind:
		s.history.pop_back()
		game.s = review.state
		game.s.round = int(game.s.round)
		game.s.ids = game.s.ids.map(func(id): return int(id))
		game.s.powers = game.s.get("powers",[]).map(func(id): return int(id))
		game.s.history = s.history
		game.s.erase("deal")
		game.staged = review.turns.map(func(v): return int(v))
	else:
		s.phase = review.outcome
		s.erase("review")
	return true
