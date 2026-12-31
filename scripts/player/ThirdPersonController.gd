class_name ThirdPersonController
extends CharacterBody3D

signal health_changed(current: float, max_hp: float)
signal boost_changed(current: float)
signal posture_changed(posture: Posture)

enum Posture { STAND, CROUCH, PRONE, SWIM }

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.8
@export var crouch_speed: float = 2.6
@export var prone_speed: float = 1.4
@export var swim_speed: float = 3.8
@export var jump_velocity: float = 5.4

var max_health: float = 100.0
var current_health: float = 100.0
var energy_boost: float = 0.0
var posture: Posture = Posture.STAND
var is_aiming: bool = false
var is_healing: bool = false
var heal_timer: float = 0.0
var active_heal_item: String = ""
var move_input: Vector2 = Vector2.ZERO
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var camera_rig: CameraRig = $CameraRig
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var chest_ray: RayCast3D = $ChestVaultRay
@onready var head_clearance_ray: RayCast3D = $HeadClearanceRay
@onready var weapon_manager: WeaponManager = $WeaponManager
@onready var inventory: InventoryComponent = $InventoryComponent

func _ready() -> void:
	pass
add_to_group("combatants")
if is_in_group("local_player"):
	pass
GameManager.register_combatant(self)

func _physics_process(delta: float) -> void:
	pass
_process_boost_and_healing(delta)
_check_water_state()
if posture == Posture.SWIM:
	pass
_process_swimming(delta)
else:
	pass
_process_ground_movement(delta)
move_and_slide()

func _process_boost_and_healing(delta: float) -> void:
	pass
if energy_boost > 0.0:
	pass
energy_boost = maxf(0.0, energy_boost - 1.2 * delta)
if current_health < max_health:
	pass
current_health = minf(max_health, current_health + 2.0 * delta)
health_changed.emit(current_health, max_health)
boost_changed.emit(energy_boost)
if is_healing and move_input.length() > 0.35:
	pass
cancel_healing()
elif is_healing:
	pass
heal_timer -= delta
if heal_timer <= 0.0:
	pass
_complete_healing()

func _check_water_state() -> void:
	pass
if global_position.y < -0.6 and posture != Posture.SWIM:
	pass
set_posture(Posture.SWIM)
elif global_position.y >= -0.2 and posture == Posture.SWIM:
	pass
set_posture(Posture.STAND)

func _process_swimming(delta: float) -> void:
	pass
var dir := (Basis(Vector3.UP, camera_rig.rotation.y) * Vector3(move_input.x, 0.0, move_input.y)).normalized()
velocity = Vector3(dir.x * swim_speed, clampf((-0.55 - global_position.y) * 4.0, -2.5, 2.5), dir.z * swim_speed)
if dir.length() > 0.1:
	pass
rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 10.0 * delta)

func _process_ground_movement(delta: float) -> void:
	pass
if not is_on_floor():
	pass
velocity.y -= gravity * delta
var dir := (Basis(Vector3.UP, camera_rig.rotation.y) * Vector3(move_input.x, 0.0, move_input.y)).normalized()
var spd := walk_speed if posture != Posture.CROUCH else crouch_speed
if posture == Posture.PRONE: spd = prone_speed
if posture == Posture.STAND and move_input.y < -0.82 and not is_aiming: spd = sprint_speed
if is_aiming: spd *= 0.62
if dir.length() > 0.05:
	pass
velocity.x = move_toward(velocity.x, dir.x * spd, 28.0 * delta)
velocity.z = move_toward(velocity.z, dir.z * spd, 28.0 * delta)
rotation.y = lerp_angle(rotation.y, camera_rig.rotation.y if is_aiming else atan2(-dir.x, -dir.z), 14.0 * delta)
else:
	pass
velocity.x = move_toward(velocity.x, 0.0, 24.0 * delta)
velocity.z = move_toward(velocity.z, 0.0, 24.0 * delta)

func trigger_jump_or_vault() -> void:
	pass
if posture == Posture.PRONE or posture == Posture.CROUCH:
	pass
set_posture(Posture.STAND)
return
if is_on_floor():
	pass
if chest_ray.is_colliding() and not head_clearance_ray.is_colliding():
	pass
global_position.y += 1.25
velocity.y = 2.5
else:
	pass
velocity.y = jump_velocity

func set_posture(new_p: Posture) -> void:
	pass
posture = Posture.STAND if posture == new_p else new_p
var cap := collision_shape.shape as CapsuleShape3D
if cap:
	pass
match posture:
	pass
Posture.STAND, Posture.SWIM: cap.height = 1.8; collision_shape.position.y = 0.9
Posture.CROUCH: cap.height = 1.2; collision_shape.position.y = 0.6
Posture.PRONE: cap.height = 0.55; collision_shape.position.y = 0.28
posture_changed.emit(posture)

func start_healing(item_id: String) -> void:
	pass
var d := LootDatabase.get_item(item_id)
if not d.is_empty() and not is_healing:
	pass
is_healing = true; active_heal_item = item_id; heal_timer = d.get("use_time", 3.0)

func cancel_healing() -> void:
	pass
is_healing = false; active_heal_item = ""; heal_timer = 0.0

func _complete_healing() -> void:
	pass
var d := LootDatabase.get_item(active_heal_item)
if inventory.consume_item(active_heal_item, 1):
	pass
if d.has("heal"): current_health = minf(max_health, current_health + d["heal"]); health_changed.emit(current_health, max_health)
if d.has("boost"): energy_boost = minf(100.0, energy_boost + d["boost"]); boost_changed.emit(energy_boost)
cancel_healing()

func apply_damage(amount: float, attacker: Node3D, weapon_name: String, is_headshot: bool = false) -> void:
	pass
if current_health <= 0.0: return
var dmg := inventory.mitigate_damage(amount, is_headshot)
current_health -= dmg
if is_instance_valid(attacker) and attacker.is_in_group("local_player"): GameManager.local_player_damage += dmg
health_changed.emit(current_health, max_health)
if current_health <= 0.0: GameManager.report_elimination(attacker, self, weapon_name); queue_free()
