extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 300.0
var direction = 1
var health = 3
var is_ded = false

func hit_flash() -> void:
	var mat = animated_sprite_2d.material
	if mat:
		mat.set_shader_parameter("range", 1)
		var tween := create_tween()
		tween.tween_property(mat, "shader_parameter/range", 0.0, 0.15)

func take_damage() -> void:
	if not is_ded:
		Global.hitstun()
		hit_flash() 
		health -= 1
		if health <= 0:
			die()

func die() -> void:
	is_ded = true
	animated_sprite_2d.play("Die")
	await animated_sprite_2d.animation_finished
	Global.kill_happened()
	queue_free()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	if not is_ded:
		if direction:
			velocity.x = direction * SPEED 
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
		if direction == 1:
			animated_sprite_2d.flip_h = true
		else:
			animated_sprite_2d.flip_h = false
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	move_and_slide()
	if is_on_wall():
		direction *= -1
	for i in get_slide_collision_count():
		var collider = get_slide_collision(i).get_collider()
		if collider.name == "Player" and not is_ded:
			collider.take_damage()
