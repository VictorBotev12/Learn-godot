extends CharacterBody2D
class_name Player
@onready var attacking_hitbox_area: Area2D = $AnimatedSprite2D/HitboxAttacking
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var attacking_hitbox: CollisionShape2D = $AnimatedSprite2D/HitboxAttacking/Hitbox 


const SPEED = 500.0
const JUMP_VELOCITY = -1000
const AIR_DASH_VELOCITY = 500
var can_move = true
var can_be_damaged = true
var is_attacking = false
var enemies_killed = 0
var is_sheilding = false
var has_dashed = false
var can_act = true
var is_alive = true
var was_on_floor = true
var can_jump = true

func coyote_jump() -> void:
	can_jump = true
	await get_tree().create_timer(0.1).timeout
	can_jump = false

func hit_flash() -> void:
	var mat = animated_sprite_2d.material
	if mat:
		mat.set_shader_parameter("range", 1)
		var tween := create_tween()
		tween.tween_property(mat, "shader_parameter/range", 0.0, 0.15)

func air_dash(facing_direction: int) -> void:
	if not has_dashed:
		can_act = false
		has_dashed = true
		velocity.x += AIR_DASH_VELOCITY * facing_direction * 2
		velocity.y = AIR_DASH_VELOCITY * -2
		await get_tree().create_timer(.2).timeout
		velocity.x = move_toward(velocity.x, 0, SPEED)
		can_act = true

func take_damage(amount := 1) -> void:
	if not can_be_damaged or is_sheilding:
		return
	else:
		hit_flash()
		Global.hitstun()
		Global.take_damage(amount)
		can_be_damaged = false
		await get_tree().create_timer(0.8).timeout
		can_be_damaged = true

func die() -> void: 
	is_alive = false
	can_move = false
	animated_sprite_2d.play("Die")
	await animated_sprite_2d.animation_finished
	queue_free()
	Global.player_died()

func attack() -> void:
	is_attacking = true
	animated_sprite_2d.play("Attack")
	await animated_sprite_2d.animation_finished
	is_attacking = false

func _on_frame_change() -> void:
	if attacking_hitbox == null:
		return
	if is_attacking:
		if animated_sprite_2d.frame == 3 or animated_sprite_2d.frame == 4:
			attacking_hitbox.set_deferred("disabled", false)
		else:
			attacking_hitbox.set_deferred("disabled", true)
	else:
		attacking_hitbox.set_deferred("disabled", true)
	if is_on_floor():
		was_on_floor = true
		can_jump = true
	if not is_on_floor() and was_on_floor:
		coyote_jump()
		was_on_floor = false

func _physics_process(delta: float) -> void:
	#Change the animations
	if (velocity.x<0 or velocity.x>0) and is_on_floor() and not is_attacking and not is_sheilding and can_move:
		animated_sprite_2d.play("WalkAnimation")
	else:
		if (not (velocity.x<0 or velocity.x>0)) and is_on_floor() and not is_attacking and not is_sheilding and can_move:
			animated_sprite_2d.play("IdleAnimation")
	if Input.is_action_just_pressed("attack") and is_on_floor() and not is_sheilding and can_move:
			attack()
	if Input.is_action_just_pressed("sheild"):
		if not is_sheilding and not is_attacking:
			if is_on_floor():
				is_sheilding = true
				animated_sprite_2d.play("Sheild")
		else:
			is_sheilding = false
			animated_sprite_2d.play("IdleAnimation")
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		if velocity.y>0 and not is_attacking:
			animated_sprite_2d.play("StartJump")
		else:
			if not is_on_floor() and not is_attacking:
				animated_sprite_2d.play("MidJump")
			
	if is_on_floor():
		has_dashed = false
	
	# Handle jump.
	if can_move and not is_sheilding:
		if Input.is_action_just_pressed("jump") and can_jump and not is_attacking:
			velocity.y = JUMP_VELOCITY
		
		var direction := Input.get_axis("left", "right")
		if direction and can_act:
			velocity.x = direction * SPEED
		else:
			if not has_dashed and can_act:
				velocity.x = move_toward(velocity.x, 0, SPEED)
		if direction == 1:
			animated_sprite_2d.flip_h = false
			attacking_hitbox_area.scale.x = 1
		elif direction == -1: 
			animated_sprite_2d.flip_h = true
			attacking_hitbox_area.scale.x = -1
		if not is_on_floor() and Input.is_action_just_pressed("airdash"):
			air_dash(direction)
		if Input.is_action_just_pressed("talk"):
			Global.player_talk()
		if Global.player_health <= 0:
			die()
		move_and_slide()


func _on_hitbox_attacking_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage") and not body.name == "Player":
		body.take_damage()
