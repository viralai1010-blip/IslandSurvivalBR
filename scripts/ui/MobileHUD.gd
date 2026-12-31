
func _input(event: InputEvent) -> void:
	if player == null: return
if event is InputEventScreenTouch:
		if event.pressed:
				if event.position.x < 420 and joystick_touch_id == -1:
						joystick_touch_id = event.index; joystick_origin = event.position
					elif event.position.x >= 420 and look_touch_id == -1:
						look_touch_id = event.index; last_look_pos = event.position
					else:
						if event.index == joystick_touch_id: joystick_touch_id = -1; player.move_input = Vector2.ZERO
					if event.index == look_touch_id: look_touch_id = -1
					elif event is InputEventScreenDrag:
						if event.index == joystick_touch_id:
								player.move_input = (event.position - joystick_origin).limit_length(95.0) / 95.0
							elif event.index == look_touch_id:
								player.camera_rig.add_look_delta(event.position - last_look_pos); last_look_pos = event.position

func _process(_delta: float) -> void:
	if player == null or status_lbl == null: return
var alive := GameManager.alive_count
status_lbl.text = "HP %d | Boost %d | Alive %d" % [int(player.current_health), int(player.energy_boost), alive]
kill_lbl.text = "Kills %d | Dmg %d" % [GameManager.local_player_kills, int(GameManager.local_player_damage)]
var w := player.weapon_manager.get_active_weapon()
if w.is_empty(): ammo_lbl.text = "Fists"
else: ammo_lbl.text = "%s  %d/%d" % [w["name"], w["current_mag"], player.inventory.get_item_count(w["ammo_type"])]

func _build_ui() -> void:
	status_lbl = Label.new(); status_lbl.position = Vector2(24, 18); add_child(status_lbl)
kill_lbl = Label.new(); kill_lbl.position = Vector2(24, 52); add_child(kill_lbl)
ammo_lbl = Label.new(); ammo_lbl.position = Vector2(960, 560); add_child(ammo_lbl)
_add_btn("FIRE", Vector2(1070, 440), Vector2(140, 140), func(): player.weapon_manager.set_trigger(true), func(): player.weapon_manager.set_trigger(false))
_add_btn("ADS", Vector2(930, 460), Vector2(110, 90), func(): player.is_aiming = !player.is_aiming; player.camera_rig.set_ads(player.is_aiming), func(): pass)
_add_btn("JUMP", Vector2(1120, 310), Vector2(100, 72), func(): player.trigger_jump_or_vault(), func(): pass)
_add_btn("LOOT", Vector2(780, 470), Vector2(115, 72), func(): _pickup_nearest(), func(): pass)
_add_btn("HEAL", Vector2(780, 380), Vector2(115, 72), func(): player.start_healing("med_bandage"), func(): pass)
_add_btn("FRAG", Vector2(950, 350), Vector2(105, 68), func(): player.weapon_manager.throw_grenade("grenade_frag"), func(): pass)

func _add_btn(txt: String, pos: Vector2, sz: Vector2, on_down: Callable, on_up: Callable) -> void:
	pass
var b := Button.new(); b.text = txt; b.position = pos; b.size = sz
b.button_down.connect(func():
	if player: on_down.call()
	)
b.button_up.connect(func():
	if player: on_up.call()
	)
add_child(b)

func _pickup_nearest() -> void:
	pass
var best: LootItem = null; var best_d := 4.5
for n in get_tree().current_scene.get_children():
		if n is LootItem:
				var d := player.global_position.distance_to(n.global_position)
			if d < best_d: best_d = d; best = n
			if best and player.inventory.pickup_item(best.item_id): best.queue_free()
