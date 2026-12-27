extends RefCounted

const Skill = preload("res://src/prizes.gd").Skill

const DIE_MAX = 4
const BONUS_FACTOR = 3

static func die_value(raw,skills,first,loaded):
	if loaded and raw==1: return DIE_MAX
	if first and Skill.SAFE in skills: return maxi(2,raw)
	if first and Skill.WIND in skills and raw==3: return 4
	return raw

static func printed_cash(amount:int, gear:Array) -> int:
	return amount*2 if "big" in gear and amount<=5 else amount

static func printed(v) -> bool:
	return str(v) not in ["bonus","aged","cut","empty"]

static func legal(cards:Array, p:int) -> bool:
	for card in cards:
		if printed(card[p]):
			return true
	return false

static func neighbors(p:int, pattern:String) -> Array:
	var cells = []
	for q in 9:
		var dx = abs(q%3-p%3)
		var dy = abs(q/3-p/3)
		if q == p or dx > 1 or dy > 1:
			continue
		match pattern:
			"office":
				if q != p+1 or dy != 0: continue
			"diagonal":
				if dx*dy != 1: continue
			"star":
				if dx+dy != 1: continue
		cells.append(q)
	return cells

static func absorb(card:Array,p:int,positions:Array) -> Array:
	var group = [p]
	var money = []
	var i = 0
	while i<group.size():
		for q in neighbors(group[i],"star"):
			if str(card[q]) in ["bonus","aged"] and q not in group:
				group.append(q)
			elif str(card[q]).is_valid_float() and q not in money:
				money.append(q)
		i += 1
	for q in group: card[q] = "empty"
	var pulled = []
	for q in money:
		positions.append(q)
		pulled.append(card[q])
		card[q] = "cut"
	return pulled

static func adjacent(card,p):
	for q in neighbors(p,"star"):
		if str(card[q]) in ["bonus","aged"]: return true
	return false

# A null RNG computes both endpoints without consuming a roll.
static func resolve(board:Array, p:int, tool:int, power:int, tax:bool, rng=null, state:Dictionary={}) -> Dictionary:
	var cards = board.duplicate(true)
	var gear = state.get("gear",[])
	var flags = state.get("flags",{}).duplicate()
	var skills = state.get("powers",[])
	var turned = state.get("turned",false)
	var effects = {}
	var result = {"skills":[],"effects":effects,"legal":legal(cards,p),"board":cards,"pay":0,"high":0,"gross":0,
		"gross_high":0,"lines":[],"hits":[],"power":power,"scraps":0,"void":false,
		"formula":"","rolls":[],"flags":flags,"refund":false,"mill":0,"claim":state.get("claim",0)}
	if not result.legal: return result
	var queue = [p]
	var ready = not state.get("windup",false) or flags.get("presses",0)>0
	if tool and ready: queue.append_array(neighbors(p,"office" if tool==1 else "diagonal"))
	if "opposite" in gear and p in [0,2,6,8]:
		queue.append(8-p)
		if legal(board,8-p): effects.opposite = true
	if Skill.WIDE in skills and turned and p in [1,3,5,7] and not flags.get("presses",0):
		for neighbor in neighbors(p,"star"):
			if neighbor not in queue and legal(board,neighbor):
				result.skills.append(Skill.WIDE)
				queue.append(neighbor)
				break
	var cues = state.get("cues")
	var compensation = 0
	var first_win = -1
	var echo = Skill.ECHO in skills and turned and flags.get("presses",0)==1 and flags.get("wins",0)==1
	while queue or (echo and first_win>=0):
		if queue.is_empty():
			echo = false
			for k in range(1,9):
				var next = (p+k)%9
				if next in result.hits: continue
				if cards.any(func(card): return str(card[next]).is_valid_float()):
					result.skills.append(Skill.ECHO)
					queue.append(next)
					break
			if not queue: break
		var q = queue.pop_front()
		if q in result.hits or not legal(cards,q): continue
		result.hits.append(q)
		var values = []
		var tickets = []
		var sources = []
		var marks = {}
		var cash_tickets = []
		# Transient UI hints follow the exact order of the committed receipt.
		# A preview never writes to the trace or consumes an extra random roll.
		var pulled_from = {}
		if cues!=null:
			cues[q] = {"money":[],"boosts":{},"extras":[]}
			if q==8-p and effects.has("opposite"): cues[q].extras.append("opposite")
		var fresh = 0
		var printed_factors = 0
		var cancelled = false
		var has_hole = false
		var printed_money = false
		for i in cards.size():
			var v = cards[i][q]
			if not printed(v): continue
			fresh += 1
			if str(v).is_valid_float(): printed_money = true
			if str(v)=="void":
				if Skill.LINING in skills: result.scraps += 1
				if "safety" in gear and not flags.has("safe"):
					flags.safe = true
					effects.safety = true
					marks[i] = "safety"
					if cues!=null: cues[q].extras.append("safety")
				else:
					cancelled = true
			elif str(v).begins_with("x"):
				printed_factors += 1
		result.scraps += fresh
		for i in cards.size():
			var card = cards[i]
			var v = card[q]
			if printed(v):
				card[q] = "cut"
				if str(v)=="x2" and "foil" in gear and adjacent(board[i],q):
					v = "x4"
					if not cancelled:
						effects.foil = true
						marks[i] = "foil"
				if str(v)!="void":
					values.append(v)
					tickets.append(i)
			elif str(v) in ["bonus","aged"]:
				if not cancelled and "horizon" in gear:
					var origins = []
					var pulled = absorb(card,q,origins)
					for k in origins.size(): pulled_from[values.size()+k] = origins[k]
					result.scraps += pulled.size()
					values.append_array(pulled)
					for amount in pulled: tickets.append(i)
					if pulled: effects.horizon = true
				card[q] = "empty"
				values.append(v)
				tickets.append(i)
		var cash = []
		var factors = []
		var range_factor = 1
		var dice = {}
		if cancelled:
			if "ink" in gear:
				cash.append(5)
				if cues!=null: cues[q].money.append([cash[-1],"ink",-1,q])
				compensation += 5
				effects.ink = true
		else:
			if p==q and flags.get("extra_base",false):
				cash.append(3)
				result.skills.append(Skill.SALE)
				if cues!=null: cues[q].money.append([cash[-1],Skill.SALE,-1,q])
			if p==q and turned and printed_money and Skill.SHARP in skills:
				var extra = 1
				if q in [0,2,6,8] and Skill.CORNERS in skills: extra = 2
				if q in [1,3,5,7] and Skill.EDGES in skills: extra = 3
				result.skills.append([Skill.SHARP,Skill.CORNERS,Skill.EDGES][extra-1])
				cash.append(extra)
				if cues!=null: cues[q].money.append([cash[-1],result.skills[-1],-1,q])
			if "corner" in gear and q in [0,2,6,8]:
				cash.append(3)
				effects.corner = true
				if cues!=null: cues[q].money.append([cash[-1],"corner",-1,q])
			if "clean" in gear and p==q:
				cash.append(2*fresh)
				if cues!=null: cues[q].money.append([cash[-1],"clean",-1,q])
				effects.clean = true
			if "fine" in gear and printed_factors>=2:
				cash.append(10)
				if cues!=null: cues[q].money.append([cash[-1],"fine",-1,q])
				effects.fine = true
			if "center" in gear and q==4 and not flags.has("center"):
				flags.center = true
				effects.center = true
				if cues!=null: cues[q].boosts[factors.size()] = "center"
				factors.append(2)
				sources.append(-1)
			for j in values.size():
				var value = values[j]
				var ticket = tickets[j]
				match str(value):
					"crown":
						result.power *= 2
						if "royal" in gear: effects.royal = true
					"star","bomb": queue.append_array(neighbors(q,value))
					"die":
						var loaded = "loaded" in gear
						sources.append(ticket)
						var index = factors.size()
						var first = not flags.has("rolled")
						var known = first and Skill.PEEK in skills and not flags.get("presses",0)
						if known: result.skills.append(Skill.PEEK)
						if first and Skill.PAIR in skills: result.skills.append(Skill.PAIR)
						flags.rolled = true
						var low = die_value(1,skills,first,loaded)
						if loaded: low = 2
						if rng or (known and state.has("peek")):
							var source = rng if rng else state.peek
							var roll = source.randi_range(1,DIE_MAX)
							var factor = die_value(roll,skills,first,loaded)
							if first and Skill.PAIR in skills:
								var second = source.randi_range(1,DIE_MAX)
								var other = die_value(second,skills,first,loaded)
								if other>factor:
									roll = second
									factor = other
							if loaded and roll==1:
								effects.loaded = true
								if cues!=null: cues[q].boosts[index] = "loaded"
							elif cues!=null and factor!=roll:
								cues[q].boosts[index] = Skill.SAFE if roll==1 else Skill.WIND
							if rng: result.rolls.append({"pos":q,"ticket":ticket,"raw":roll,"factor":factor})
							factors.append(factor)
							dice[index] = "[%d]"%factor
						else:
							if loaded: effects.loaded = true
							range_factor *= DIE_MAX / low
							factors.append(low)
							dice[index] = "[%d–%d]"%[low,DIE_MAX]
					"bonus","aged":
						if Skill.DUST in skills: result.scraps += 1
						if not flags.has("hole_used") and Skill.RIM in skills and turned:
							result.skills.append(Skill.RIM)
							cash.append(1)
							if cues!=null: cues[q].money.append([cash[-1],Skill.RIM,-1,q])
						flags.hole_used = true
						has_hole = true
						sources.append(ticket)
						if "window" in gear and not flags.has("window"):
							flags.window = true
							effects.window = true
							marks[ticket] = "window"
							if cues!=null: cues[q].boosts[factors.size()] = "window"
							factors.append(BONUS_FACTOR+1)
						else: factors.append(BONUS_FACTOR)
					_:
						if str(value).begins_with("x"):
							factors.append(int(value.substr(1)))
							if cues!=null and marks.get(ticket)=="foil": cues[q].boosts[factors.size()-1] = "foil"
							sources.append(ticket)
						else:
							var amount = printed_cash(int(value),gear)
							if amount!=int(value): effects.big = true
							cash.append(amount)
							cash_tickets.append(ticket)
							if cues!=null:
								var source = "big" if amount!=int(value) else ""
								if pulled_from.has(j):
									if source: cues[q].extras.append(source)
									source = "horizon"
								cues[q].money.append([cash[-1],source,ticket,pulled_from.get(j,q)])
			if cash and first_win<0: first_win = result.lines.size()
		result.lines.append({"pos":q,"hole":has_hole,"sources":sources,"marks":marks,"cash_tickets":cash_tickets,"cash":cash,"factors":factors,"range":range_factor,"dice":dice,"void":cancelled})

	# All triggered cells share crown and receipt bonuses, including earlier cells.
	var shared = result.power if "royal" in gear else power
	var bonuses = [shared] if shared>1 else []
	if "one" in gear and state.get("last",false):
		var target = result.lines[0]
		if not target.void and target.cash:
			target.factors.append(3)
			if cues!=null: cues[p].boosts[target.factors.size()-1] = "one"
			target.sources.append(-1)
			effects.one = true
	if "shift" in gear and flags.get("wins",0)==2 and flags.get("presses",0)==2:
		bonuses.append(2)
		effects.shift = true
	if first_win>=0:
		if "gold" in gear and not flags.has("gold"):
			result.lines[first_win].factors.append(2)
			if cues!=null: cues[result.lines[first_win].pos].boosts[result.lines[first_win].factors.size()-1] = "gold"
			result.lines[first_win].sources.append(-1)
			flags.gold = true
			effects.gold = true
		if result.claim and "claim" in gear:
			result.lines[first_win].cash.append(result.claim)
			if cues!=null: cues[result.lines[first_win].pos].money.append([result.claim,"claim",-1,result.lines[first_win].pos])
			result.claim = 0
			effects.claim = true
		flags.wins = flags.get("wins",0)+1
	elif "insurance" in gear and not flags.has("refund"):
		result.refund = true
		flags.refund = true
		effects.insurance = true
	flags.erase("extra_base")
	if Skill.BASKET in skills and not flags.get("presses",0): result.scraps += 1
	flags.presses = flags.get("presses",0)+1
	result.claim = result.claim+compensation if "claim" in gear else 0
	if "sweep" in gear:
		result.scraps += 2
		effects.sweep = true
	if "mill" in gear and state.get("scraps",0)+result.scraps>=20:
		result.mill = state.get("mill_value",10)
		result.scraps -= 19
		effects.mill = true
		if cues!=null: cues[9] = {"money":[[result.mill,"mill",-1,9]],"boosts":{},"extras":[]}
		result.lines.append({"pos":9,"sources":[],"marks":{},"cash_tickets":[],"cash":[result.mill],"factors":[],"range":1,"void":false})
	for line in result.lines:
		if not line.void and line.pos!=9:
			for i in bonuses.size():
				if cues!=null:
					if shared>1 and i==0:
						if effects.has("royal"): cues[line.pos].boosts[line.factors.size()] = "royal"
					else: cues[line.pos].boosts[line.factors.size()] = "shift"
				line.factors.append(bonuses[i])
				line.sources.append(-1)
		if line.cash and (state.get("double_pay",false) or (state.get("second_double",false) and turned and flags.presses==2)):
			line.factors.append(2)
			if cues!=null: cues[line.pos].boosts[line.factors.size()-1] = "trade_double"
			line.sources.append(-1)
		var base = 0
		var amounts = []
		for val in line.cash:
			base += int(val)
			amounts.append("$%d"%val)
		var formula = " + ".join(amounts) if amounts else "$0"
		line.amounts = formula
		if amounts.size()>1 and line.factors: formula = "("+formula+")"
		var gross = base
		var dice = line.get("dice",{})
		for i in line.factors.size():
			var factor = line.factors[i]
			gross *= int(factor)
			if dice.has(i):
				formula += " × "+dice[i]
			elif factor>1: formula += " × %d"%factor
		line.formula = formula
		line.gross = gross
		line.gross_high = gross*line.range
		line.halved = tax or (state.get("house",false) and line.pos in [0,2,6,8])
		line.pay = floori(gross*0.5) if line.halved else gross
		line.high = floori(line.gross_high*0.5) if line.halved else line.gross_high
		result.gross += line.gross
		result.gross_high += line.gross_high
		result.pay += line.pay
		result.high += line.high
		line.base = base
		for key in ["cash","range","dice"]: line.erase(key)
	result.formula = result.lines[0].formula
	result.void = result.lines[0].void
	return result
