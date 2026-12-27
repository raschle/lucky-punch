extends SceneTree

const Rules = preload("res://src/rules.gd")
const Storage = preload("res://src/storage.gd")

class FixedDice:
	var next = [1,3,4]
	func randi_range(_first,_last):
		return next.pop_front()

func _initialize():
	var cards = [["x2","die","die"],["die",5,"void"],[5,"die","die"]]
	var dice = FixedDice.new()
	var loaded = {"gear":["loaded"]}
	var preview = Rules.resolve(cards,0,0,1,false,null,loaded)
	assert(preview.rolls.is_empty() and preview.formula=="$5 × 2 × [2–4]")
	assert(preview.pay==20 and preview.high==40)
	var cancelled = Rules.resolve(cards,2,0,1,false,dice)
	assert(cancelled.rolls.is_empty() and dice.next.size()==3)
	var r = Rules.resolve(cards,0,0,1,false,dice,loaded)
	assert(r.rolls[0].ticket==1 and r.rolls[0].raw==1 and r.rolls[0].factor==4)
	assert(r.pay==40 and r.formula=="$5 × 2 × [4]")
	var multiple = Rules.resolve(cards,1,0,1,false,dice)
	assert(multiple.rolls.size()==2 and multiple.rolls[1].ticket==2)
	assert(multiple.pay==60 and multiple.formula=="$5 × [3] × [4]")
	var single = Rules.resolve(cards,0,0,1,false,FixedDice.new())
	assert(single.pay==10 and single.formula=="$5 × 2 × [1]")
	Storage.save_file("dice-test.json",multiple)
	var saved = Storage.load_file("dice-test.json")
	assert(saved.rolls[1].factor==4 and saved.formula==multiple.formula)
	var chain = Rules.resolve([["star",5,5,5,5,5,5,5,5],["die",5,5,"die",5,5,5,5,5]],0,0,1,false,FixedDice.new())
	assert(chain.rolls.size()==2 and chain.rolls[1].pos==3)
	print("Dice rolls, cancellation, chains, preview and saved receipts OK")
	quit()
