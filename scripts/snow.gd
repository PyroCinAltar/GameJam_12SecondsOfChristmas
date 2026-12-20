extends CanvasLayer

@onready var particles: GPUParticles2D = $SnowParticles

var enabled: bool = true:
	set(value):
		enabled = value
		visible = value
		if particles:
			particles.emitting = value

func toggle() -> void:
	enabled = not enabled
