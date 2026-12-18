extends Area2D
@onready var collisionShape: CollisionShape2D = $CollisionShape2D
func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	var camera := body.get_node_or_null("Camera2D") as Camera2D
	if not camera:
		return
	var shape = collisionShape.shape as RectangleShape2D
	camera.limit_left = (collisionShape.global_position.x - (shape.size.x/2))
	camera.limit_right = (collisionShape.global_position.x + (shape.size.x/2))
	camera.limit_top = (collisionShape.global_position.y - (shape.size.y/2))
	camera.limit_bottom = (collisionShape.global_position.y + (shape.size.y/2))
