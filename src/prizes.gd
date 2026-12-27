extends RefCounted

# Stable IDs shared with data/prizes.json and persisted runs.
enum Skill {
	SHARP, SPRING, CORNERS, EDGES, WIDE,
	PREVIEW, CHOICE, PAYDAY, TRIPLE, CARBON,
	GOLD_FIND, RIM, MIDDLE, CORNER_HOLE, MEMORY,
	PEEK, REROLL, SAFE, WIND, PAIR,
	START_COIN, REGULAR, WHOLESALE, BOUNTY, EARLY,
	OFFCUTS, BASKET, LINING, DUST, PATCH,
	REMEMBER, TRACE, CASH_PAIR, FINDER, ECHO,
	WARNING, WINDOW, SALE, BUY_TURN, OVERPRINT,
}

# Information is cheaper than payout or income. A fork is a loadout choice.
const PRICES = [
	[1,2,3,3,6], [1,2,2,2,7], [1,3,2,2,6], [1,2,3,3,6],
	[2,2,3,3,4], [1,2,2,2,5], [1,1,2,2,7], [1,2,3,3,7]
]
var branches = JSON.parse_string(FileAccess.get_file_as_string("res://data/prizes.json"))
var data = {"wallet":0,"owned":[],"forks":[],"badges":[],"first_loss":false,"serial":0,"paid":0}
var selected := 0

func restore(saved):
	for key in data:
		if saved.has(key): data[key] = saved[key]
	for key in ["badges","forks","owned"]:
		data[key] = data[key].map(func(id): return int(id))

func price(id):
	return PRICES[int(id)/5][int(id)%5]

func active():
	var powers = data.badges+data.forks
	for item in data.owned:
		if int(item)%5<2: powers.append(int(item))
	return powers

func begin(game):
	data.serial += 1
	data.paid = 0
	game.s.serial = data.serial
	game.s.earned = 0

# Reconcile cumulative clears. The profile can be one save ahead of the run.
func settle(s):
	if s.tutorial: return
	if not s.has("serial"):
		data.serial += 1
		s.serial = data.serial
		data.paid = 0
	if s.serial!=data.serial: return
	var clears = int(s.round)+int(s.phase in ["keep","shop","won"])
	if s.phase=="lost" and not data.first_loss:
		data.first_loss = true
		s.consolation = 1
	var total = clears+(2+int(s.get("level",0)))*int(clears/4)+int(s.get("consolation",0))
	data.wallet += maxi(0,total-int(data.paid))
	data.paid = maxi(total,int(data.paid))
	s.earned = total

func info(id):
	return branches[int(id)/5][2][int(id)%5]

func requirements(id):
	var start = int(id)/5*5
	return [[],[start],[start+1],[start+1],[start+2,start+3]][int(id)%5]

func ready(id):
	var needs = requirements(id)
	for n in needs:
		if n in data.owned: return true
	return not needs

func can_buy(id):
	return id>=0 and id<40 and id not in data.owned and ready(id) and data.wallet>=price(id)

func buy():
	if not can_buy(selected): return false
	data.wallet -= price(selected)
	data.owned.append(selected)
	if selected%5 in [2,3]:
		var other = selected+1 if selected%5==2 else selected-1
		if other not in data.forks: equip()
	if selected%5==4 and data.badges.size()<2: data.badges.append(selected)
	return true

func equip():
	if selected not in data.owned: return false
	if selected%5 in [2,3]:
		data.forks.erase(selected-selected%5+2)
		data.forks.erase(selected-selected%5+3)
		data.forks.append(selected)
		return true
	if selected%5!=4: return false
	if selected in data.badges: data.badges.erase(selected)
	elif data.badges.size()<2: data.badges.append(selected)
	else: return false
	return true

func path(id):
	var out = [id]
	while requirements(id):
		var needs = requirements(id)
		id = needs[0]
		if needs.size()==2 and needs[0] not in data.forks and needs[1] in data.owned: id = needs[1]
		out.append(id)
	return out

func route_cost(id):
	var cost = 0
	for n in path(id):
		if n not in data.owned: cost += price(n)
	return cost
