extends CharacterBody2D

const SPEED := 380.0
const JUMP_VELOCITY := -680.0
const DOUBLE_JUMP_VELOCITY := -620.0
const COYOTE_TIME := 0.12
const MAX_JUMPS := 2

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var coyote_timer := 0.0
var jumps_used := 0
var max_distance := 0.0
var speed_multiplier := 1.0
var jump_multiplier := 1.0
var zone_speed_multiplier := 1.0

const ACCEL_AIR := 25.0
const ACCEL_GROUND := 50.0
const FRICTION = 10.0

var current_accel := ACCEL_GROUND if is_on_floor() else ACCEL_AIR


func _physics_process(delta: float) -> void:
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		jumps_used = 0
	else:
		coyote_timer -= delta
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_up"):
		if coyote_timer > 0.0 and jumps_used == 0:
			velocity.y = JUMP_VELOCITY * jump_multiplier
			jumps_used = 1
			coyote_timer = 0.0
			anim.frame = 0
			anim.play("jump")
		elif jumps_used < MAX_JUMPS:
			velocity.y = DOUBLE_JUMP_VELOCITY * jump_multiplier
			jumps_used += 1
			anim.frame = 0
			anim.play("jump")

	if Input.is_action_just_released("ui_up") and velocity.y < 0.0:
		velocity.y *= 0.5

	var direction := Input.get_axis("ui_left", "ui_right")
	#velocity.x = direction * SPEED * speed_multiplier * zone_speed_multiplier
	var x_input :float = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	var velocity_weight : float = delta * (current_accel if x_input else FRICTION)
	velocity.x = lerp(velocity.x, x_input*SPEED*speed_multiplier*zone_speed_multiplier, velocity_weight) 

	move_and_slide()
	update_animation(direction)

	var current_dist := global_position.length() / 48.0
	if current_dist > max_distance:
		max_distance = current_dist

func update_animation(direction: float) -> void:
	if direction != 0.0:
		anim.flip_h = direction < 0.0

	if not is_on_floor():
		if anim.animation != "jump":
			anim.play("jump")
	elif direction != 0.0:
		if anim.animation != "run":
			anim.play("run")
	else:
		if anim.animation != "idle":
			anim.play("idle")

func apply_powerup(data: Resource) -> void:
	if not data:
		return
	var powerup_type: int = data.get("type") if data.get("type") != null else 0
	var mult: float = data.get("multiplier") if data.get("multiplier") else 1.5
	var dur: float = data.get("duration") if data.get("duration") else 5.0

	if powerup_type == 0:
		speed_multiplier = mult
		await get_tree().create_timer(dur).timeout
		speed_multiplier = 1.0
	elif powerup_type == 1:
		jump_multiplier = mult
		await get_tree().create_timer(dur).timeout
		jump_multiplier = 1.0
