extends Camera3D

@export var camera_height: float = 100.0
@export var camera_size: float = 20.0

var player: CharacterBody3D

func _ready() -> void:
	player = globals.player

func _process(delta: float) -> void:
	size = camera_size
	position = Vector3(0, camera_height, 0)
