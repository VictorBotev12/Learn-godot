extends CharacterBody2D
@onready var player: Player = $Player

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var compare_player_position = 1


func _physics_process(delta: float) -> void:
	if player.is_on_floor() and abs(player.position.x - position.x) > 20:
		if(player.position.x - position.x) > 0:
			compare_player_position = 1
		else:
			compare_player_position = -1
	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()
