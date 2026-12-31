class_name CameraRig
extends Node3D

@export var sensitivity: float = 0.0045
var pitch: float = -8.0
var target_fov: float = 72.0
var recoil_offset: Vector2 = Vector2.ZERO

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D

func _ready() -> void:
	top_level = true

func _process(delta: float) -> void:
	pass
var target := get_parent() as Node3D
if target:
		global_position = target.global_position + Vector3(0.0, 1.48, 0.0)
	recoil_offset = recoil_offset.lerp(Vector2.ZERO, 10.0 * delta)
	rotation.x = deg_to_rad(clampf(pitch + recoil_offset.y, -65.0, 70.0))
	camera.fov = lerpf(camera.fov, target_fov, 14.0 * delta)

func add_look_delta(delta_px: Vector2) -> void:
	rotation.y -= delta_px.x * sensitivity
pitch = clampf(pitch - delta_px.y * sensitivity * 57.3, -65.0, 70.0)

func apply_recoil(recoil: Vector2) -> void:
	rotation.y += randf_range(-recoil.x, recoil.x) * 0.015
recoil_offset.y += recoil.y

func set_ads(aiming: bool, scope_fov: float = 52.0) -> void:
	target_fov = scope_fov if aiming else 72.0
spring_arm.spring_length = 1.35 if aiming else 3.1
spring_arm.position.x = 0.65 if aiming else 0.45
