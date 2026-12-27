extends RefCounted

# Only read committed values. A chain has a separate base and tax per spot.
# Each money item stores the amount, effect ID, ticket index and grid position.
# Negative ticket indices designate bonuses that originate outside the grid.
var steps := []
var duration := 0.0
var interval := 0.0
var dice_time := 0.0

func lane(part):
	return 3 if typeof(part[1])==TYPE_INT else part[2]

func prepare(receipt,roll_time,reveal_time,cues={}):
	steps.clear()
	dice_time = 0.0 if not receipt.rolls else roll_time+reveal_time
	var subtotal = 0
	for line in receipt.lines:
		if not line.base: continue
		var value = line.base
		add(line.pos,line.cash_tickets,line.amounts,value,subtotal,"base_cash")
		var cue = cues.get(line.pos,{})
		var base = steps[-1]
		base.money = cue.get("money",[]).duplicate()
		# Keep ticket flights in left-to-right order, independent of formula order.
		base.money.sort_custom(func(a,b): return lane(a)<lane(b))
		for extra in cue.get("extras",[]): base.effects[extra] = ""
		var totals = {}
		var sum = 0
		for part in base.money:
			sum += part[0]
			if typeof(part[1])==TYPE_INT or part[1]: totals[part[1]] = totals.get(part[1],0)+part[0]
		assert(not base.money or sum==value)
		for key in totals:
			base.effects[key] = ("$" if typeof(key)==TYPE_STRING and key in ["big","horizon"] else "+$")+str(totals[key])
		for i in line.factors.size():
			var factor = line.factors[i]
			var expression = "$%d × %d"%[value,factor]
			value *= factor
			add(line.pos,[line.sources[i]],expression,value,subtotal,"multiplier")
			var boost = steps[-1]
			boost.badge = "×%d"%factor
			if cue.get("boosts",{}).has(i): boost.effects[cue.boosts[i]] = boost.badge
		if line.get("halved",receipt.tax):
			add(line.pos,[],"$%d × ½"%value,line.pay,subtotal,"tax")
			steps[-1].badge = "×½"
		subtotal += line.pay
	assert(subtotal==receipt.pay)
	interval = clampf(2.8/maxi(1,steps.size()),0.18,0.44)
	duration = interval*steps.size()

func add(pos,tickets,expression,value,subtotal,caption):
	steps.append({"pos":pos,"tickets":tickets,"expression":expression,
		"value":value,"subtotal":subtotal,"caption":caption,"money":[],"effects":{},"badge":""})

func index(left:float) -> int:
	if left<=0 or left>duration+0.00001 or not steps: return -1
	return mini(steps.size()-1,floori(maxf(0,duration-left)/interval))

func phase(left:float) -> float:
	return fposmod(maxf(0,duration-left),interval)/interval
