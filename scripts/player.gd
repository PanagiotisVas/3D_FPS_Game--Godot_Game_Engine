extends CharacterBody3D

@export var impact_effect: PackedScene
@export var grenade_scene: PackedScene
@export var c4_scene: PackedScene 


@export var jump_velocity = 4.5
@export var mouse_sensitivity = 0.002
@export var throw_force = 8.0

@onready var head = $Head
@onready var collision_shape = $CollisionShape3D
@onready var ray_cast = $RayCast3D
@onready var ui = $UI


# Ρυθμίσεις όπλου
@onready var weapon_pivot = $Head/Camera3D/WeaponPivot
@onready var gun_anim = $Head/Camera3D/WeaponPivot/Gun/AnimationPlayer
@onready var bullet_ray = $Head/Camera3D/BulletRay
@onready var gun_sound = $Head/Camera3D/WeaponPivot/Gun/GunSound
@onready var reload_sound = $Head/Camera3D/WeaponPivot/Gun/ReloadSound

# Ρυθμίσεις grenade
@onready var camera = $Head/Camera3D

@export var max_ammo = 30
var current_ammo = 30

var is_reloading = false

# Ρυθμίσεις c4
var active_c4 = null

# Explosion Shake settings
var shake_strength: float = 0.0
var shake_fade: float = 5.0

#Ταχύτητες
const NORMAL_SPEED = 5.0
const ADS_SPEED = 2.5      # Πιο αργό όταν σημαδεύει
const CROUCH_SPEED = 2.0   # Ακόμα πιο αργό όταν σκύβει

# Θέση HIP (Κανονική)
var hip_position = Vector3(0.024, -0.2, -0.311)
var hip_rotation = Vector3(9.3, 136, -24.8)

# Θέση ADS (Σκόπευση)
var ads_position = Vector3(0.02, -0.092, -0.244)
var ads_rotation = Vector3(0, 96.5, -5.7)

# Toggle Aim
var is_aiming = false
# Τρέχουσα ταχύτητα
var current_speed = NORMAL_SPEED

# Weapon Sway settings
var sway_amount = 0.01
var sway_speed = 10.0

# Crouch settings
var normal_height = 2.0
var crouch_height = 1.0
var base_height = 0.8 

# Head Bob settings
const BOB_FREQ = 2.4
const BOB_AMP = 0.08
var t_bob = 0.0

# Laser Settings
var laser_sprite : Sprite3D


var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ui.update_ammo(current_ammo, max_ammo)
	ui.show_c4_warning(false)
	
	#Δημιουργία Laser
	laser_sprite = Sprite3D.new()
	
	var tex = GradientTexture2D.new()
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL 
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	
	var grad = Gradient.new()
	grad.set_color(0, Color(2, 0, 0, 1))
	grad.set_color(1, Color(1, 0, 0, 0))
	tex.gradient = grad
	
	laser_sprite.texture = tex
	
	laser_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	laser_sprite.pixel_size = 0.005 
	laser_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	laser_sprite.modulate = Color(1, 1, 1, 1)
	
	laser_sprite.no_depth_test = true 
	
	get_tree().root.add_child.call_deferred(laser_sprite)
	laser_sprite.visible = false

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))
	
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Toggle Aim
	if event.is_action_pressed("aim"):
		if not is_reloading:
			is_aiming = not is_aiming
	# Shoot
	if event.is_action_pressed("shoot"):
		if is_aiming:
			shoot()
	# Reload Button
	if event.is_action_pressed("reload"):
		reload()
	# Throw Grenade
	if event.is_action_pressed("throw_grenade"):
		throw_grenade()
	# Throw C4
	if event.is_action_pressed("c4_action"):
		handle_c4()

func _physics_process(delta):
	# Βαρύτητα
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	if shake_strength > 0:
		# Fade out
		shake_strength = lerp(shake_strength, 0.0, shake_fade * delta)
		
		# Κουνιέται η κάμερα τυχαία
		camera.h_offset = randf_range(-shake_strength, shake_strength)
		camera.v_offset = randf_range(-shake_strength, shake_strength)

	# Προτεραιότητα Ταχύτητας: Crouch > Aim > Normal
	if Input.is_action_pressed("crouch"):
		crouch(true)
		current_speed = CROUCH_SPEED
	else:
		if not ray_cast.is_colliding(): # Σήκω μόνο αν δεν έχει εμπόδιο
			crouch(false)
			
		# Αν σημαδεύει, μειώνεται η ταχύτητα ταχύτητα
		if is_aiming:
			current_speed = ADS_SPEED
		else:
			current_speed = NORMAL_SPEED

	# Άλμα
	if Input.is_action_just_pressed("jump") and is_on_floor() and not Input.is_action_pressed("crouch"):
		velocity.y = jump_velocity

	# Κίνηση
	var input_dir = Input.get_vector("left", "right", "forward", "backward")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	# Head Bob
	t_bob += delta * velocity.length() * float(is_on_floor())
	var bob_pos = Vector3.ZERO
	bob_pos.y = sin(t_bob * BOB_FREQ) * BOB_AMP
	head.position.y = base_height + bob_pos.y

	move_and_slide()
	
	# Θέση όπλου
	var target_pos = hip_position
	var target_rot = hip_rotation
	
	if is_aiming:
		target_pos = ads_position
		target_rot = ads_rotation
	
	# Το sway παίζει μόνο αν κινείται και δεν σημαδεύει
	if velocity.length() > 2.0 and is_on_floor() and not is_aiming:
		var time = Time.get_ticks_msec() / 1000.0
		target_pos.y += sin(time * sway_speed) * sway_amount
		target_pos.x += cos(time * sway_speed * 0.5) * sway_amount
	
	# Ομαλή μετάβαση
	weapon_pivot.position = weapon_pivot.position.lerp(target_pos, delta * 12.0)
	weapon_pivot.rotation_degrees = weapon_pivot.rotation_degrees.lerp(target_rot, delta * 12.0)
	
	# Εμφανίζουμε το λέιζερ μόνο όταν σημαδεύει
	if is_aiming and not is_reloading: 
		bullet_ray.force_raycast_update()
		
		if bullet_ray.is_colliding():
			laser_sprite.visible = true
			var hit_point = bullet_ray.get_collision_point()
			
			laser_sprite.global_position = hit_point
		else:
			laser_sprite.visible = false
	else:
		laser_sprite.visible = false

#Crouch
func crouch(state: bool):
	if state:
		collision_shape.shape.height = crouch_height
		collision_shape.position.y = -0.5
		base_height = 0.2 
	else:
		collision_shape.shape.height = normal_height
		collision_shape.position.y = 0.0
		base_height = 0.8 

func shoot():
	if is_reloading:
		return
	if current_ammo > 0: 
		if not gun_anim.is_playing():
			current_ammo -= 1
			ui.update_ammo(current_ammo, max_ammo)
			
			gun_anim.play("MyAnims/recoil")
			gun_sound.play()
			
			if bullet_ray.is_colliding():
				var collider = bullet_ray.get_collider()
				var hit_point = bullet_ray.get_collision_point()
				var hit_normal = bullet_ray.get_collision_normal()
				
				if impact_effect:
					var impact = impact_effect.instantiate()
					get_tree().root.add_child(impact)
					impact.global_position = hit_point
					
					if hit_normal.is_normalized() and hit_normal != Vector3.UP:
						impact.look_at(hit_point + hit_normal, Vector3.UP)
				
				print("Πέτυχα τον: ", collider.name)
				
				if collider.has_method("hit"):
					collider.hit()
	else:
		reload()

				
func throw_grenade():
	if grenade_scene:
		var grenade = grenade_scene.instantiate()
		
		# Την βάζουμε στον "κόσμο" (root), όχι πάνω στον παίκτη
		get_tree().root.add_child(grenade)
		
		# Την εμφανίζουμε μπροστά από την κάμερα
		# (-transform.basis.z είναι το "μπροστά")
		var spawn_pos = camera.global_position - camera.global_transform.basis.z * 1.0
		grenade.global_position = spawn_pos
		
		# Της δίνουμε κλωτσιά (Impulse) προς τα εκεί που κοιτάμε
		var direction = -camera.global_transform.basis.z
		grenade.apply_impulse(direction * throw_force)
		
func apply_shake(intensity):
	shake_strength = intensity
	

func handle_c4():
	#Τοποθέτηση
	if active_c4 == null:
		if c4_scene:
			var c4_instance = c4_scene.instantiate()
			get_tree().root.add_child(c4_instance)
			
			var spawn_pos = camera.global_position - camera.global_transform.basis.z * 1.0
			c4_instance.global_position = spawn_pos
			
			# Αποθηκεύουμε τη βόμβα στη μεταβλητή για να την θυμόμαστε
			active_c4 = c4_instance
			print("C4 Τοποθετήθηκε. Πάτα ξανά για έκρηξη.")
			ui.show_c4_warning(true)
			
	#Έκρηξη, αν πάρχει ήδη βόμβα
	else:
		if is_instance_valid(active_c4):
			active_c4.detonate()

		active_c4 = null
		ui.show_c4_warning(false)
		

func reload():
	if is_reloading or current_ammo == max_ammo:
		return
		
	print("Reloading...")
	is_reloading = true
	
	is_aiming = false
	current_speed = NORMAL_SPEED
	
	gun_anim.play("MyAnims/reload")
	reload_sound.play()
	
	await gun_anim.animation_finished
	
	current_ammo = max_ammo
	ui.update_ammo(current_ammo, max_ammo)
	is_reloading = false
	print("Reload Complete")
	
func _exit_tree():
	if laser_sprite:
		laser_sprite.queue_free()
