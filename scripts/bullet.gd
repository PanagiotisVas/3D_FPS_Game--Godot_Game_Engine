extends GPUParticles3D

@onready var audio = $AudioStreamPlayer3D

func _ready():
	emitting = true
	
	if not audio.playing:
		audio.play()

func _process(delta):
	# Διαγράφεται αν τελειώσουν και οι σπίθες και ο ήχος
	if not emitting and not audio.playing:
		queue_free()
