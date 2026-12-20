extends CanvasLayer

@onready var particles: GPUParticles2D = $SnowParticles

var enabled: bool = true:
	set(value):
		enabled = value
		visible = value
		if particles:
			particles.emitting = value

var _time: float = 0.0

func _process(delta: float) -> void:
	if not enabled:
		return
	_time += delta
	var mat := particles.process_material as ParticleProcessMaterial
	if mat:
		mat.gravity.x = sin(_time * 0.8) * 35.0

func toggle() -> void:
	enabled = not enabled
