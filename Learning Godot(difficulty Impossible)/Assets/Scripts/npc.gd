extends Area2D
@export_multiline var dialogue: Array[String] = []
@export var killed_enemy_choices: Array[bool] = []
@onready var label: Label = $Label
@onready var coll = $CollisionShape2D


var player_is_inside = false
var current_line = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.player_talked.connect(on_player_talk)
	label.hide()
	coll.set_deferred("disabled", false)
func on_player_talk() -> void:
	if player_is_inside:
		if(current_line >= dialogue.size()):
			label.hide()
			Global.heal_player(2)
			return
		if not Global.kills and killed_enemy_choices[current_line]:
			current_line += 1
			on_player_talk()
			return
		label.show()
		label.text = dialogue[current_line]
		current_line+=1


func _on_body_entered(body) -> void:
	if body.name == "Player": 
		player_is_inside = true 


func _on_body_exited(body) -> void:
	if body.name == "Player":
		player_is_inside = false
