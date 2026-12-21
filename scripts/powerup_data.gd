class_name PowerupData
extends Resource

enum Type { SPEED, DOUBLE_JUMP, SHIELD }

@export var type: Type
@export var icon: Texture2D
@export var duration: float = 5.0
@export var multiplier: float = 1.5
