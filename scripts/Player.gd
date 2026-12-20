extends CharacterBody2D

const SPEED := 380.0
const JUMP_VELOCITY := -680.0
const DOUBLE_JUMP_VELOCITY := -620.0
const COYOTE_TIME := 0.12
const MAX_JUMPS := 2

var coyote_timer := 0.0
var jumps_used := 0
var max_distance := 0.0

func _physics_process(delta: float) -> void:
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		jumps_used = 0
	else:
		coyote_timer -= delta
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_up"):
		if coyote_timer > 0.0 and jumps_used == 0:
			velocity.y = JUMP_VELOCITY
			jumps_used = 1
			coyote_timer = 0.0
		elif jumps_used < MAX_JUMPS:
			velocity.y = DOUBLE_JUMP_VELOCITY
			jumps_used += 1

	if Input.is_action_just_released("ui_up") and velocity.y < 0.0:
		velocity.y *= 0.5

	var direction := Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * SPEED

	move_and_slide()

	var current_dist := global_position.length() / 48.0
	if current_dist > max_distance:
		max_distance = current_dist
