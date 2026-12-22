extends CharacterBody2D
@onready var player: Player = $"../Player"
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var compare_player_position = 1
var health = 15
var is_ded = false

func take_damage() -> void:
	Global.hitstun()
	hitflash()
	health -= 1
	

func die() -> void:
	is_ded = true
	Global.kill_happened()
	animated_sprite_2d.play("Death")
	await animated_sprite_2d.animation_finished
	queue_free()

func hitflash() -> void:
	var mat = animated_sprite_2d.material
	if mat:
		mat.set_shader_parameter("range", 1)
		var tween := create_tween()
		tween.tween_property(mat, "shader_parameter/range", 0.0, 0.15)

func _physics_process(delta: float) -> void:
	if not is_ded:
		if abs(velocity.x) > 0:
			animated_sprite_2d.play("Run")
		else:
			animated_sprite_2d.play("Idle")
		if player.is_on_floor() and abs(player.position.x - position.x) > 100:
			if(player.position.x - position.x) > 0:
				compare_player_position = 1
			else:
				compare_player_position = -1
			velocity.x = SPEED * compare_player_position
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
		if not is_on_floor():
			velocity += get_gravity() * delta
		if health <= 0:
			die()

	move_and_slide()
