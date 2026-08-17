extends SceneTree
## Test de fumée : charge scenes/main.tscn, simule des entrées et vérifie que le
## personnage se comporte correctement. Tourne en headless (la physique fonctionne,
## seul le rendu est désactivé). Lancement :
##   godot --headless --path . --script tests/smoke_main.gd

var _main: Node
var _player: Node
var _t: float = 0.0
var _step: int = 0
var _x_start: float = 0.0
var _breath_before: float = 0.0
var _failures: PackedStringArray = []


func _initialize() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	if scene == null:
		_fail("scenes/main.tscn introuvable")
		quit(1)
		return
	_main = scene.instantiate()
	root.add_child(_main)
	_player = _main.get_node_or_null("Player")
	if _player == null:
		_fail("aucun noeud Player dans la scene principale")
		quit(1)
		return
	print("[SMOKE] scene principale chargee")


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  OK    " + message)
	else:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append(message)
	print("  ECHEC " + message)


func _process(delta: float) -> bool:
	# En headless il n'y a pas de synchronisation verticale : les images defilent
	# beaucoup plus vite que le temps reel. On raisonne donc en secondes accumulees,
	# jamais en nombre d'images.
	_t += delta

	if _step == 0 and _t > 1.0:
		_step = 1
		_check(_player.is_on_floor(), "le joueur repose sur le sol apres 1 s")
		_check(absf(_player.global_position.y - 200.0) < 8.0,
			"atterrissage a la bonne hauteur (y=%.1f, attendu ~200)" % _player.global_position.y)
		_check(_player.state_name() == "GROUND",
			"etat GROUND au repos (obtenu %s)" % _player.state_name())
		_x_start = _player.global_position.x
		Input.action_press(&"move_right")

	elif _step == 1 and _t > 2.0:
		_step = 2
		Input.action_release(&"move_right")
		var travelled: float = _player.global_position.x - _x_start
		_check(travelled > 50.0,
			"deplacement vers la droite (%.0f px en 1 s, marche a 70 px/s)" % travelled)
		_check(_player.is_on_floor(), "toujours au sol apres la marche")

	elif _step == 2 and _t > 2.6:
		_step = 3
		_check(absf(_player.velocity.x) < 2.0, "arret complet quand on relache")
		_player.global_position = Vector2(376.0, 230.0)
		_player.velocity = Vector2.ZERO
		_breath_before = _player.breath

	elif _step == 3 and _t > 3.6:
		_step = 4
		_check(_player.state_name() == "SWIM",
			"etat SWIM dans l'eau (obtenu %s)" % _player.state_name())
		_check(_player.breath < _breath_before,
			"la reserve d'air diminue sous l'eau (%.2f -> %.2f)"
			% [_breath_before, _player.breath])
		_check(_player.global_position.y > 195.0, "le joueur reste dans le bassin")
		# on verifie que le conduit bas oblige bien a ramper
		_player.global_position = Vector2(140.0, 198.0)
		_player.velocity = Vector2.ZERO
		Input.action_press(&"move_right")

	elif _step == 4 and _t > 5.2:
		_step = 5
		Input.action_release(&"move_right")
		_check(_player.global_position.x < 172.0,
			"debout, le conduit bloque le passage (x=%.0f, dalle a x=150)"
			% _player.global_position.x)
		Input.action_press(&"crawl")
		Input.action_press(&"move_right")

	elif _step == 5 and _t > 8.2:
		_step = 6
		Input.action_release(&"crawl")
		Input.action_release(&"move_right")
		_check(_player.global_position.x > 200.0,
			"en rampant, on traverse le conduit (x=%.0f)" % _player.global_position.x)
		print("")
		if _failures.is_empty():
			print("[SMOKE] tout est conforme")
			quit(0)
		else:
			print("[SMOKE] %d probleme(s)" % _failures.size())
			quit(1)

	return false
