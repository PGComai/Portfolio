extends Node3D


const SENS: float = 0.005


var wine_material: ShaderMaterial
var offset := Vector2.ZERO
var torque := Vector2.ZERO
var wine_ang_x: float = 0.0
var wine_ang_z: float = 0.0
var energy: float = 0.0


@onready var hand: Node3D = $Hand
@onready var glass: MeshInstance3D = $Hand/Glass
@onready var wine: MeshInstance3D = $Hand/Glass/Wine
@onready var pendulum: RigidBody3D = $Pendulum


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	wine_material = wine.material_override
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_action_pressed("swish_wine"):
		offset.x += event.screen_relative.x * SENS
		offset.y += event.screen_relative.y * SENS
		torque.y += event.screen_relative.x * SENS
		torque.x += event.screen_relative.y * SENS
		energy += event.screen_relative.length() * SENS * 0.1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	torque = torque.normalized() * torque.length()
	torque = torque.limit_length(0.5)
	hand.position.x = lerpf(hand.position.x, offset.x, 0.05)
	hand.position.z = lerpf(hand.position.z, offset.y, 0.05)
	hand.position.y = lerpf(hand.position.y, -torque.length() * 0.15, 0.05)
	hand.rotation.x = lerp_angle(hand.rotation.x, -torque.x, 0.1)
	hand.rotation.z = lerp_angle(hand.rotation.z, torque.y, 0.1)
	
	var pendulum_offset: Vector3 = glass.to_local(pendulum.global_position)
	var pendulum_xz := Vector2(pendulum_offset.x, pendulum_offset.z)
	
	wine_ang_x = lerp_angle(wine_ang_x, hand.rotation.x + pendulum_xz.y, 0.4)
	wine_ang_z = lerp_angle(wine_ang_z, hand.rotation.z - pendulum_xz.x, 0.4)
	
	wine_material.set_shader_parameter("wine_seethru", minf(pendulum_xz.length_squared(), 1.0) * 0.5)
	wine_material.set_shader_parameter("ang_x", wine_ang_x)
	wine_material.set_shader_parameter("ang_z", wine_ang_z)
	wine_material.set_shader_parameter("wave_scale", clampf(energy, 0.0, 0.1))
	
	offset *= 0.9
	torque *= 0.8
	energy *= 0.98
