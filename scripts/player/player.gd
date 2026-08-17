class_name Player
extends CharacterBody2D
## Contrôleur du protagoniste.
##
## Note d'architecture : ARCHITECTURE.md prévoit une décomposition en composants
## (LocomotionComponent, BreathComponent...). À l'échelle de ce lot, un contrôleur
## cohérent de ~200 lignes est plus lisible que six fichiers qui s'appellent entre eux.
## Les composants seront extraits quand les créatures devront partager cette logique
## (lot 3), pas avant.

signal entered_water()
signal left_water()
signal breath_low()
signal drowned()

enum State { GROUND, AIR, CRAWL, SWIM }

@export var config: MotionConfig

var room: Room
var state: State = State.AIR
var breath: float = 0.0
var facing: int = 1

var _coyote: float = 0.0
var _buffer: float = 0.0
var _was_in_water: bool = false
var _breath_warned: bool = false
var _spawn: Vector2 = Vector2.ZERO

@onready var _shape_stand: CollisionShape2D = $ShapeStand
@onready var _shape_crawl: CollisionShape2D = $ShapeCrawl
@onready var _visual: PlayerVisual = $Visual


func _ready() -> void:
	assert(config != null, "Player sans MotionConfig")
	floor_max_angle = deg_to_rad(config.floor_max_angle_deg)
	floor_snap_length = 4.0
	breath = config.breath_seconds
	_spawn = global_position
	_set_crawling(false)


func set_spawn(p: Vector2) -> void:
	_spawn = p
	global_position = p


func respawn() -> void:
	global_position = _spawn
	velocity = Vector2.ZERO
	breath = config.breath_seconds
	_breath_warned = false
	state = State.AIR


func _physics_process(delta: float) -> void:
	var submerged: bool = _is_submerged()
	var in_water: bool = room != null and room.is_in_water(global_position)

	if in_water and not _was_in_water:
		velocity = PlayerMotion.on_water_entry(velocity, config)
		entered_water.emit()
	elif not in_water and _was_in_water:
		left_water.emit()
	_was_in_water = in_water

	_update_breath(submerged, delta)

	if in_water:
		_swim(delta)
	else:
		_walk(delta)

	move_and_slide()
	_update_visual()


# ---------------------------------------------------------------- terre

func _walk(delta: float) -> void:
	var input_x: float = Input.get_axis(&"move_left", &"move_right")
	var wants_crawl: bool = Input.is_action_pressed(&"crawl")
	var running: bool = Input.is_action_pressed(&"run")

	if is_on_floor():
		_coyote = config.coyote_time
		if state == State.SWIM or state == State.AIR:
			state = State.GROUND
	else:
		_coyote = maxf(_coyote - delta, 0.0)
		state = State.AIR

	if Input.is_action_just_pressed(&"jump"):
		_buffer = config.jump_buffer
	else:
		_buffer = maxf(_buffer - delta, 0.0)

	var crawling: bool = false
	if is_on_floor():
		if wants_crawl:
			crawling = true
		elif state == State.CRAWL and not _can_stand():
			crawling = true
	_set_crawling(crawling)
	if crawling:
		state = State.CRAWL

	var target: float = config.crawl_speed if crawling \
			else (config.run_speed if running else config.walk_speed)

	if is_on_floor():
		velocity = PlayerMotion.ground_horizontal(velocity, input_x, target, delta, config)
	else:
		velocity = PlayerMotion.air_horizontal(velocity, input_x, target, delta, config)
		velocity = PlayerMotion.apply_gravity(velocity, delta, config)

	if _buffer > 0.0 and _coyote > 0.0 and not crawling:
		velocity = PlayerMotion.jump(velocity, config)
		_buffer = 0.0
		_coyote = 0.0
		state = State.AIR
	elif Input.is_action_just_released(&"jump"):
		velocity = PlayerMotion.cut_jump(velocity, config)

	if not is_zero_approx(input_x):
		facing = signi(int(signf(input_x)))


func _can_stand() -> bool:
	_shape_stand.disabled = false
	_shape_crawl.disabled = true
	var blocked: bool = test_move(global_transform, Vector2(0.0, -1.0))
	if blocked:
		_shape_stand.disabled = true
		_shape_crawl.disabled = false
	return not blocked


func _set_crawling(crawling: bool) -> void:
	_shape_stand.disabled = crawling
	_shape_crawl.disabled = not crawling


# ---------------------------------------------------------------- eau

func _swim(delta: float) -> void:
	state = State.SWIM
	_set_crawling(false)
	var input := Vector2(
		Input.get_axis(&"move_left", &"move_right"),
		Input.get_axis(&"move_up", &"move_down"))
	var depth: float = room.depth_at(global_position)
	velocity = PlayerMotion.swim(velocity, input, depth, delta, config)

	# Sortir de l'eau d'une impulsion quand on est juste sous la surface.
	if Input.is_action_just_pressed(&"jump") and depth < 10.0:
		velocity.y = -config.surface_jump_speed

	if not is_zero_approx(input.x):
		facing = signi(int(signf(input.x)))


func _is_submerged() -> bool:
	if room == null:
		return false
	return room.is_in_water(global_position + Vector2(0.0, -4.0))


func _update_breath(submerged: bool, delta: float) -> void:
	breath = PlayerMotion.breath_after(breath, submerged, delta, config)
	var ratio: float = breath / config.breath_seconds
	if submerged and ratio <= config.breath_warning_ratio and not _breath_warned:
		_breath_warned = true
		breath_low.emit()
	elif ratio > config.breath_warning_ratio:
		_breath_warned = false
	if breath <= 0.0:
		drowned.emit()
		respawn()


func breath_ratio() -> float:
	return breath / config.breath_seconds


# ---------------------------------------------------------------- rendu

func _update_visual() -> void:
	_visual.facing = facing
	match state:
		State.SWIM:
			_visual.play(&"swim")
		State.CRAWL:
			_visual.play(&"crawl")
		State.AIR:
			_visual.play(&"jump")
		_:
			if absf(velocity.x) < 4.0:
				_visual.play(&"idle")
			elif absf(velocity.x) > config.walk_speed + 12.0:
				_visual.play(&"run")
			else:
				_visual.play(&"walk")
	_visual.breath_ratio = breath_ratio()


func state_name() -> String:
	return ["GROUND", "AIR", "CRAWL", "SWIM"][int(state)]
