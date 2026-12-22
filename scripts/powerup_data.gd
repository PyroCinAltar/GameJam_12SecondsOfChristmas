class_name PowerupData
extends Resource

enum Type { SPEED, JUMP }

@export var type: Type
@export var icon: Texture2D
@export var duration: float = 2.0
@export var multiplier: float = 2.0
