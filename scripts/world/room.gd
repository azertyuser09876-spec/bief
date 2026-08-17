class_name Room
extends Node2D
## Construit les collisions à partir d'une RoomData et dessine tout le décor par code.
## Aucune image de fond : le rendu est procédural et déterministe (graine = room_id).

const VEG_LAYER: int = 0

@export var data: RoomData

var _rng := RandomNumberGenerator.new()
var _time: float = 0.0
var _bodies: Node2D


func _ready() -> void:
	if data != null:
		build()


func build() -> void:
	assert(data != null, "Room.build() sans RoomData")
	_rng.seed = hash(String(data.room_id))
	if _bodies != null:
		_bodies.queue_free()
	_bodies = Node2D.new()
	_bodies.name = "Collisions"
	add_child(_bodies)

	for r: Rect2i in data.solids:
		_add_body(r, false)
	for r: Rect2i in data.platforms:
		_add_body(r, true)
	_add_walls()
	queue_redraw()


func _add_body(r: Rect2i, one_way: bool) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(r.position) + Vector2(r.size) * 0.5
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(r.size)
	shape.shape = rect
	shape.one_way_collision = one_way
	shape.one_way_collision_margin = 2.0
	body.add_child(shape)
	_bodies.add_child(body)


## Murs invisibles sur les bords, pour qu'on ne sorte pas de l'écran.
func _add_walls() -> void:
	var t: int = 16
	var s: Vector2i = data.size
	_add_body(Rect2i(-t, -t, s.x + t * 2, t), false)
	_add_body(Rect2i(-t, s.y, s.x + t * 2, t), false)
	_add_body(Rect2i(-t, 0, t, s.y), false)
	_add_body(Rect2i(s.x, 0, t, s.y), false)


func is_in_water(p: Vector2) -> bool:
	return data != null and data.is_in_water(p)


func depth_at(p: Vector2) -> float:
	return data.depth_at(p) if data != null else 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


# ---------------------------------------------------------------- rendu

func _c(i: int) -> Color:
	if data == null or data.palette.size() <= i:
		return Color.MAGENTA
	return data.palette[i]


func _draw() -> void:
	if data == null:
		return
	_rng.seed = hash(String(data.room_id))
	_draw_background()
	for r: Rect2i in data.solids:
		_draw_solid(r)
	for r: Rect2i in data.platforms:
		_draw_platform(r)
	for r: Rect2i in data.vegetation:
		_draw_vegetation(r)
	for r: Rect2i in data.water:
		_draw_water(r)


func _draw_background() -> void:
	var s: Vector2i = data.size
	draw_rect(Rect2(Vector2.ZERO, Vector2(s)), _c(1))
	# bandes horizontales de profondeur
	var y: int = 0
	while y < s.y:
		draw_rect(Rect2(0, y, s.x, 12), _c(0))
		y += 26
	# silhouettes de conduites verticales au fond
	for i in 5:
		var x: float = _rng.randf_range(0.0, float(s.x))
		var w: float = _rng.randf_range(8.0, 22.0)
		draw_rect(Rect2(x, 0, w, float(s.y)), _c(2))
		draw_rect(Rect2(x, 0, 1, float(s.y)), _c(3))


func _draw_solid(r: Rect2i) -> void:
	var rect := Rect2(r)
	draw_rect(rect, _c(3))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 3)), _c(4))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 1)), _c(5))
	if rect.size.y > 6:
		draw_rect(Rect2(rect.position + Vector2(0, rect.size.y - 3),
				Vector2(rect.size.x, 3)), _c(2))
	# grain : rivets et taches de rouille, déterministes
	var count: int = int(rect.get_area() / 260.0)
	for i in count:
		var p := Vector2(
			roundf(_rng.randf_range(rect.position.x + 1, rect.end.x - 2)),
			roundf(_rng.randf_range(rect.position.y + 4, rect.end.y - 2)))
		draw_rect(Rect2(p, Vector2.ONE), _c(2) if _rng.randf() < 0.65 else _c(10))


func _draw_platform(r: Rect2i) -> void:
	var rect := Rect2(r)
	draw_rect(rect, _c(10))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 1)), _c(5))
	var x: float = rect.position.x + 2.0
	while x < rect.end.x - 1.0:
		draw_rect(Rect2(x, rect.position.y + 2, 1, maxf(rect.size.y - 2, 1)), _c(2))
		x += 5.0


func _draw_vegetation(r: Rect2i) -> void:
	var rect := Rect2(r)
	var x: float = rect.position.x
	while x < rect.end.x:
		var h: float = _rng.randf_range(3.0, float(maxf(rect.size.y, 4)))
		var lean: float = _rng.randf_range(-1.0, 1.0)
		draw_line(Vector2(x, rect.end.y), Vector2(x + lean, rect.end.y - h), _c(9), 1.0)
		if h > 5.0:
			draw_rect(Rect2(x + lean - 1.0, rect.end.y - h - 1.0, 2, 2), _c(9))
		x += _rng.randf_range(2.0, 5.0)


func _draw_water(r: Rect2i) -> void:
	var rect := Rect2(r)
	var deep := _c(6)
	deep.a = 0.72
	var shallow := _c(7)
	shallow.a = 0.52
	draw_rect(rect, shallow)
	if rect.size.y > 24:
		draw_rect(Rect2(rect.position + Vector2(0, 24),
				rect.size - Vector2(0, 24)), deep)
	# surface animée
	var x: float = rect.position.x
	while x < rect.end.x:
		var wave: float = sin((x * 0.18) + _time * 1.6) * 1.0
		draw_rect(Rect2(x, rect.position.y + wave, 2, 1), _c(8))
		x += 2.0
