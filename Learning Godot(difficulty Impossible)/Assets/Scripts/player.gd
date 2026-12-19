extends CharacterBody2D
class_name Player
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

signal healthChanged

const SPEED = 500.0
const JUMP_VELOCITY = -1000
var can_move = true
var health = 5
var can_be_damaged = true

func take_damage() -> void:
	if not can_be_damaged:
		return
	else:
		health -= 1
		can_be_damaged = false
		healthChanged.emit()
		if health <= 0:
			die()
		await get_tree().create_timer(2).timeout
		can_be_damaged = true

func die() -> void:
	can_move = false

func _physics_process(delta: float) -> void:
	#Change the animations
	if (velocity.x<0 or velocity.x>0) and is_on_floor():
		animated_sprite_2d.animation = "WalkAnimation"
	else:
		if (not (velocity.x<0 or velocity.x>0)) and is_on_floor():
			animated_sprite_2d.animation = "IdleAnimation"
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		if velocity.y>0:
			animated_sprite_2d.animation = "StartJump"
		else:
			if not is_on_floor():
				animated_sprite_2d.animation = "MidJump"
			

	# Handle jump.
	if can_move:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
		if direction == 1:
			animated_sprite_2d.flip_h = false
		elif direction == -1: 
			animated_sprite_2d.flip_h = true
		move_and_slide()
