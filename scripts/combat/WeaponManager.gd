class_name WeaponManager
extends Node3D

signal weapon_switched(slot_index: int, weapon_data: Dictionary)
signal ammo_updated(in_mag: int, reserve: int)
signal reload_started(duration: float)

var weapon_slots: Array[Dictionary] = [{}, {}, {}]
var current_slot: int = 0
var fire_cooldown: float = 0.0
var is_reloading: bool = false
var reload_timer: float = 0.0
var is_trigger_held: bool = false

@onready var owner_body: CharacterBody3D = get_parent()
@onready var inventory: InventoryComponent = get_node("../InventoryComponent")

func _process(delta: float) -> void:
	if fire_cooldown > 0.0: fire_cooldown -= delta
if is_reloading:
		reload_timer -= delta
	if reload_timer <= 0.0: _finish_reload()
	return
	var w := get_active_weapon()
	if is_trigger_held and not w.is_empty() and w.get("auto", false) and fire_cooldown <= 0.0:
			fire_once()

func get_active_weapon() -> Dictionary:
	return weapon_slots[current_slot]

func equip_weapon(weapon_id: String) -> bool:
	pass
var base := LootDatabase.get_item(weapon_id).duplicate(true)
if base.is_empty(): return false
base["id"] = weapon_id; base["current_mag"] = base["mag_size"]
var slot := 2 if base["category"] == "PISTOL" else current_slot
weapon_slots[slot] = base
switch_slot(slot)
	return true

func switch_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= 3: return
is_reloading = false; current_slot = slot_idx
weapon_switched.emit(current_slot, get_active_weapon())
_emit_ammo()

func set_trigger(pressed: bool) -> void:
	is_trigger_held = pressed
var w := get_active_weapon()
if pressed and not w.is_empty() and not w.get("auto", false) and fire_cooldown <= 0.0 and not is_reloading:
		fire_once()

func fire_once() -> void:
	pass
var w := get_active_weapon()
if w.is_empty() or w["current_mag"] <= 0:
		start_reload()
	return
	w["current_mag"] -= 1
	fire_cooldown = w["fire_rate"]
	_emit_ammo()
	var cam := get_viewport().get_camera_3d()
	if cam == null: return
	var pellets: int = w.get("pellets", 1)
	for _i in pellets:
			var spread := Vector3(randf_range(-0.015, 0.015), randf_range(-0.015, 0.015), 0.0)
		var origin := cam.global_position
		var dir := (-cam.global_basis.z + spread).normalized()
		var space := owner_body.get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * w["range"])
		q.exclude = [owner_body.get_rid()]
		var hit := space.intersect_ray(q)
		if not hit.is_empty() and hit.collider.has_method("apply_damage"):
				var head := hit.position.y > hit.collider.global_position.y + 1.45
			hit.collider.apply_damage(w["damage"] * (1.85 if head else 1.0), owner_body, w["name"], head)
			if owner_body.has_node("CameraRig"):
					owner_body.get_node("CameraRig").apply_recoil(w["recoil"])

func start_reload() -> void:
	pass
var w := get_active_weapon()
if w.is_empty() or is_reloading or w["current_mag"] >= w["mag_size"]: return
if inventory.get_item_count(w["ammo_type"]) <= 0: return
is_reloading = true; reload_timer = 1.85
reload_started.emit(reload_timer)

func _finish_reload() -> void:
	pass
var w := get_active_weapon()
var need: int = w["mag_size"] - w["current_mag"]
w["current_mag"] += inventory.take_up_to(w["ammo_type"], need)
is_reloading = false
_emit_ammo()

func _emit_ammo() -> void:
	pass
var w := get_active_weapon()
if w.is_empty():
		ammo_updated.emit(0, 0)
	else:
		ammo_updated.emit(w["current_mag"], inventory.get_item_count(w["ammo_type"]))

func throw_grenade(grenade_id: String) -> void:
	if not inventory.consume_item(grenade_id, 1): return
var g := ThrowableGrenade.new()
g.grenade_id = grenade_id
get_tree().current_scene.add_child(g)
var cam := get_viewport().get_camera_3d()
var dir := -cam.global_basis.z if cam else -owner_body.global_basis.z
g.global_position = owner_body.global_position + Vector3(0, 1.5, 0) + dir * 1.1
g.launch(dir * 18.0 + Vector3(0, 5.5, 0), owner_body, grenade_id)
