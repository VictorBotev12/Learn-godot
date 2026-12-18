extends Node2D

var level:int = 1
var current_level_root: Node = null

func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	_load_level(level)

func _load_level(current_level: int) -> void:
	if current_level_root:
		remove_child(current_level_root)
		current_level_root.queue_free()
	var level_path = "res://Assets/Scenes/Rooms/room_%s.tscn" %current_level
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)

func _setup_level(level_root: Node) -> void:
	var exit = $LevelRoot.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)


func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		level+=1	
		print(level)
		body.can_move = false
		call_deferred("_load_level", (level))
