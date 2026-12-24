extends Node


signal kills_changed(how_many: int)
signal player_health_changed(remaining_health: int)
signal died_signal()
signal player_talked()

const MAX_KILLS = 12
const PLAYER_MAX_HEALTH = 10
var kills = 0
var player_health = PLAYER_MAX_HEALTH

func heal_player(amount := 1) -> void:
	player_health += amount
	if player_health > PLAYER_MAX_HEALTH:
		player_health = PLAYER_MAX_HEALTH
	player_health_changed.emit(player_health)

func hitstun() -> void:
	Engine.time_scale = 0.07
	await get_tree().create_timer(0.015).timeout
	Engine.time_scale = 1

func kill_happened() -> void:
	kills+=1
	kills_changed.emit(kills)

func take_damage(amount := 1) -> void:
	player_health -= amount
	player_health_changed.emit(player_health)
	
func player_died() -> void:
	died_signal.emit()

func player_talk() -> void:
	player_talked.emit()
