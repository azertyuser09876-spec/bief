extends CanvasLayer
## Superposition de débogage, touche F3. Rien de tout cela n'est destiné au joueur :
## le jeu final doit être lisible sans aucun de ces chiffres.

@export var player_path: NodePath

var _player: Player
var _label: Label


func _ready() -> void:
	layer = 100
	_label = Label.new()
	_label.position = Vector2(6.0, 4.0)
	_label.add_theme_font_size_override("font_size", 9)
	_label.add_theme_color_override("font_color", Color(0.85, 0.92, 0.80))
	_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0))
	_label.add_theme_constant_override("outline_size", 4)
	add_child(_label)
	visible = false
	if not player_path.is_empty():
		_player = get_node_or_null(player_path) as Player


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_toggle"):
		visible = not visible


func _process(_delta: float) -> void:
	if not visible or _player == null:
		return
	var lines: PackedStringArray = [
		"fps    %d" % Engine.get_frames_per_second(),
		"etat   %s" % _player.state_name(),
		"pos    %d, %d" % [_player.global_position.x, _player.global_position.y],
		"vel    %d, %d" % [_player.velocity.x, _player.velocity.y],
		"sol    %s" % ("oui" if _player.is_on_floor() else "non"),
		"air    %.1f s  (%d%%)" % [_player.breath, _player.breath_ratio() * 100.0],
	]
	_label.text = "\n".join(lines)
