extends CharacterBody2D

const SPEED := 380.0
const JUMP_VELOCITY := -680.0
const COYOTE_TIME := 0.12

var coyote_timer := 0.0
var max_distance := 0.0

func _physics_process(delta: float) -> void:
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer -= delta
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		coyote_timer = 0.0

	if Input.is_action_just_released("ui_accept") and velocity.y < 0.0:
		velocity.y *= 0.5

	if Input.is_action_pressed("ui_down") and is_on_floor():
		position.y += 2.0

	var direction := Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * SPEED

	move_and_slide()

	var current_dist := global_position.length() / 48.0
	if current_dist > max_distance:
		max_distance = current_dist
