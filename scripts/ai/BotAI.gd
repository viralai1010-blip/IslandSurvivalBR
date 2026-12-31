class_name BotAI
extends CharacterBody3D

@export var move_speed: float = 4.6
@export var sight_range: float = 70.0
var hp: float = 100.0
var fire_timer: float = 0.0
var target_enemy: Node3D = null
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var inventory: InventoryComponent = $InventoryComponent

func _ready() -> void:
	add_to_group("bots")
add_to_group("combatants")
GameManager.register_combatant(self)
inventory.pickup_item(["ar_m416", "ar_akm", "smg_ump45"].pick_random())
inventory.add_item("med_bandage", 3)

func _physics_process(delta: float) -> void:
	if not is_on_floor(): velocity.y -= gravity * delta
fire_timer -= delta
_find_target()
if is_instance_valid(target_enemy):
		_combat_step(delta)
	else:
		_roam_step(delta)
	move_and_slide()

func _find_target() -> void:
	pass
var best_d := sight_range
target_enemy = null
for c in get_tree().get_nodes_in_group("combatants"):
		if c == self or not is_instance_valid(c): continue
	var d := global_position.distance_to(c.global_position)
	if d < best_d: best_d = d; target_enemy = c

func _combat_step(delta: float) -> void:
	pass
var to_t := target_enemy.global_position - global_position
var flat := Vector3(to_t.x, 0.0, to_t.z)
if flat.length() > 12.0:
		var dir := flat.normalized()
	velocity.x = dir.x * move_speed; velocity.z = dir.z * move_speed
	rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 8.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta); velocity.z = move_toward(velocity.z, 0.0, 20.0 * delta)
	rotation.y = lerp_angle(rotation.y, atan2(-flat.x, -flat.z), 10.0 * delta)
	if fire_timer <= 0.0:
			fire_timer = randf_range(0.45, 0.95)
		if target_enemy.has_method("apply_damage"):
				target_enemy.apply_damage(randf_range(6.0, 12.0), self, "Bot Rifle", randf() < 0.12)

func _roam_step(delta: float) -> void:
	pass
var to_c := Vector3.ZERO - global_position
to_c.y = 0.0
var dir := to_c.normalized() if to_c.length() > 35.0 else Vector3(cos(Time.get_ticks_msec() * 0.0004), 0.0, sin(Time.get_ticks_msec() * 0.0004)).normalized()
velocity.x = dir.x * (move_speed * 0.65); velocity.z = dir.z * (move_speed * 0.65)
rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 6.0 * delta)

func apply_damage(amount: float, attacker: Node3D, weapon_name: String, is_headshot: bool = false) -> void:
	if hp <= 0.0: return
hp -= inventory.mitigate_damage(amount, is_headshot)
if is_instance_valid(attacker) and attacker.is_in_group("local_player"): GameManager.local_player_damage += amount
if hp <= 0.0: GameManager.report_elimination(attacker, self, weapon_name); queue_free()
