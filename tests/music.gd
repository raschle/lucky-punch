extends SceneTree
const Music = preload("res://src/music.gd")
const Game = preload("res://src/game.gd")

func _initialize():
	run.call_deferred()

func run():
	var music = Music.new()
	root.add_child(music)
	var g = Game.new()
	g.start(0,231)
	for key in music.TRACKS:
		var stream = music.TRACKS[key]
		assert(stream.loop and stream.loop_offset==0)
		assert(absf(stream.get_length()-(64 if key=="play" else 40))<0.02)
	music.select("home","",g,50)
	await create_timer(0.5).timeout
	assert(music.players.booth.playing)
	music.select("","",g,50)
	await create_timer(0.14).timeout
	assert(music.levels.play>0 and music.levels.booth>0)
	await create_timer(0.5).timeout
	assert(music.players.booth.stream_paused)
	var play = music.players.play
	assert(play.playing)
	music.select("receipt","",g,50)
	assert(music.current=="play")
	music.select("shop","",g,50)
	await create_timer(0.5).timeout
	var paused = play.get_playback_position()
	assert(play.stream_paused and paused>0)
	assert(music.players.booth.playing and not music.players.booth.stream_paused)
	music.select("","",g,50)
	await create_timer(0.45).timeout
	assert(play.playing and play.get_playback_position()>paused)
	for venue in 4:
		g.s.round = 4*venue
		music.select("","",g,50)
		assert(music.current==["play","station","fair","casino"][venue])
		g.s.round += 3
		music.select("boss_intro","",g,50)
		assert(music.current=="boss")
	music.select("market","",g,50)
	assert(music.current=="market")
	g.s.round = 3
	music.select("","",g,50)
	await create_timer(0.5).timeout
	assert(music.players.boss.playing)
	music.select("","",g,0)
	await create_timer(0.5).timeout
	for key in music.players:
		assert(music.levels[key]==0)
		music.players[key].stop()
	music.queue_free()
	await create_timer(0.25).timeout
	print("Music playback, transitions, resume and mute OK")
	quit()
