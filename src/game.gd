extends RefCounted

const Skill = preload("res://src/prizes.gd").Skill

const SILVER = 8
const GOLD = 9
const CURSED = 10
const TARGET_PERCENT = [100,115,130]

const Market = preload("res://src/market.gd")
const Rules = preload("res://src/rules.gd")
var kiosk = preload("res://src/shop.gd").new()
var campaign: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/deals.json"))
var s: Dictionary
func has(id):
	return not s.tutorial and id in s.get("powers",[])

var punch_cues := {}
var staged := [0, 0, 0]

func _init():
	s = {"gear":[],"flags":{},"claim":0,"carry":0,"tutorial":true,"tool":0,"seed":0,"scraps":0,"round":0, "score":config.start, "coins":0, "history":[], "phase":"play"}
	deal([0,1,2], [])

func deal(ids: Array, kept: Array):
	s.ids = ids
	s.board = []
	for id in ids:
		s.board.append(config.tickets[id][1].duplicate())
	if kept:
		s.board[0] = kept
	s.left = config.presses[s.round]
	s.turns = config.turns
	s.goal = config.goals[s.round]
	s.power = 1
	s.phase = "play"
	undo()

func undo():
	staged.fill(0)

func available() -> int:
	return int(s.turns) - abs(staged[0]) - abs(staged[1]) - abs(staged[2])

func rotate_ticket(ticket: int, direction: int) -> bool:
	if s.phase != "play" or abs(direction) != 1:
		return false
	var next: int = posmod(staged[ticket] + direction + 2, 4) - 2
	if abs(next) > available() + abs(staged[ticket]):
		return false
	staged[ticket] = next
	return true

func board(offsets:Array=staged) -> Array:
	return oriented(s.board,offsets)

func oriented(source,offsets):
	var result: Array = source.duplicate(true)
	for i in 3:
		for turn in posmod(offsets[i],4):
			var a = result[i]
			result[i] = [a[6],a[3],a[0],a[7],a[4],a[1],a[8],a[5],a[2]]
	return result

func start(tool:int, run_seed:int,powers:Array=[],level:int=0):
	s = {"gear":[],"flags":{},"claim":0,"carry":0,"tutorial":false,"round":0,"score":0,"coins":0,"history":[],"tool":tool,
		"seed":run_seed,"powers":powers.duplicate(),"scraps":3 if Skill.OFFCUTS in powers else 0}
	s.level = clampi(level,0,2)
	s.length = campaign.goals.size()
	s.coins = int(Skill.START_COIN in powers)
	generate([],0)

func boss() -> String:
	return venue_boss() if not s.tutorial and number()%4==0 else ""

func venue_boss() -> String:
	return campaign.bosses[int(s.round)/4]

func next_place(controller) -> String:
	if s.tutorial: return controller.t("training")
	if number()%4==3: return controller.t(venue_boss())
	return controller.t("venues")[number()/4]

func level() -> int:
	return int(s.get("level",0))

func goal_for(round_index:int) -> int:
	return ceili(campaign.goals[round_index]*TARGET_PERCENT[level()]/100.0)

# Separate random streams keep the featured printing stable across deal retries.
func featured_family() -> int:
	return SILVER+posmod(int(s.seed)+int(s.round)/4,3)

func shop_family(rng,generation:int):
	var family = random_family(rng,int(s.round)+1)
	var draw = random_source(6300+generation)
	if draw.randi_range(1,8)==1: return draw.randi_range(SILVER,CURSED)
	return family

func random_family(rng, stage:int):
	# Two local print runs share the counter with the six original families.
	if stage>=8 and rng.randi_range(0,2)==0: return 6 if stage<12 else 7
	return rng.randi_range(0,5)

func final_round() -> bool:
	return s.round==(1 if s.tutorial else int(s.get("length",8))-1)

func number() -> int:
	return int(s.round)+1

func random_source(offset:int):
	var rng = RandomNumberGenerator.new()
	rng.seed = int(s.seed)+int(s.round)*10000+offset
	return rng

func shuffled(id:int,rng, round_id:int=-1) -> Array:
	if round_id<0: round_id = s.round
	var card = campaign.families[id].duplicate()
	while true:
		for i in range(8,0,-1):
			var j = rng.randi_range(0,i)
			var v = card[i]
			card[i] = card[j]
			card[j] = v
		var corner = false
		var edge = false
		for i in [0,1,2,3,5,6,7,8]:
			if str(card[i]).is_valid_float():
				if i%2: edge = true
				else: corner = true
		if corner and edge: break
	for i in 9:
		if str(card[i]).is_valid_float():
			card[i] *= campaign.stakes[round_id/4]
	return card

func generate(kept:Array, id:int):
	var rng = random_source(0)
	s.score = 0
	s.erase("relief")
	s.erase("last")
	s.erase("original")
	s.erase("deal")
	s.erase("second_double")
	s.erase("market_version")
	s.erase("paper")
	if s.round>int(s.get("lock_until",-1)): s.erase("lock_until")
	s.trace = []
	if int(s.round)%4==0:
		s.ticket_discount = false
		s.early_paid = false
	s.goal = goal_for(s.round)
	s.flags = {}
	var base = int(campaign.presses[s.tool])
	s.power = 1
	s.left = base+s.carry
	s.carry = 0
	s.turns = 0 if boss()=="jam" else campaign.turns[s.tool]+int("spring" in s.gear)
	if has(Skill.SPRING) and int(s.round)%4==2: s.turns += 1
	s.phase = "play"
	undo()
	var regular_turns = s.turns
	var shop = s.get("shop",{})
	var bought = shop.get("bought",false)
	var copied = shop.get("copy",false)
	var second = shop.get("second",[])
	var locked = (bought and copied) or (second and (bought or copied))
	var fresh = 2 if second else 1
	for attempt in 40:
		s.ids = [id,1,2] if not kept else [id,random_family(rng,s.round),random_family(rng,s.round)]
		if second: s.ids[1] = int(shop.second_id)
		if has(Skill.PREVIEW) and kept: s.ids[fresh] = int(shop.get("family_choice",families(s.round)[0]))
		if bought: s.ids[fresh] = int(shop.ticket)
		if copied: s.ids[2] = id
		# Introduce the local family in an unreserved slot on arrival.
		if s.round in [8,12] and not copied and not (fresh==2 and (bought or has(Skill.PREVIEW))):
			s.ids[2] = 6 if s.round==8 else 7
		# Never displace a reserved ticket or a family picked by the player.
		if int(s.round)%4==2:
			if not copied and not (fresh==2 and (bought or has(Skill.PREVIEW))):
				s.ids[2] = featured_family()
			elif not second and not bought and not has(Skill.PREVIEW):
				s.ids[1] = featured_family()
		s.turns = regular_turns+int(boss()!="jam" and SILVER in s.ids)
		s.board = [kept if kept else shuffled(0,rng)]
		for i in [1,2]:
			if second and i==1: s.board.append(second.duplicate())
			elif bought and i==fresh: s.board.append(shop.grid.duplicate())
			elif copied and i==2: s.board.append(kept.duplicate())
			else: s.board.append(shuffled(s.ids[i],rng))
		if not kept and (has(Skill.MIDDLE) or has(Skill.CORNER_HOLE)):
			var target = 4 if has(Skill.MIDDLE) else 2
			var card = s.board[0]
			var hole = card.find("bonus")
			card[hole] = card[target]
			card[target] = "bonus"
		if locked: return
		if opening_route(): return
	# Rescue a difficult deal without replacing a kept, copied or purchased
	# ticket. Raise one available cash prize just enough for a safe route.
	var slot = 1 if copied else 2
	var grid = s.board[slot]
	var best = -1
	var value = -1
	for pos in 9:
		if not str(grid[pos]).is_valid_float(): continue
		var pay = preview(pos).lines[0].pay
		if pay>value:
			best = pos
			value = pay
	if value<=0:
		# Each of the two fixed tickets has at most two VOID symbols.
		for pos in 9:
			if str(s.board[0][pos])=="void" or str(s.board[3-slot][pos])=="void": continue
			var prize = grid[best]
			grid[best] = grid[pos]
			grid[pos] = prize
			best = pos
			break
	var low = int(grid[best])
	var high = int(s.goal)*(2 if boss() in ["tax","house"] else 1)
	while low<high:
		var mid = (low+high)/2
		grid[best] = mid
		if opening_route(): high = mid
		else: low = mid+1
	grid[best] = high
	s.relief = true

# Both fresh slots can be fixed by the player. Test the exact deal with
# the next round's counters, without advancing the current game.
func fixed_route() -> bool:
	if s.shop.get("second",[]) and s.shop.bought and s.shop.copy: return false
	if not (s.shop.bought and s.shop.copy) and not (s.shop.get("second",[]) and (s.shop.bought or s.shop.copy)): return true
	var current = s
	s = s.duplicate(true)
	s.round += 1
	generate(s.shop.kept,s.shop.family)
	var found = not opening_route().is_empty()
	s = current
	return found

# Accept a deal if a conservative player can clear it as dealt or
# after a quarter turn. Never stage the solution for the player.
func opening_route() -> Array:
	var offsets = [0,0,0]
	if guaranteed_route(): return offsets
	if s.turns>0:
		for i in 3:
			for direction in [-1,1]:
				offsets[i] = direction
				if guaranteed_route(board(offsets),true): return offsets
			offsets[i] = 0
	return []

func context(flags, scraps, claim, step):
	var ctx = {"double_pay":s.get("deal","")=="double" and not s.has("second_double"),
		"second_double":s.has("second_double"),"last":s.left==1,"windup":s.has("length"),"house":boss()=="house",
		"powers":s.get("powers",[]),"gear":s.gear,"flags":flags,"scraps":scraps,"claim":claim}
	if "mill" in s.gear:
		var rng = random_source(200+step)
		var bonus = shuffled(random_family(rng,s.round),rng)
		var best = 0
		for v in bonus:
			if str(v).is_valid_float(): best = maxi(best,int(v))
		ctx.mill_value = best
	return ctx

# Check the actual loadout against the low end of each roll.
func guaranteed_route(cards:Array=[],turned=false) -> bool:
	if cards.is_empty(): cards = s.board
	var power = s.power
	var total = 0
	var flags = {}
	var scraps = s.scraps
	var claim = s.claim
	var left = int(s.left)
	# Insurance can refund one press. Keep the last-punch bonus in sync.
	for step in range(left+int("insurance" in s.gear)):
		if left==0: break
		var best = null
		var ctx = context(flags,scraps,claim,s.history.size()+step)
		ctx.last = left==1
		ctx.turned = turned and step==0
		for p in 9:
			if has(Skill.PEEK) and step==0: ctx.peek = roll_source()
			var r = Rules.resolve(cards,p,s.tool,power,boss()=="tax",null,ctx)
			if r.legal and (best==null or r.pay>best.pay): best = r
		if not best: break
		if not best.refund: left -= 1
		total += best.pay
		if total>=s.goal: return true
		cards = after_punch(best.board)
		power = best.power
		flags = best.flags
		claim = best.claim
		scraps += best.scraps
	return false

# The two practice deals have no random symbols, gear or special tools.
# Prefer an immediate win. Otherwise compare legal quarter turns without
# changing the player's staged rotations or spending a punch.
func practice_move(selected:int) -> Dictionary:
	var best = {"pos":selected,"pay":-1,"turn":"","formula":""}
	var needed = s.goal-s.score
	var options = [{"board":board(),"turn":""}]
	for i in 3:
		for direction in [-1,1]:
			var offsets = staged.duplicate()
			offsets[i] = posmod(offsets[i]+direction+2,4)-2
			if abs(offsets[i])>available()+abs(staged[i]): continue
			options.append({"board":board(offsets),"turn":("left" if direction<0 else "right")+str(i)})
	for option in options:
		for j in 9:
			var pos = (selected+j)%9
			var r = Rules.resolve(option.board,pos,s.tool,s.power,false)
			if not r.legal or r.pay<=best.pay: continue
			best = {"pos":pos,"pay":r.pay,"turn":option.turn,"formula":r.formula}
			if r.pay>=needed: return best
	return best

func families(next_round):
	var rng = random_source(7700+next_round*31-int(s.round)*10000)
	var first = 1 if has(Skill.PAYDAY) and next_round%2 else random_family(rng,next_round)
	var other = 2 if has(Skill.TRIPLE) and first!=2 else (first+rng.randi_range(1,5))%6
	return [first,other]

func roll_source():
	return random_source(s.history.size()+1+(3100 if s.flags.get("rerolled",false) and not s.flags.get("presses",0) else 0))

func blind():
	return s.get("deal","")=="blind" and not s.flags.get("presses",0)

func locked():
	return s.round<int(s.get("lock_until",-1)) and not s.has("first_keep")

func preview(p:int,rng=null,cues=null) -> Dictionary:
	var ctx = context(s.flags,s.scraps,s.claim,s.history.size())
	if cues!=null: ctx.cues = cues
	ctx.turned = available()<s.turns
	if has(Skill.PEEK): ctx.peek = roll_source()
	return Rules.resolve(board(),p,s.tool,s.power,boss()=="tax",rng,ctx)

func gold_hit(receipt) -> bool:
	if s.tutorial or s.flags.get("gold_ticket",false) or available()>=s.turns or GOLD not in s.ids: return false
	for line in receipt.lines:
		if not line.pay: continue
		for ticket in line.cash_tickets:
			if s.ids[ticket]==GOLD: return true
	return false

func after_punch(cards:Array) -> Array:
	return oriented(cards,[0,0,1]) if boss()=="carousel" else cards

func punch(p:int) -> bool:
	if s.phase!="play" or s.left<=0 or s.has("review") or s.has("market"): return false
	punch_cues = {}
	var r = preview(p,roll_source(),punch_cues)
	if not r.legal: return false
	var review = Market.snapshot(s,staged) if s.get("deal","")=="time" else {}
	if s.has("paper"): s.paper = oriented(s.paper,staged)
	if has(Skill.PATCH):
		var originals = s.get("original",s.board).duplicate(true)
		s.original = after_punch(oriented(originals,staged))
	if has(Skill.GOLD_FIND) and not s.get("hole_coin",false) and r.lines.any(func(line): return line.get("hole",false) and line.pay>0):
		s.coins += 1
		s.hole_coin = true
	s.board = after_punch(r.board)
	r.erase("board")
	r.round = number()
	r.tax = boss()=="tax"
	s.power = r.power
	s.scraps += r.scraps
	if gold_hit(r):
		r.flags.gold_ticket = true
		r.gold_earned = true
	s.flags = r.flags
	if s.has("second_double") and s.flags.presses==2 and available()<s.turns and s.score<s.goal and s.score+r.pay>=s.goal:
		s.flags.double_win = true
	s.claim = r.claim
	s.history.append(r)
	s.turns = available()
	undo()
	if not r.refund: s.left -= 1
	s.score += r.pay
	s.last = p
	if has(Skill.TRACE): s.trace.append_array(r.hits)
	if s.left==0 or not has_move():
		if s.score>=s.goal: collect()
		else: s.phase = "lost"
	if review:
		review.outcome = s.phase
		s.phase = "play"
		s.review = review
	return true

func has_move() -> bool:
	for p in 9:
		if Rules.legal(s.board,p): return true
	return false

func market_reward() -> int:
	if s.flags.get("double_win",false): return Market.PAYOUT_BONUS
	if s.round==s.get("lock_until",-1): return Market.PAYOUT_BONUS
	return 0

func reward() -> int:
	var exact = 3 if "exact" in s.gear and s.score==s.goal else 0
	var spare = int(s.left)-bank()
	var early = int(has(Skill.EARLY) and not s.get("early_paid",false) and spare>0)
	return 3-int(level()==2)+int(s.flags.get("gold_ticket",false))+market_reward()+spare+(2 if boss() else 0)+exact+early+2*int(has(Skill.BOUNTY) and boss()=="jam")

func bank() -> int:
	return int(not final_round() and s.left>0 and "carry" in s.gear)

func collect() -> bool:
	if s.phase!="play" or s.score<s.goal or s.has("review") or s.has("market"):
		return false
	undo()
	s.last_reward = reward()
	s.coins += s.last_reward
	if s.left>bank(): s.early_paid = true
	s.carry = bank()
	s.phase = "won" if final_round() else "keep"
	return true

func carry(i: int) -> Array:
	var card = s.board[i].duplicate()
	for j in 9:
		# Remove temporary ink from unpunched cells, preserving holes.
		if s.has("paper") and Rules.printed(card[j]):
			var old = s.paper[i][j]
			if str(old).is_valid_float() or str(card[j])=="x7": card[j] = old
		match str(card[j]):
			"cut": card[j] = "bonus"
			"bonus": card[j] = "aged" if has(Skill.MEMORY) else "empty"
			"aged": card[j] = "empty"
	return card

func keep(i: int):
	if s.phase != "keep" or (locked() and i!=0):
		return
	var card = carry(i)
	if not s.tutorial:
		if has(Skill.CARBON) and s.coins>=1 and not s.has("first_keep"):
			s.first_keep = i
			return
		var first = int(s.get("first_keep",i))
		s.erase("first_keep")
		kiosk.open(self,carry(first),s.ids[first])
		if first!=i:
			s.shop.second = card
			s.shop.second_id = s.ids[i]
			s.coins -= 1
		return
	s.round += 1
	s.score = 0
	deal([s.ids[i],3,4],card)

func skill_ready(id,ticket,pos):
	return skill_blocker(id,ticket,pos)==""

# The panel and the action share the same availability checks.
func skill_blocker(id,ticket,pos) -> String:
	if blind() or s.has("review") or s.has("market") or not has(id) or s.phase!="play": return "no_trade"
	if s.flags.has("used"+str(id)): return "used_skill"
	match id:
		Skill.REROLL:
			if s.flags.get("presses",0): return "miss_reroll"
			if s.scraps<3: return "miss_scraps"
			if not preview(pos).lines.any(func(line): return "[" in line.formula): return "miss_die"
		Skill.PATCH:
			if s.scraps<10: return "miss_scraps"
			if not s.has("original") or str(board()[ticket][pos])!="cut": return "miss_patch"
		Skill.SALE:
			if available()<=0: return "miss_turn"
			if not preview(pos).legal: return "miss_spent"
		Skill.BUY_TURN:
			if boss()=="jam": return "miss_jam"
			if s.coins<=0: return "miss_coins"
		Skill.OVERPRINT:
			if s.coins<2: return "miss_coins"
			if str(board()[ticket][pos])!="void": return "miss_void"
		_: return "no_trade"
	return ""

func skill(id,ticket,pos):
	if not skill_ready(id,ticket,pos): return false
	var index = int(oriented([range(9),range(9),range(9)],staged)[ticket][pos])
	match id:
		Skill.REROLL:
			s.scraps -= 3
			s.flags.rerolled = true
		Skill.PATCH:
			s.scraps -= 10
			s.board[ticket][index] = s.original[ticket][index]
		Skill.SALE:
			s.turns -= 1
			s.flags.extra_base = true
		Skill.BUY_TURN:
			s.coins -= 1
			s.turns += 1
		Skill.OVERPRINT:
			s.coins -= 2
			s.board[ticket][index] = "x3"
	s.flags["used"+str(id)] = true
	return true

func peek_shop():
	var old = s
	s = s.duplicate(true)
	kiosk.open(self,[],0)
	var offers = s.shop.offers
	s = old
	return offers
