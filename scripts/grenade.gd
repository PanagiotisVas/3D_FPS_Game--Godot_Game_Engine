extends RigidBody3D

@export var explosion_scene: PackedScene 
@export var fuse_time = 3.0

func _ready():
	# Ξεκινάei την αντίστροφη μέτρηση
	await get_tree().create_timer(fuse_time).timeout
	explode()

func explode():
	if explosion_scene:
		var explosion = explosion_scene.instantiate()
		if "damage" in explosion:
			explosion.damage = 100
		
		get_tree().root.add_child(explosion)
		
		#Την μεταφέρουμε εκεί που είναι η χειροβομβίδα τώρα
		explosion.global_position = global_position
		
	queue_free()
