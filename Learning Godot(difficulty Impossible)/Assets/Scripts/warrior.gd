extends CharacterBody2D
@onready var player: Player = $"../Player"
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hitbox: CollisionShape2D = $Area2D/CollisionShape2D
@onready var attack_area: Area2D = $Area2D
signal boss_died

const SPEED = 400.0
const JUMP_VELOCITY = -400.0
var direction = 1
var compare_player_position = 1
var health = 15
var is_ded = false
var is_attacking = false
var player_is_alive = true

func take_damage() -> void:
	Global.hitstun()
	hitflash()
	health -= 1
	

func die() -> void:
	boss_died.emit()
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

func attack() -> void:
	is_attacking = true
	animated_sprite_2d.play("Attack")
	await animated_sprite_2d.animation_finished
	is_attacking = false

func _physics_process(delta: float) -> void:
	if not is_ded and player_is_alive:
		if is_attacking:
			if animated_sprite_2d.frame == 9 or animated_sprite_2d.frame == 10:
				attack_hitbox.set_deferred("disabled", false)
			else:
				attack_hitbox.set_deferred("disabled", true)
		else:
			attack_hitbox.set_deferred("disabled", true)
		if abs(velocity.x) > 0 and not is_attacking:
			animated_sprite_2d.play("Run")
		elif not is_attacking:
			animated_sprite_2d.play("Idle")
		if abs(player.position.x - position.x) > 100:
			if(player.position.x - position.x) > 0:
				compare_player_position = 1
				animated_sprite_2d.flip_h = false
				attack_area.scale.x = 1
			else:
				compare_player_position = -1
				animated_sprite_2d.flip_h = true
				attack_area.scale.x = -1
			velocity.x = SPEED * compare_player_position
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
		if  player.is_on_floor() and abs(player.position.x - position.x) < 100:
				attack()
		if not is_on_floor():
			velocity += get_gravity() * delta
		if health <= 0:
			die()
		if not player.is_alive:
			player_is_alive = false
		

	move_and_slide()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.take_damage(2)
