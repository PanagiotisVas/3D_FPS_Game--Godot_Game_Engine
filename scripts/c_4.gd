extends RigidBody3D

@export var explosion_scene: PackedScene 

func detonate():
	if explosion_scene:
		var explosion = explosion_scene.instantiate()
		
		if "damage" in explosion:
			explosion.damage = 200
		#Μεγαλύτερη έκρηξη
		explosion.scale = Vector3(1.5, 1.5, 1.5)

		get_tree().root.add_child(explosion)
		explosion.global_position = global_position
		
	# Καταστροφή της C4
	queue_free()
