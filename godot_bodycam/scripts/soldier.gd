class_name Soldier
extends CharacterBody3D
## Базовый класс бойца: процедурная модель военного, оружие, урон, смерть с рэгдоллом.

signal died(victim: Soldier, killer: Soldier, weapon: String, head: bool)

const GRAV := 22.0
const CROUCH_DROP := 0.37

var game: Node3D
var team := 0
var health := 100.0
var alive := true
var callsign := "BOT"
var is_player := false
var weapons: Array[String] = []
var cur := 0
var ammo := {}
var reserve := {}
var reloading := false
var reload_t := 0.0
var fire_cd := 0.0
var crouch_t := 0.0
var want_crouch := false
var yaw := 0.0
var pitch := 0.0
var kills := 0
var frozen := false
var model: Node3D
var external_model: Node3D
var external_anim_player: AnimationPlayer
var external_animation_names := {}
var external_animation_current := ""
var weapon_mount: Node3D
var parts := {}
var weapon_node: Node3D
var muzzle: Node3D
var flash_root: Node3D
var flash_t := 0.0
var model_layer := 1
var phase := 0.0
var speed_h := 0.0
var cap: CollisionShape3D
var cap_shape: CapsuleShape3D
var step_t := 0.0
var shots_fired := 0
var skin_col := Color(0.8, 0.6, 0.45)


func init_soldier(t: int, wlist: Array, p: bool) -> void:
	team = t
	is_player = p
	for w in wlist:
		var id := str(w)
		weapons.append(id)
		ammo[id] = int(Weapons.DATA[id]["mag"])
		reserve[id] = int(Weapons.DATA[id]["reserve"]) if p else 999
	collision_layer = 2
	collision_mask = 1
	cap_shape = CapsuleShape3D.new()
	cap_shape.radius = 0.35
	cap_shape.height = 1.8
	cap = CollisionShape3D.new()
	cap.shape = cap_shape
	cap.position.y = 0.9
	add_child(cap)
	model_layer = 2 if p else 1
	var skins := [Color(0.85, 0.66, 0.52), Color(0.72, 0.52, 0.38), Color(0.55, 0.38, 0.27), Color(0.9, 0.74, 0.62), Color(0.38, 0.26, 0.19)]
	skin_col = skins[randi() % skins.size()]
	build_model()
	equip(0)


# ---------------------------------------------------------------- модель
func _pivot(parent: Node3D, pos: Vector3, pname: String = "") -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	if pname != "":
		parts[pname] = n
	return n


func build_model() -> void:
	var L := model_layer
	model = Node3D.new()
	model.name = "Model"
	add_child(model)
	var uni := Mats.uniform(team)
	var vest_c := Color(0.1, 0.11, 0.12) if team == 0 else Color(0.27, 0.24, 0.17)
	var vest := Mats.flat(vest_c, 0.8, 0.0)
	var plate := Mats.flat(vest_c.lightened(0.08), 0.6, 0.1)
	var black := Mats.flat(Color(0.04, 0.04, 0.045), 0.7, 0.0)
	var skin := Mats.flat(skin_col, 0.65, 0.0)
	var helmet_c := Color(0.08, 0.1, 0.14) if team == 0 else Color(0.3, 0.3, 0.2)
	var helmet := Mats.flat(helmet_c, 0.5, 0.1)
	var boot := Mats.flat(Color(0.07, 0.06, 0.05), 0.8, 0.0)
	var glass := Mats.flat(Color(0.5, 0.35, 0.1, 0.8), 0.05, 0.5)

	var pelvis := _pivot(model, Vector3(0, 0.95, 0), "pelvis")
	Util.box(pelvis, Vector3(0.36, 0.22, 0.22), Vector3.ZERO, uni, L)
	Util.box(pelvis, Vector3(0.38, 0.05, 0.24), Vector3(0, 0.08, 0), black, L)
	Util.box(pelvis, Vector3(0.09, 0.14, 0.06), Vector3(0.2, -0.04, -0.02), black, L)

	var torso := _pivot(pelvis, Vector3(0, 0.12, 0), "torso")
	Util.box(torso, Vector3(0.4, 0.5, 0.24), Vector3(0, 0.27, 0), uni, L)
	Util.box(torso, Vector3(0.45, 0.4, 0.29), Vector3(0, 0.3, 0), vest, L)
	Util.box(torso, Vector3(0.32, 0.3, 0.04), Vector3(0, 0.34, -0.16), plate, L)
	for i in 3:
		Util.box(torso, Vector3(0.09, 0.13, 0.06), Vector3(-0.11 + 0.11 * i, 0.1, -0.17), vest, L)
	Util.box(torso, Vector3(0.34, 0.4, 0.14), Vector3(0, 0.32, 0.21), vest, L)
	Util.box(torso, Vector3(0.1, 0.04, 0.3), Vector3(0.2, 0.5, 0), vest, L)
	Util.box(torso, Vector3(0.1, 0.04, 0.3), Vector3(-0.2, 0.5, 0), vest, L)
	if team == 0:
		Util.box(torso, Vector3(0.14, 0.05, 0.005), Vector3(0, 0.45, -0.185), Mats.flat(Color(0.9, 0.9, 0.9), 0.5), L)
	else:
		Util.box(torso, Vector3(0.1, 0.1, 0.005), Vector3(0.12, 0.42, -0.185), Mats.flat(Color(0.7, 0.1, 0.1), 0.6), L)

	var head := _pivot(torso, Vector3(0, 0.55, 0), "head")
	Util.cyl(head, 0.05, 0.1, Vector3(0, 0.03, 0), skin, L)
	var hs := Util.sphere(head, 0.105, Vector3(0, 0.14, 0), skin, L)
	hs.scale = Vector3(0.9, 1.08, 1.0)
	var hd := Util.sphere(head, 0.135, Vector3(0, 0.165, 0.005), helmet, L, true)
	hd.scale = Vector3(1.0, 1.1, 1.08)
	Util.box(head, Vector3(0.27, 0.025, 0.05), Vector3(0, 0.165, -0.13), helmet, L)
	Util.box(head, Vector3(0.05, 0.05, 0.05), Vector3(0, 0.25, -0.1), black, L)
	Util.box(head, Vector3(0.22, 0.05, 0.05), Vector3(0, 0.135, -0.1), glass, L)
	Util.box(head, Vector3(0.2, 0.085, 0.18), Vector3(0, 0.065, -0.015), black, L)
	Util.box(head, Vector3(0.015, 0.06, 0.1), Vector3(0.125, 0.12, 0.0), black, L)
	Util.box(head, Vector3(0.015, 0.06, 0.1), Vector3(-0.125, 0.12, 0.0), black, L)

	for side in [-1.0, 1.0]:
		var sn := "l" if side < 0 else "r"
		var up := _pivot(torso, Vector3(side * 0.27, 0.46, 0), "up_" + sn)
		Util.capsule(up, 0.065, 0.36, Vector3(0, -0.14, 0), uni, L)
		Util.box(up, Vector3(0.14, 0.1, 0.14), Vector3(0, 0.0, 0), vest, L)
		var fore := _pivot(up, Vector3(0, -0.28, 0), "fore_" + sn)
		Util.capsule(fore, 0.055, 0.32, Vector3(0, -0.13, 0), uni, L)
		Util.box(fore, Vector3(0.1, 0.07, 0.1), Vector3(0, 0.0, 0.0), black, L)
		Util.sphere(fore, 0.058, Vector3(0, -0.29, 0), black, L)
		var th := _pivot(pelvis, Vector3(side * 0.1, -0.08, 0), "thigh_" + sn)
		Util.capsule(th, 0.09, 0.52, Vector3(0, -0.21, 0), uni, L)
		var sh := _pivot(th, Vector3(0, -0.45, 0), "shin_" + sn)
		Util.capsule(sh, 0.07, 0.48, Vector3(0, -0.2, 0), uni, L)
		Util.box(sh, Vector3(0.12, 0.12, 0.1), Vector3(0, 0.0, -0.06), black, L)
		Util.box(sh, Vector3(0.11, 0.12, 0.29), Vector3(0, -0.37, -0.05), boot, L)
		Util.box(sh, Vector3(0.1, 0.15, 0.1), Vector3(0, -0.3, 0.0), boot, L)


	weapon_mount = Node3D.new()
	weapon_mount.name = "WeaponMount"
	weapon_mount.position = Vector3(0, 1.07, 0)
	add_child(weapon_mount)

	var soldier_path := "res://assets/characters/infantry_soldier.glb"
	if ResourceLoader.exists(soldier_path):
		var packed := load(soldier_path) as PackedScene
		if packed != null:
			external_model = packed.instantiate() as Node3D
			if external_model != null:
				external_model.name = "ImportedSoldier"
				external_model.rotation.y = PI
				add_child(external_model)
				_set_model_layers(external_model, L)
				external_anim_player = _find_animation_player(external_model)
				if external_anim_player != null:
					for anim in external_anim_player.get_animation_list():
						var lower := anim.to_lower()
						for token in ["idle", "walk", "run"]:
							if lower.contains(token) and not external_animation_names.has(token):
								external_animation_names[token] = anim
				model.visible = false


func _set_model_layers(node: Node, layer: int) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = layer
	for child in node.get_children():
		_set_model_layers(child, layer)


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null


func _update_external_animation() -> void:
	if external_anim_player == null or not is_instance_valid(external_anim_player):
		return
	var token := "idle"
	if speed_h > 5.0:
		token = "run"
	elif speed_h > 0.15:
		token = "walk"
	var anim := str(external_animation_names.get(token, ""))
	if anim == "" and token != "idle":
		anim = str(external_animation_names.get("idle", ""))
	if anim == "" and external_anim_player.get_animation_list().size() > 0:
		anim = external_anim_player.get_animation_list()[0]
	if anim != "" and external_animation_current != anim:
		external_animation_current = anim
		external_anim_player.play(anim, 0.18)


func equip(i: int) -> void:
	cur = clampi(i, 0, weapons.size() - 1)
	reloading = false
	if weapon_node != null and is_instance_valid(weapon_node):
		weapon_node.queue_free()
	var id := weapons[cur]
	var d: Dictionary = Weapons.DATA[id]
	weapon_node = Weapons.build(id, model_layer)
	weapon_mount.add_child(weapon_node)
	weapon_node.position = d["wpos"]
	muzzle = weapon_node.get_node("Muzzle")
	_make_flash()
	_aim_arms(d)
	on_equipped()


func on_equipped() -> void:
	pass


func _make_flash() -> void:
	flash_root = Node3D.new()
	muzzle.add_child(flash_root)
	var fm := Mats.flat(Color(1.0, 0.75, 0.3), 0.5, 0.0, true)
	var mi := Util.sphere(flash_root, 0.06, Vector3(0, 0, -0.04), fm, model_layer, false, 8)
	mi.scale = Vector3(1, 1, 2.2)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.7, 0.35)
	l.light_energy = 4.0
	l.omni_range = 9.0
	l.shadow_enabled = false
	flash_root.add_child(l)
	flash_root.visible = false


func _aim_arms(d: Dictionary) -> void:
	var wp: Vector3 = d["wpos"]
	_ik(parts["up_r"], parts["fore_r"], wp + (d["grip_r"] as Vector3), Vector3(0.6, -1, 0.3))
	_ik(parts["up_l"], parts["fore_l"], wp + (d["grip_l"] as Vector3), Vector3(-0.6, -1, 0.3))


## Двухзвенный IK для руки (всё в пространстве торса).
func _ik(upper: Node3D, fore: Node3D, target: Vector3, hint: Vector3) -> void:
	var l1 := 0.28
	var l2 := 0.29
	var s := upper.position
	var to := target - s
	var dist := clampf(to.length(), 0.08, l1 + l2 - 0.005)
	var dir := to.normalized()
	var a := acos(clampf((l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist), -1.0, 1.0))
	var perp := (hint - dir * hint.dot(dir)).normalized()
	var d1 := dir * cos(a) + perp * sin(a)
	var elbow := s + d1 * l1
	var d2 := (s + dir * dist - elbow).normalized()
	var b1 := Util.basis_y(-d1)
	upper.basis = b1
	fore.basis = b1.inverse() * Util.basis_y(-d2)


# ---------------------------------------------------------------- состояние
func forward() -> Vector3:
	return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))


func eye_pos() -> Vector3:
	return global_position + Vector3(0, 1.62 - CROUCH_DROP * crouch_t, 0)


func chest_pos() -> Vector3:
	return global_position + Vector3(0, 1.2 - CROUCH_DROP * crouch_t, 0)


func head_pos() -> Vector3:
	return global_position + Vector3(0, 1.72 - CROUCH_DROP * crouch_t, 0)


func head_threshold() -> float:
	return 1.52 - CROUCH_DROP * crouch_t


func cur_id() -> String:
	return weapons[cur]


func cur_data() -> Dictionary:
	return Weapons.DATA[weapons[cur]]


func tick(delta: float) -> void:
	if fire_cd > 0.0:
		fire_cd -= delta
	if reloading:
		reload_t -= delta
		if reload_t <= 0.0:
			_finish_reload()
	if flash_t > 0.0:
		flash_t -= delta
		if flash_t <= 0.0 and flash_root != null:
			flash_root.visible = false
	crouch_t = move_toward(crouch_t, 1.0 if want_crouch else 0.0, delta * 5.0)
	cap_shape.height = lerpf(1.8, 1.2, crouch_t)
	cap.position.y = cap_shape.height * 0.5


func start_reload() -> void:
	if reloading or not alive:
		return
	var id := weapons[cur]
	var d: Dictionary = Weapons.DATA[id]
	if ammo[id] >= int(d["mag"]) or reserve[id] <= 0:
		return
	reloading = true
	reload_t = float(d["reload"])
	Sfx.play3d(game, "click", global_position + Vector3(0, 1.2, 0), -6.0, 30.0, 5.0)


func _finish_reload() -> void:
	reloading = false
	var id := weapons[cur]
	var need := int(Weapons.DATA[id]["mag"]) - int(ammo[id])
	var take := mini(need, int(reserve[id]))
	ammo[id] += take
	reserve[id] -= take
	Sfx.play3d(game, "click", global_position + Vector3(0, 1.2, 0), -4.0, 30.0, 5.0)


func apply_motion(delta: float, wish: Vector3, spd: float, accel := 45.0) -> void:
	var hv := Vector3(velocity.x, 0, velocity.z)
	hv = hv.move_toward(wish * spd, accel * delta)
	velocity.x = hv.x
	velocity.z = hv.z
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= GRAV * delta
	move_and_slide()
	speed_h = Vector3(velocity.x, 0, velocity.z).length()


func animate(delta: float) -> void:
	if model == null:
		return
	phase += speed_h * delta * 2.3
	_update_external_animation()
	var amp := clampf(speed_h / 4.0, 0.0, 1.0) * 0.75
	var s := sin(phase)
	var ct := crouch_t
	(parts["pelvis"] as Node3D).position.y = 0.95 - CROUCH_DROP * ct
	(parts["thigh_l"] as Node3D).rotation.x = lerpf(s * amp, 1.1, ct)
	(parts["thigh_r"] as Node3D).rotation.x = lerpf(-s * amp, 1.1, ct)
	(parts["shin_l"] as Node3D).rotation.x = lerpf(-(0.55 + 0.45 * sin(phase + 1.3)) * amp * 1.2, -1.9, ct)
	(parts["shin_r"] as Node3D).rotation.x = lerpf(-(0.55 + 0.45 * sin(phase + 1.3 + PI)) * amp * 1.2, -1.9, ct)
	(parts["torso"] as Node3D).rotation.x = clampf(pitch, -1.0, 1.0) * 0.8
	(parts["pelvis"] as Node3D).rotation.z = sin(phase) * 0.03 * amp
	# шаги
	if is_on_floor() and speed_h > 1.5:
		step_t -= delta * speed_h
		if step_t <= 0.0:
			step_t = 2.1
			Sfx.play3d(game, "step", global_position, -8.0 if not is_player else -14.0, 25.0, 4.0)


# ---------------------------------------------------------------- стрельба
func try_fire(origin: Vector3, dir: Vector3, spread_mul := 1.0) -> bool:
	if not alive or reloading or fire_cd > 0.0 or frozen:
		return false
	var id := weapons[cur]
	if ammo[id] <= 0:
		start_reload()
		return false
	var d: Dictionary = Weapons.DATA[id]
	ammo[id] -= 1
	fire_cd = 60.0 / float(d["rpm"])
	shots_fired += 1
	var right := dir.cross(Vector3.UP).normalized()
	var upv := right.cross(dir).normalized()
	var sp := float(d["spread"]) * spread_mul
	var tracer_every := 1 if int(d["pellets"]) > 1 or not bool(d["auto"]) else 2
	for i in int(d["pellets"]):
		var rr := sqrt(randf()) * sp
		var ang := randf() * TAU
		var dd := (dir + right * cos(ang) * rr + upv * sin(ang) * rr).normalized()
		_hitscan(origin, dd, d, i == 0 and shots_fired % tracer_every == 0 or int(d["pellets"]) > 1 and i < 3)
	# вспышка и звук
	if flash_root != null:
		flash_root.visible = true
		flash_t = 0.04
		flash_root.rotation.z = randf() * TAU
	var mpos := muzzle.global_position if muzzle != null else origin
	Sfx.play3d(game, str(d["sound"]), mpos, 0.0 if not is_player else -2.0)
	on_fired(d)
	game.call("notify_shot", self)
	return true


func on_fired(_d: Dictionary) -> void:
	pass


func on_hit_confirm(_victim: Soldier, _head: bool, _killed: bool) -> void:
	pass


func tracer_start() -> Vector3:
	return muzzle.global_position if muzzle != null else eye_pos()


func _hitscan(origin: Vector3, dir: Vector3, d: Dictionary, draw_tracer: bool) -> void:
	var space := get_world_3d().direct_space_state
	var excl: Array[RID] = [get_rid()]
	var end := origin + dir * float(d["range"])
	var hit_pos := end
	var hit_n := Vector3.ZERO
	var flesh := false
	for k in 6:
		var q := PhysicsRayQueryParameters3D.create(origin, end, 3, excl)
		var r := space.intersect_ray(q)
		if r.is_empty():
			break
		var c = r["collider"]
		if c is Soldier:
			var sdr: Soldier = c
			if sdr.team == team or not sdr.alive:
				excl.append(sdr.get_rid())
				continue
			hit_pos = r["position"]
			flesh = true
			var dist := origin.distance_to(hit_pos)
			var fall := clampf(1.0 - maxf(0.0, dist - float(d["fall"])) / float(d["range"]) * 1.6, 0.3, 1.0)
			var rel_y: float = hit_pos.y - sdr.global_position.y
			var head: bool = rel_y > sdr.head_threshold()
			var mult := 1.0
			if head:
				mult = float(d["head"])
			elif rel_y < 0.75:
				mult = 0.75
			var dmg := float(d["dmg"]) * fall * mult
			var was_alive := sdr.alive
			sdr.take_damage(dmg, self, str(weapons[cur]), head, dir)
			on_hit_confirm(sdr, head, was_alive and not sdr.alive)
			break
		hit_pos = r["position"]
		hit_n = r["normal"]
		break
	if draw_tracer:
		game.call("add_tracer", tracer_start(), hit_pos)
	game.call("add_impact", hit_pos, hit_n, flesh)


func take_damage(dmg: float, attacker: Soldier, wid: String, head: bool, dir: Vector3) -> void:
	if not alive:
		return
	health -= dmg
	on_damaged(attacker, dmg)
	if health <= 0.0:
		health = 0.0
		die(attacker, wid, head, dir * dmg * 0.35)


func on_damaged(_attacker: Soldier, _dmg: float) -> void:
	pass


func die(killer: Soldier, wid: String, head: bool, impulse: Vector3) -> void:
	alive = false
	collision_layer = 0
	collision_mask = 0
	if killer != null:
		killer.kills += 1
	Ragdoll.spawn(self, impulse, head)
	weapon_node = null
	muzzle = null
	flash_root = null
	on_died_local()
	died.emit(self, killer, wid, head)


func on_died_local() -> void:
	pass
