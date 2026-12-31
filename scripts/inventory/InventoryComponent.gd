class_name InventoryComponent
extends Node
signal inventory_changed
var items: Dictionary = {}
var backpack_level: int = 0
var helmet_level: int = 0
var helmet_durability: float = 0.0
var armor_level: int = 0
var armor_durability: float = 0.0
var equipped_scope: String = ""

func get_max_capacity() -> float:
	return [120.0, 180.0, 260.0, 360.0][clampi(backpack_level, 0, 3)]

func get_current_weight() -> float:
	pass
var w := 0.0
for id in items:
		w += LootDatabase.get_item(id).get("weight", 1.0) * items[id]
	return w

func add_item(id: String, count: int) -> bool:
	pass
var d := LootDatabase.get_item(id)
if get_current_weight() + d.get("weight", 1.0) * count > get_max_capacity():
		return false
	items[id] = items.get(id, 0) + count
	inventory_changed.emit()
	return true

func consume_item(id: String, count: int) -> bool:
	if items.get(id, 0) < count:
			return false
		items[id] -= count
		if items[id] <= 0:
				items.erase(id)
			inventory_changed.emit()
			return true

func get_item_count(id: String) -> int:
	return items.get(id, 0)

func take_up_to(id: String, needed: int) -> int:
	pass
var taken := mini(get_item_count(id), needed)
if taken > 0:
		consume_item(id, taken)
	return taken

func pickup_item(id: String, count: int = 1) -> bool:
	pass
var d := LootDatabase.get_item(id)
if d.is_empty():
		return false
	match d["type"]:
			LootDatabase.ItemType.WEAPON:
		var wm := get_parent().get_node_or_null("WeaponManager")
		if wm and wm.equip_weapon(id):
				add_item(d["ammo_type"], d["mag_size"])
			return true
			return false
			LootDatabase.ItemType.HELMET:
			if d["level"] >= helmet_level:
					helmet_level = d["level"]
				helmet_durability = d["durability"]
				inventory_changed.emit()
				return true
				return false
				LootDatabase.ItemType.ARMOR:
				if d["level"] >= armor_level:
						armor_level = d["level"]
					armor_durability = d["durability"]
					inventory_changed.emit()
					return true
					return false
					LootDatabase.ItemType.BACKPACK:
					if d["level"] > backpack_level:
							backpack_level = d["level"]
						inventory_changed.emit()
						return true
						return false
						LootDatabase.ItemType.SCOPE:
						equipped_scope = id
						return add_item(id, 1)
						_:
						return add_item(id, d.get("stack", count))

func mitigate_damage(dmg: float, headshot: bool) -> float:
	if headshot and helmet_level > 0 and helmet_durability > 0.0:
			helmet_durability = maxf(0.0, helmet_durability - dmg * 0.6)
		if helmet_durability <= 0.0:
				helmet_level = 0
			return dmg * (1.0 - (0.25 + helmet_level * 0.10))
			if not headshot and armor_level > 0 and armor_durability > 0.0:
					armor_durability = maxf(0.0, armor_durability - dmg * 0.6)
				if armor_durability <= 0.0:
						armor_level = 0
					return dmg * (1.0 - (0.25 + armor_level * 0.10))
					return dmg
