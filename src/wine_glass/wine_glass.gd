extends Node3D


const SENS: float = 0.005


var wine_material: ShaderMaterial
var offset := Vector2.ZERO
var torque := Vector2.ZERO
var wine_ang_x: float = 0.0
var wine_ang_z: float = 0.0


@onready var hand: Node3D = $Hand
@onready var glass: MeshInstance3D = $Hand/Glass
@onready var wine: MeshInstance3D = $Hand/Glass/Wine


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	wine_material = wine.material_override
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		offset.x += event.screen_relative.x * SENS
		offset.y += event.screen_relative.y * SENS
		torque.y += event.screen_relative.x * SENS
		torque.x += event.screen_relative.y * SENS


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	hand.position.x = lerpf(hand.position.x, offset.x, 0.05)
	hand.position.z = lerpf(hand.position.z, offset.y, 0.05)
	hand.rotation.x = lerp_angle(hand.rotation.x, -torque.x, 0.1)
	hand.rotation.z = lerp_angle(hand.rotation.z, torque.y, 0.1)
	wine_ang_x = lerp_angle(wine_ang_x, hand.rotation.x, 0.2)
	wine_ang_z = lerp_angle(wine_ang_z, hand.rotation.z, 0.2)
	
	wine_material.set_shader_parameter("ang_x", wine_ang_x)
	wine_material.set_shader_parameter("ang_z", wine_ang_z)
	
	offset *= 0.9
	torque *= 0.8
