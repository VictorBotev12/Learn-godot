extends Node2D

@onready var music_player: AudioStreamPlayer = $MusicPlayer
@export_multiline var level_music: Array[String] = []
var level:int = 0
var current_level_root: Node = null
var no_level_path = "res://Assets/Scenes/Rooms/end_credit.tscn"
var no_level_brutal_path = "res://Assets/Scenes/Rooms/end_credit_brutal.tscn"
var death_path = "res://Assets/Scenes/Rooms/death_screen.tscn"

func play_song() -> void:
	if music_player.stream.resource_path == level_music[level]:
		return
	var new_song := load(level_music[level]) as AudioStream
	music_player.stream = new_song
	music_player.play()

func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	_load_level(level)
	Global.died_signal.connect(on_player_died)

func on_player_died() -> void:
	if current_level_root:
		remove_child(current_level_root)
		current_level_root.queue_free()
	current_level_root = load(death_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)

func _load_level(current_level: int) -> void:
	if current_level_root:
		remove_child(current_level_root)
		current_level_root.queue_free()
	var level_path = "res://Assets/Scenes/Rooms/room_%s.tscn" %current_level
	if not ResourceLoader.exists(level_path):
		if Global.kills >= Global.MAX_KILLS:
			current_level_root = load(no_level_brutal_path).instantiate()
			add_child(current_level_root)
			current_level_root.name = "LevelRoot"
			_setup_level(current_level_root)
		else:
			current_level_root = load(no_level_path).instantiate()
			add_child(current_level_root)
			current_level_root.name = "LevelRoot"
			_setup_level(current_level_root)
		return
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	play_song()

func _setup_level(level_root: Node) -> void:
	var exit = $LevelRoot.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)


func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		level+=1
		body.can_move = false
		call_deferred("_load_level", (level))


func _on_music_player_finished() -> void:
	music_player.play()
