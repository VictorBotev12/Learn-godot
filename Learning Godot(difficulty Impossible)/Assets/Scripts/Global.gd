extends Node

signal kills_changed(how_many: int)

var kills = 0

func kill_happened() -> void:
	kills+=1
	kills_changed.emit(kills)
