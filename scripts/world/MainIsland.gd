
func _process(delta: float) -> void:
	zone_radius = move_toward(zone_radius, target_radius, 2.2 * delta)
	if zone_mesh: zone_mesh.scale = Vector3(zone_radius, 1.0, zone_radius)
	zone_tick += delta
	if zone_tick >= 1.0:
		zone_tick = 0.0
		for c in get_tree().get_nodes_in_group("combatants"):
			if is_instance_valid(c) and Vector2(c.global_position.x, c.global_position.z).length() > zone_radius and c.has_method("apply_damage"):
				c.apply_damage(5.0, null, "Safe Zone", false)

func _build_environment() -> void:
	var sun := DirectionalLight3D.new(); sun.rotation_deg = Vector3(-42, 35, 0); sun.shadow_enabled = true; add_child(sun)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.54, 0.75, 0.92); env.environment = e; add_child(env)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 96; var s := 3.6
	for z in range(n):
		for x in range(n):
			var x0 := (x - n * 0.5) * s; var z0 := (z - n * 0.5) * s
			var p0 := Vector3(x0, terrain_height(x0, z0), z0); var p1 := Vector3(x0 + s, terrain_height(x0 + s, z0), z0)
			var p2 := Vector3(x0, terrain_height(x0, z0 + s), z0 + s); var p3 := Vector3(x0 + s, terrain_height(x0 + s, z0 + s), z0 + s)
			for tri in [[p0, p2, p1], [p1, p2, p3]]:
				for v in tri: st.add_vertex(v)
				st.generate_normals()
				var sb := StaticBody3D.new(); var mi := MeshInstance3D.new(); mi.mesh = st.commit()
				var sh := ShaderMaterial.new(); sh.shader = load("res://assets/shaders/island_terrain.gdshader"); mi.material_override = sh
				sb.add_child(mi); var col := CollisionShape3D.new(); col.shape = mi.mesh.create_trimesh_shape(); sb.add_child(col); add_child(sb)
				var water := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(600, 600); water.mesh = pm; water.position.y = -0.55
				var wm := StandardMaterial3D.new(); wm.albedo_color = Color(0.08, 0.42, 0.62, 0.78); wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; water.material_override = wm; add_child(water)

func _build_zone_visual() -> void:
	zone_mesh = MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 1.0; cm.bottom_radius = 1.0; cm.height = 90.0; zone_mesh.mesh = cm
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.25, 0.72, 1.0, 0.18); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	zone_mesh.material_override = m; zone_mesh.position.y = 45.0; add_child(zone_mesh)

func _spawn_loot() -> void:
	var pool := ["ar_m416", "ar_akm", "smg_ump45", "sr_kar98", "sg_s12k", "ammo_556", "ammo_762", "med_bandage", "med_firstaid", "boost_drink", "armor_vest_2", "armor_helm_2", "grenade_frag"]
	for _i in loot_count:
		var ang := randf() * TAU; var rad := randf_range(6.0, 125.0)
		var x := cos(ang) * rad; var z := sin(ang) * rad
		var li := LootItem.new(); add_child(li); li.global_position = Vector3(x, terrain_height(x, z) + 0.35, z); li.setup_item(pool.pick_random())
