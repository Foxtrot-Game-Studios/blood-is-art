extends Camera3D

@export var camera_height: float = 100.0
@export var camera_size: float = 20.0

var PAN_SPEED: float = 10.0
var PAN_MULT: float = 0.1
var PAN_THRESHOLD: float = 0.4
var RAY_LENGTH: float = 1000.0

var map: PanelContainer
var player: CharacterBody3D

signal select

func _ready() -> void:
	player = globals.player
	map = $"../../.."

func _process(delta: float) -> void:
	if map.visible:
		var viewport := get_viewport()
		var mouse_pos := viewport.get_mouse_position()
		var percent_pos := (mouse_pos / viewport.get_visible_rect().size)
		
		var coords := project_ray_origin(mouse_pos)
		var from := Vector3(coords.x, 1000.0, coords.z)
		var to := Vector3(coords.x, -1000.0, coords.z)
			
		if Input.is_action_just_pressed("left_click"):
			var space_state := get_world_3d().direct_space_state
			var query := PhysicsRayQueryParameters3D.create(from, to, 32)
			var result := space_state.intersect_ray(query)
	
			if not result.is_empty():
				select.emit()
	
		var weight = PAN_SPEED * delta * (PAN_MULT * percent_pos.distance_to(Vector2(0.5, 0.5)))
		size = camera_size
		global_position = globals.lerpcap(global_position, 
			Vector3(from.x, player.global_position.y + camera_height, coords.z), weight)
