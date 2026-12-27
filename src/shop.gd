extends RefCounted

const Skill = preload("res://src/prizes.gd").Skill

var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/upgrades.json"))

func open(game, kept, family):
	var s = game.s
	s.phase = "shop"
	s.shop = {"kept":kept,"family":family,"free":game.boss()!="","sold":false,
		"cost":1,"bought":false,"copy":false,"safe":true,"generation":0,"offers":[]}
	if game.has(Skill.REGULAR) and int(s.round)%4==0: s.shop.cost = 0
	if game.has(Skill.PREVIEW): s.shop.family_choice = game.families(int(s.round)+1)[0]
	refresh(game)

func ticket_price(game):
	return 1 if game.has(Skill.WHOLESALE) and not game.s.get("ticket_discount",false) else 2

func refresh(game):
	var s = game.s
	var shop = s.shop
	var rng = game.random_source(500+int(shop.generation))
	shop.generation += 1
	var pool = []
	for key in catalog:
		if key not in s.gear and key not in shop.offers:
			pool.append(key)
	shop.offers = []
	for i in 3:
		var choices = pool
		if i==0 and not shop.free:
			choices = pool.filter(func(key): return catalog[key][0]==3)
			if choices.is_empty(): choices = pool
		var key = choices[rng.randi_range(0,choices.size()-1)]
		pool.erase(key)
		shop.offers.append(key)
	if not shop.bought:
		shop.ticket = game.shop_family(rng,shop.generation)
		shop.grid = game.shuffled(shop.ticket,rng,s.round+1)

func price(s,key):
	return 0 if s.shop.free else int(catalog[key][0])

func buy(game, index:int, slot:int=-1) -> bool:
	var s = game.s
	if s.phase!="shop" or index<0 or index>=3: return false
	var key = s.shop.offers[index]
	if not key or key in s.gear or s.coins<price(s,key): return false
	if s.gear.size()==6:
		if slot<0 or slot>=6: return false
		if s.gear[slot]=="copy": s.shop.copy = false
		s.gear[slot] = key
	else:
		s.gear.append(key)
	s.coins -= price(s,key)
	if s.shop.free:
		s.shop.free = false
		refresh(game)
	else:
		s.shop.offers[index] = ""
	s.shop.safe = game.fixed_route()
	return true

func perform(game, action:String) -> bool:
	var s = game.s
	if s.phase!="shop": return false
	var shop = s.shop
	if shop.free:
		if action!="skipgift": return false
		shop.free = false
		refresh(game)
		return true
	match action:
		"reroll":
			if s.coins<shop.cost: return false
			s.coins -= shop.cost
			shop.cost = maxi(2,shop.cost+1)
			refresh(game)
		"purchase":
			var cost = ticket_price(game)
			if shop.bought or s.coins<cost or (shop.has("second") and shop.copy): return false
			s.coins -= cost
			s.ticket_discount = true
			shop.bought = true
		"sell":
			if "dealer" not in s.gear or shop.sold or s.scraps<10: return false
			s.scraps -= 10
			s.coins += 1
			shop.sold = true
		"family":
			if not game.has(Skill.CHOICE) or shop.bought or (shop.has("second") and shop.copy): return false
			var options = game.families(int(s.round)+1)
			shop.family_choice = options[1] if shop.family_choice==options[0] else options[0]
		"release":
			if not shop.has("second"): return false
			shop.erase("second")
			s.coins += 1
		"duplicate":
			if shop.has("second") and shop.bought: return false
			if "copy" not in s.gear: return false
			shop.copy = not shop.copy
		"proceed":
			if not shop.safe: return false
			s.round += 1
			game.generate(shop.kept,shop.family)
			s.erase("shop")
			return true
		_: return false
	shop.safe = game.fixed_route()
	return true
