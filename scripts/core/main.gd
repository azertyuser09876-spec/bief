extends Node2D
## Point d'entrée du lot 1 : charge une salle, y place le joueur, cadre la caméra fixe.

@export var room_data: RoomData

@onready var _room: Room = $Room
@onready var _player: Player = $Player
@onready var _camera: Camera2D = $Camera2D


func _ready() -> void:
	assert(room_data != null, "Main sans RoomData")
	for e: String in room_data.validate():
		push_error("Salle %s invalide : %s" % [room_data.room_id, e])
	_room.data = room_data
	_room.build()
	_player.room = _room
	_player.set_spawn(Vector2(room_data.spawn))
	_camera.position = Vector2(room_data.size) * 0.5
	_camera.make_current()
	_player.drowned.connect(func() -> void: Log.info("player", "noyade, retour au depart"))
	_player.entered_water.connect(func() -> void: Log.debug("player", "entree dans l'eau"))
	Log.info("core", "salle %s chargee : %d blocs, %d plateformes, %d volumes d'eau" % [
		room_data.room_id, room_data.solids.size(),
		room_data.platforms.size(), room_data.water.size()])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"reset"):
		_player.respawn()
		Log.info("core", "replacement manuel au point de depart")
