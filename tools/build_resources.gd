extends SceneTree
## Génère les ressources et les scènes du lot 1 avec Godot lui-même, pour garantir
## un format de fichier exact. Lancement :
##   godot --headless --path . --script tools/build_resources.gd
## À relancer uniquement si l'on change la carte d'entrées ou la géométrie de la salle.

## Palette de la région 01, 11 couleurs. Color() n'étant pas une expression constante
## en GDScript, on passe par une fonction.
func _palette() -> PackedColorArray:
	return PackedColorArray([
		Color("0a1015"), Color("10191f"), Color("1d2b33"), Color("33474f"),
		Color("4a636b"), Color("6e8f92"), Color("0a1d33"), Color("14446b"),
		Color("6fd0c4"), Color("5f9455"), Color("8a5333"),
	])


func _initialize() -> void:
	_build_input_map()
	_build_motion_config()
	_build_room()
	_build_player_scene()
	_build_main_scene()
	print("[BUILD] termine")
	quit(0)


# ---------------------------------------------------------------- entrées

func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e


func _btn(index: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = index
	return e


func _axis(a: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = value
	return e


func _action(name: String, events: Array) -> void:
	ProjectSettings.set_setting("input/" + name, {
		"deadzone": 0.25,
		"events": events,
	})


func _build_input_map() -> void:
	_action("move_left", [_key(KEY_A), _key(KEY_LEFT),
		_axis(JOY_AXIS_LEFT_X, -1.0), _btn(JOY_BUTTON_DPAD_LEFT)])
	_action("move_right", [_key(KEY_D), _key(KEY_RIGHT),
		_axis(JOY_AXIS_LEFT_X, 1.0), _btn(JOY_BUTTON_DPAD_RIGHT)])
	_action("move_up", [_key(KEY_W), _key(KEY_UP),
		_axis(JOY_AXIS_LEFT_Y, -1.0), _btn(JOY_BUTTON_DPAD_UP)])
	_action("move_down", [_key(KEY_S), _key(KEY_DOWN),
		_axis(JOY_AXIS_LEFT_Y, 1.0), _btn(JOY_BUTTON_DPAD_DOWN)])
	_action("jump", [_key(KEY_SPACE), _btn(JOY_BUTTON_A)])
	_action("run", [_key(KEY_SHIFT), _btn(JOY_BUTTON_X)])
	_action("crawl", [_key(KEY_CTRL), _btn(JOY_BUTTON_B)])
	_action("interact", [_key(KEY_E), _btn(JOY_BUTTON_Y)])
	_action("reset", [_key(KEY_R), _btn(JOY_BUTTON_BACK)])
	_action("debug_toggle", [_key(KEY_F3)])
	var err: int = ProjectSettings.save()
	print("[BUILD] carte d'entrees ecrite -> ", error_string(err))


# ---------------------------------------------------------------- ressources

func _build_motion_config() -> void:
	DirAccess.make_dir_recursive_absolute("res://data/player")
	var script: GDScript = load("res://scripts/player/motion_config.gd")
	var cfg: Resource = script.new()
	var err: int = ResourceSaver.save(cfg, "res://data/player/motion_default.tres")
	print("[BUILD] motion_default.tres -> ", error_string(err))


func _build_room() -> void:
	var script: GDScript = load("res://scripts/world/room_data.gd")
	var room: Resource = script.new()
	room.room_id = &"room_01_bassin_amont"
	room.display_name = "Bassin amont"
	room.size = Vector2i(480, 270)
	room.spawn = Vector2i(48, 196)

	var solids: Array[Rect2i] = [
		Rect2i(0, 200, 300, 70),      # terrasse gauche
		Rect2i(452, 200, 28, 70),     # rive droite
		Rect2i(300, 258, 152, 12),    # fond du bassin
		Rect2i(150, 166, 120, 22),    # dalle : cree le conduit bas
		Rect2i(380, 110, 100, 10),    # corniche haute
		Rect2i(360, 232, 46, 8),      # obstacle immerge
	]
	var platforms: Array[Rect2i] = [
		Rect2i(60, 150, 60, 6),
		Rect2i(172, 122, 70, 6),
		Rect2i(286, 146, 62, 6),
	]
	var water: Array[Rect2i] = [
		Rect2i(300, 200, 152, 58),
	]
	var vegetation: Array[Rect2i] = [
		Rect2i(0, 192, 148, 8),
		Rect2i(270, 192, 30, 8),
		Rect2i(452, 192, 28, 8),
		Rect2i(150, 158, 120, 8),
	]

	room.solids = solids
	room.platforms = platforms
	room.water = water
	room.vegetation = vegetation
	room.palette = _palette()

	var errors: Array = room.validate()
	if not errors.is_empty():
		push_error("salle invalide : %s" % str(errors))
	var err: int = ResourceSaver.save(room, "res://data/rooms/room_01.tres")
	print("[BUILD] room_01.tres -> ", error_string(err), " (", errors.size(), " erreur(s))")


# ---------------------------------------------------------------- scènes

func _capsule(radius: float, height: float) -> CapsuleShape2D:
	var s := CapsuleShape2D.new()
	s.radius = radius
	s.height = height
	return s


func _build_player_scene() -> void:
	var root := CharacterBody2D.new()
	root.name = "Player"
	root.set_script(load("res://scripts/player/player.gd"))
	root.set("config", load("res://data/player/motion_default.tres"))
	root.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED

	var stand := CollisionShape2D.new()
	stand.name = "ShapeStand"
	stand.shape = _capsule(4.0, 13.0)
	stand.position = Vector2(0.0, -6.5)
	root.add_child(stand)

	var crawl := CollisionShape2D.new()
	crawl.name = "ShapeCrawl"
	crawl.shape = _capsule(4.0, 8.0)
	crawl.position = Vector2(0.0, -4.0)
	crawl.disabled = true
	root.add_child(crawl)

	var visual := Sprite2D.new()
	visual.name = "Visual"
	visual.set_script(load("res://scripts/player/player_visual.gd"))
	visual.texture = load("res://assets/sprites/player_sheet.png")
	visual.hframes = 6
	visual.vframes = 8
	visual.position = Vector2(0.0, -10.0)
	root.add_child(visual)

	for c: Node in root.get_children():
		c.owner = root

	var packed := PackedScene.new()
	packed.pack(root)
	var err: int = ResourceSaver.save(packed, "res://scenes/player/player.tscn")
	root.free()
	print("[BUILD] player.tscn -> ", error_string(err))


func _build_main_scene() -> void:
	var root := Node2D.new()
	root.name = "Main"
	root.set_script(load("res://scripts/core/main.gd"))
	root.set("room_data", load("res://data/rooms/room_01.tres"))

	var room := Node2D.new()
	room.name = "Room"
	room.set_script(load("res://scripts/world/room.gd"))
	root.add_child(room)
	room.owner = root

	var player_scene: PackedScene = load("res://scenes/player/player.tscn")
	var player: Node = player_scene.instantiate()
	player.name = "Player"
	root.add_child(player)
	player.owner = root

	var cam := Camera2D.new()
	cam.name = "Camera2D"
	cam.position = Vector2(240.0, 135.0)
	root.add_child(cam)
	cam.owner = root

	var overlay := CanvasLayer.new()
	overlay.name = "DebugOverlay"
	overlay.set_script(load("res://scripts/ui/debug_overlay.gd"))
	overlay.set("player_path", NodePath("../Player"))
	root.add_child(overlay)
	overlay.owner = root

	var packed := PackedScene.new()
	packed.pack(root)
	var err: int = ResourceSaver.save(packed, "res://scenes/main.tscn")
	root.free()
	print("[BUILD] main.tscn -> ", error_string(err))
