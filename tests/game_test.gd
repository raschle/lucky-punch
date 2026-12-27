extends SceneTree
const Game = preload("res://src/game.gd")
const Storage = preload("res://src/storage.gd")

func _initialize():
	var g = Game.new()
	var before = g.s.duplicate(true)
	assert(g.number()==1 and g.practice_move(2).pay==90)
	assert(g.preview(2).pay == 90)
	assert(g.preview(3).pay == 22)
	assert(g.s == before)
	assert(g.punch(2))
	assert(g.s.score == 130 and g.s.left == 1)
	assert(not g.punch(2))
	assert(g.collect() and not g.collect())
	assert(g.s.coins == 4)
	assert(g.carry(0)[2] == "empty")
	g.keep(2)
	assert(g.s.board[0][2] == "bonus")
	var advice = g.practice_move(2)
	assert(g.number()==2 and g.preview(2).pay==96)
	assert(advice.turn=="right1" and advice.pos==2 and advice.pay==180)
	assert(g.available()==2 and g.staged==[0,0,0])
	assert(g.rotate_ticket(1,1))
	assert(g.practice_move(2).turn=="" and g.practice_move(2).pay==180)
	assert(g.preview(2).pay == 180 and g.available() == 1)
	g.undo()
	assert(g.available() == 2 and g.board()[1][0] == 15)
	g.rotate_ticket(1,1)
	g.punch(2)
	assert(g.carry(0)[2] == "empty")
	Storage.save_file("test.json",g.s)
	var restored = Game.new()
	restored.s = Storage.load_file("test.json")
	assert(restored.s.board == g.s.board and restored.s.score == 180)
	assert(restored.collect() and restored.s.phase=="won" and restored.s.coins==9)
	g = Game.new()
	g.s.board[0][0] = 100
	g.s.board[1][0] = "x10"
	g.s.board[2][0] = "void"
	assert(g.preview(0).pay == 0 and g.punch(0))
	for card in g.s.board:
		assert(card[0]=="cut")
	g.rotate_ticket(0,1)
	assert(g.board()[0][2]=="cut")
	g.s.board[1][2] = 8
	g.s.board[2][2] = "x2"
	assert(g.preview(2).pay==16)
	g.punch(2)
	assert(g.s.phase=="lost")
	for i in 3:
		g = Game.new()
		g.s.left = 1
		g.punch(2)
		assert(g.s.phase=="keep")
		g.keep(i)
		assert(g.s.ids[0]==i)
		for step in 3:
			var move = g.practice_move(2)
			if move.turn:
				var ticket = int(move.turn.right(1))
				assert(g.rotate_ticket(ticket,-1 if move.turn.begins_with("left") else 1))
			assert(g.preview(move.pos).pay==move.pay and move.pay>0)
			assert(g.punch(move.pos))
			if g.s.score>=g.s.goal: break
		assert(g.s.score>=g.s.goal)
		g = Game.new()
		g.rotate_ticket(1,1)
		g.rotate_ticket(2,1)
		assert(not g.rotate_ticket(0,1))
		assert(g.rotate_ticket(2,-1))
		assert(g.available()==1)
	print("Glückstreffer OK")
	quit()
