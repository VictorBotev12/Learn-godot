extends ProgressBar

var player : Player
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	value = (Global.player_health * 10)
	Global.player_health_changed.connect(on_player_damaged)

func on_player_damaged(health: int):
	value = health * 10
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
