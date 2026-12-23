class_name Burst
extends CPUParticles2D


func _ready() -> void:
	finished.connect(queue_free)
	emitting = true
