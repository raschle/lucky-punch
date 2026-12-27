extends RefCounted

# Only committed campaign actions reach these counters. Saved next to the run.
var totals = {"difficulty":0,"runs":0,"wins":0,"losses":0,"tickets":0,"punches":0,"clears":0,
	"bosses":0,"best":0,"chain":0,"round_pay":0,"income":0,"exact":0}

func restore(saved):
	for key in totals: totals[key] = int(saved.get(key,0))
	totals.difficulty = clampi(totals.difficulty,int(totals.wins>0),2)

func begin(s):
	if s.tutorial: return
	totals.runs += 1
	totals.tickets += 3

func deal(kept_two):
	totals.tickets += 1 if kept_two else 2

func record(s, punched):
	if s.tutorial: return
	if punched:
		var receipt = s.history[-1]
		totals.punches += 1
		totals.income += receipt.pay
		if receipt.pay>totals.best:
			s.best_receipt = true
			totals.best = receipt.pay
		totals.chain = maxi(totals.chain,receipt.hits.size())
		totals.round_pay = maxi(totals.round_pay,s.score)
	if s.phase in ["keep","won"]:
		totals.clears += 1
		totals.exact += int(s.score==s.goal)
		totals.bosses += int((int(s.round)+1)%4==0)
	if s.phase=="won":
		totals.wins += 1
		var level = int(s.get("level",0))
		if level==totals.difficulty and level<2 and int(s.get("length",16))==16:
			totals.difficulty += 1
			s.new_level = totals.difficulty
	if s.phase=="lost": totals.losses += 1
