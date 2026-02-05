extends Node3D

@export var damage = 100
@export var shake_intensity = 0.5

func _ready():
	if has_node("GPUParticles3D"):
		$GPUParticles3D.emitting = true
	
	# Περιμένουμε για να προλάβει το Area3D να βρει τους εχθρούς
	await get_tree().physics_frame
	await get_tree().physics_frame

	# Camera Shake
	var player = get_tree().get_first_node_in_group("Player")
	if player and player.has_method("apply_shake"):
		var dist = global_position.distance_to(player.global_position)
		if dist < 15.0:
			player.apply_shake(shake_intensity * (1.0 - dist/15.0))

	# Raycast Logic
	var bodies = $Area3D.get_overlapping_bodies()
	print("Βρέθηκαν ", bodies.size(), " αντικείμενα στην εμβέλεια.") # Πόσους βρήκε;
	
	for body in bodies:
		if body.has_method("hit"):
			
			var space_state = get_world_3d().direct_space_state
			
			var from_pos = global_position + Vector3(0, 0.5, 0)
			var to_pos = body.global_position + Vector3(0, 0.5, 0)
			
			var query = PhysicsRayQueryParameters3D.create(from_pos, to_pos)
			query.exclude = [self]
			
			var result = space_state.intersect_ray(query)
			
			if result and result.collider == body:
				body.hit(damage)
			else:
				if result:
					print(body.name, " γλίτωσε. Εμπόδιο: ", result.collider.name)
				else:
					print(body.name, " γλίτωσε (Άγνωστο)")
		else:
			# Βρήκε κάτι (τοίχο ή πάτωμα) που δεν είναι εχθρός
			print("Αγνοήθηκε το: ", body.name)

	await get_tree().create_timer(2.0).timeout
	queue_free()
