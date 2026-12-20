extends Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	text = "Kills: %d" %Global.kills
	Global.kills_changed.connect(on_kills_changed)

func on_kills_changed(kills: int) -> void:
	text = "Kills: %d" %kills

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
