extends StaticBody3D

var is_activated: bool = false
var teleport_offset: Vector3 = Vector3(0, 8, 0)

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass
	#if is_activated:
		#globals.player.velocity = Vector3.ZERO
		#globals.player.global_position = global_position + teleport_offset

func _on_body_entered(body: Node3D) -> void:
	if not is_activated and body.name == "Player":
		is_activated = true
