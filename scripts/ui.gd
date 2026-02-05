extends CanvasLayer

@onready var ammo_label = %AmmoLabel
@onready var c4_label = $C4Label
@onready var anim_player = $AnimationPlayer

func update_ammo(current, max_ammo):
	ammo_label.text = "Ammo: " + str(current) + " / " + str(max_ammo)

func show_c4_warning(show: bool):
	c4_label.visible = show
	if show:
		anim_player.play("blink")
	else:
		anim_player.stop()
