extends Node

enum ItemType { WEAPON, AMMO, HELMET, ARMOR, BACKPACK, MEDICAL, SCOPE, GRENADE }

var items: Dictionary = {
	"ar_m416": {"name": "M416 Tactical", "type": ItemType.WEAPON, "ammo_type": "ammo_556", "mag_size": 30, "damage": 41.0, "fire_rate": 0.085, "recoil": Vector2(0.4, 1.3), "auto": true, "range": 450.0},
	"ar_akm": {"name": "AKM Heavy", "type": ItemType.WEAPON, "ammo_type": "ammo_762", "mag_size": 30, "damage": 49.0, "fire_rate": 0.10, "recoil": Vector2(0.8, 2.1), "auto": true, "range": 400.0},
	"sr_awm": {"name": "AWM Magnum", "type": ItemType.WEAPON, "ammo_type": "ammo_300", "mag_size": 5, "damage": 120.0, "fire_rate": 1.45, "recoil": Vector2(0.3, 3.8), "auto": false, "range": 900.0},
	"sg_s12k": {"name": "S12K Shotgun", "type": ItemType.WEAPON, "ammo_type": "ammo_12g", "mag_size": 8, "damage": 24.0, "pellets": 9, "fire_rate": 0.25, "recoil": Vector2(1.2, 3.2), "auto": false, "range": 80.0},
	"smg_ump45": {"name": "UMP45", "type": ItemType.WEAPON, "ammo_type": "ammo_45", "mag_size": 25, "damage": 39.0, "fire_rate": 0.092, "recoil": Vector2(0.35, 0.9), "auto": true, "range": 220.0},
	"lmg_m249": {"name": "M249 SAW", "type": ItemType.WEAPON, "ammo_type": "ammo_556", "mag_size": 100, "damage": 40.0, "fire_rate": 0.075, "recoil": Vector2(0.7, 1.5), "auto": true, "range": 500.0},
	"pistol_p1911": {"name": "P1911", "type": ItemType.WEAPON, "ammo_type": "ammo_45", "mag_size": 12, "damage": 35.0, "fire_rate": 0.14, "recoil": Vector2(0.2, 0.8), "auto": false, "range": 120.0},
	"ammo_556": {"name": "5.56mm", "type": ItemType.AMMO, "weight": 0.5, "stack": 30},
	"ammo_762": {"name": "7.62mm", "type": ItemType.AMMO, "weight": 0.7, "stack": 30},
	"ammo_300": {"name": ".300 Mag", "type": ItemType.AMMO, "weight": 1.0, "stack": 10},
	"ammo_12g": {"name": "12G Shells", "type": ItemType.AMMO, "weight": 1.2, "stack": 10},
	"ammo_45": {"name": ".45 ACP", "type": ItemType.AMMO, "weight": 0.4, "stack": 30}
}

func _ready() -> void:
	items["helmet_lv1"] = {"name": "Helmet Lv1", "type": ItemType.HELMET, "level": 1, "durability": 80.0}
	items["helmet_lv2"] = {"name": "Helmet Lv2", "type": ItemType.HELMET, "level": 2, "durability": 150.0}
	items["helmet_lv3"] = {"name": "Helmet Lv3", "type": ItemType.HELMET, "level": 3, "durability": 230.0}
	items["armor_lv1"] = {"name": "Vest Lv1", "type": ItemType.ARMOR, "level": 1, "durability": 200.0}
	items["armor_lv2"] = {"name": "Vest Lv2", "type": ItemType.ARMOR, "level": 2, "durability": 220.0}
	items["armor_lv3"] = {"name": "Vest Lv3", "type": ItemType.ARMOR, "level": 3, "durability": 250.0}
	items["bag_lv1"] = {"name": "Bag Lv1", "type": ItemType.BACKPACK, "level": 1, "capacity": 150.0}
	items["bag_lv2"] = {"name": "Bag Lv2", "type": ItemType.BACKPACK, "level": 2, "capacity": 250.0}
	items["bag_lv3"] = {"name": "Bag Lv3", "type": ItemType.BACKPACK, "level": 3, "capacity": 350.0}
	items["med_kit"] = {"name": "Med Kit", "type": ItemType.MEDICAL, "weight": 10.0, "heal": 75.0, "use_time": 4.0}
	items["med_bandage"] = {"name": "Bandage", "type": ItemType.MEDICAL, "weight": 2.0, "heal": 15.0, "use_time": 2.0}
	items["med_energy"] = {"name": "Energy", "type": ItemType.MEDICAL, "weight": 4.0, "boost": 40.0, "use_time": 2.5}
	items["scope_2x"] = {"name": "2x Scope", "type": ItemType.SCOPE, "weight": 5.0, "fov": 42.0}
	items["scope_4x"] = {"name": "4x Scope", "type": ItemType.SCOPE, "weight": 8.0, "fov": 24.0}
	items["scope_8x"] = {"name": "8x Scope", "type": ItemType.SCOPE, "weight": 12.0, "fov": 12.0}
	items["grenade_frag"] = {"name": "Frag", "type": ItemType.GRENADE, "weight": 12.0, "damage": 160.0, "radius": 12.0}
	items["grenade_smoke"] = {"name": "Smoke", "type": ItemType.GRENADE, "weight": 10.0, "duration": 22.0, "radius": 10.0}

func get_item(id: String) -> Dictionary:
	return items.get(id, {})

func get_random_loot_id(high_tier: bool = false) -> String:
	var pool := ["ar_m416", "ar_akm", "sg_s12k", "smg_ump45", "pistol_p1911", "ammo_556", "ammo_762", "ammo_12g", "ammo_45", "helmet_lv1", "armor_lv1", "bag_lv1", "med_kit", "med_bandage", "grenade_frag"]
	if high_tier:
		pool.append_array(["sr_awm", "lmg_m249", "ammo_300", "helmet_lv3", "armor_lv3", "bag_lv3", "scope_4x", "scope_8x"])
	return pool.pick_random()
