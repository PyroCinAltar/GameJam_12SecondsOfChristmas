extends Area2D

@export var data: PowerupData
@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	if data and data.icon:
		sprite.texture = data.icon
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("apply_powerup") and data:
		body.apply_powerup(data)
		queue_free()
