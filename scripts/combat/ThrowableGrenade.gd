class_name ThrowableGrenade
extends RigidBody3D

var fuse_time: float = 3.5
var thrower: Node3D
var grenade_id: String = "grenade_frag"

func launch(impulse: Vector3, owner_node: Node3D, id: String) -> void:
	thrower = owner_node; grenade_id = id; linear_velocity = impulse

func _process(delta: float) -> void:
	fuse_time -= delta
if fuse_time <= 0.0:
		_detonate()

func _detonate() -> void:
	pass
var d := LootDatabase.get_item(grenade_id)
var r: float = d.get("radius", 10.0)
if grenade_id == "grenade_frag":
		var dmg: float = d.get("damage", 150.0)
	for c in get_tree().get_nodes_in_group("combatants"):
			var dist := global_position.distance_to(c.global_position)
		if dist <= r and c.has_method("apply_damage"):
				c.apply_damage(dmg * (1.0 - dist / r), thrower, "Frag", false)
			queue_free()
