extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


const SPEED = 500.0
const JUMP_VELOCITY = -1000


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
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	if direction == 1:
		animated_sprite_2d.flip_h = false
	else: 
		animated_sprite_2d.flip_h = true
	move_and_slide()
