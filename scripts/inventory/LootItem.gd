class_name LootItem
extends Area3D
var item_id: String = ""

func _ready() -> void:
	add_to_group("world_loot")
body_entered.connect(_on_body_entered)

func setup_item(id: String) -> void:
	item_id = id
var mi := MeshInstance3D.new()
var box := BoxMesh.new()
box.size = Vector3(0.45, 0.22, 0.45)
var mat := StandardMaterial3D.new()
mat.albedo_color = Color(0.95, 0.65, 0.12)
box.material = mat
mi.mesh = box
add_child(mi)
var col := CollisionShape3D.new()
var sh := SphereShape3D.new()
sh.radius = 1.4
col.shape = sh
add_child(col)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("bots") and body.has_node("InventoryComponent"):
			if body.get_node("InventoryComponent").pickup_item(item_id):
					queue_free()
