extends SceneTree

const BODY = preload("res://assets/FiraSans-Bold.ttf")

func check(key, text, size, width, limit):
	var line = ""
	var count = 1
	for word in text.split(" "):
		assert(BODY.get_string_size(word,0,-1,size).x<=width)
		if line and BODY.get_string_size(line+" "+word,0,-1,size).x>width:
			count += 1
			line = ""
		line += (" " if line else "")+word
	if count>limit:
		print(key,"  ",count,"/",limit," ",text)
		failed = true

var failed = false

func _initialize():
	var prizes = preload("res://src/prizes.gd").new()
	var game = preload("res://src/game.gd").new()
	var skill = prizes.Skill
	game.start(0,12,[skill.PATCH,skill.SALE,skill.OVERPRINT,skill.BUY_TURN,skill.REROLL])
	assert(game.skill_blocker(skill.PATCH,0,0)=="miss_scraps")
	assert(game.skill_blocker(skill.OVERPRINT,0,0)=="miss_coins")
	game.s.scraps = 10
	game.s.coins = 2
	game.s.board = [[5,5,5,5,5,5,5,5,5],[5,5,5,5,5,5,5,5,5],[5,5,5,5,5,5,5,5,5]]
	assert(game.skill_blocker(skill.REROLL,0,0)=="miss_die")
	assert(game.skill_blocker(skill.PATCH,0,0)=="miss_patch")
	assert(game.skill_blocker(skill.OVERPRINT,0,0)=="miss_void")
	assert(game.skill(skill.BUY_TURN,0,0))
	assert(game.skill_blocker(skill.BUY_TURN,0,0)=="used_skill")
	assert(game.punch(0))
	assert(game.skill_blocker(skill.REROLL,0,1)=="miss_reroll")
	assert(game.skill_ready(skill.PATCH,0,0))
	assert(game.skill_blocker(skill.SALE,0,0)=="miss_spent")
	game.s.turns = 0
	assert(game.skill_blocker(skill.SALE,0,1)=="miss_turn")
	var shop = preload("res://src/shop.gd").new()
	for lang in 2:
		for i in 40:
			var words = prizes.info(i)
			check(words[lang],words[2+lang],15,278,4)
			check(words[lang],words[2+lang],16,339,4)
		for key in shop.catalog:
			var text = shop.catalog[key][3+lang]
			check(key,text,13,186,4)
			check(key,text,14,410,2)
			check(key,text,17,540,2)
	if not failed: print("40 talents and 25 extras fit in both languages")
	quit(int(failed))
