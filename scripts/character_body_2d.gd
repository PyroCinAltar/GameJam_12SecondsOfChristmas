extends CharacterBody2D

const SPEED = 150.0
const JUMP_VELOCITY = -400.0

var speed_multiplier: float = 1.0
var can_double_jump: bool = false
var has_double_jumped: bool = false
var is_shielded: bool = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		has_double_jumped = false

	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif can_double_jump and not has_double_jumped:
			velocity.y = JUMP_VELOCITY
			has_double_jumped = true

	var current_speed := SPEED * speed_multiplier
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	move_and_slide()

func apply_powerup(data: PowerupData) -> void:
	match data.type:
		PowerupData.Type.SPEED:
			speed_multiplier = data.multiplier
			await get_tree().create_timer(data.duration).timeout
			speed_multiplier = 1.0
		PowerupData.Type.DOUBLE_JUMP:
			can_double_jump = true
			await get_tree().create_timer(data.duration).timeout
			can_double_jump = false
		PowerupData.Type.SHIELD:
			is_shielded = true
			await get_tree().create_timer(data.duration).timeout
			is_shielded = false
