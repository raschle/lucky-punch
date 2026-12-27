extends Node

const TRACKS = {
	"market": preload("res://assets/music/Hinterhof.ogg"),
	"booth": preload("res://assets/music/Lichterbude.ogg"),
	"station": preload("res://assets/music/Nachtfahrt.ogg"),
	"fair": preload("res://assets/music/Riesenrad.ogg"),
	"casino": preload("res://assets/music/Samtnacht.ogg"),
	"play": preload("res://assets/music/Losparade.ogg"),
	"boss": preload("res://assets/music/Feierabend.ogg")
}
const FADE_SECONDS := 0.65
const MIX_GAIN := 0.58

var players := {}
var levels := {}
var current := ""
var volume := 0

func _ready():
	for key in TRACKS:
		var player := AudioStreamPlayer.new()
		player.stream = TRACKS[key]
		player.volume_linear = 0
		add_child(player)
		players[key] = player
		levels[key] = 0.0
	set_process(false)

func select(screen:String, previous:String, game, percent:int):
	var target := "booth"
	var context := previous if screen in ["help","gear","receipt"] else screen
	if context=="market": target = "market"
	if context in ["","boss_intro"]:
		match game.s.phase:
			"lost": target = ""
			"play","keep": target = "boss" if game.boss() else ["play","station","fair","casino"][int(game.s.round)/4]
	if current==target and volume==percent: return
	current = target
	volume = percent
	set_process(true)

func _process(delta):
	var fading := false
	for key in players:
		var player: AudioStreamPlayer = players[key]
		var goal := volume/100.0 if key==current else 0.0
		var level: float = move_toward(levels[key],goal,delta/FADE_SECONDS)
		levels[key] = level
		player.volume_linear = level*MIX_GAIN
		# Keep the current playback position through short shop visits.
		if level==0:
			if player.playing: player.stream_paused = true
		elif player.stream_paused:
			player.stream_paused = false
		elif not player.playing:
			player.play()
		if level!=goal: fading = true
	set_process(fading)
