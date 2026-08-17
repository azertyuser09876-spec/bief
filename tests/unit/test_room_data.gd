extends TestCase
## Tests de la salle. L'eau est une donnée, pas un volume physique : elle est donc
## testable sans instancier quoi que ce soit.

var room: RoomData = load("res://data/rooms/room_01.tres")


func test_la_salle_livree_est_valide() -> void:
	var errors: Array[String] = room.validate()
	assert_eq(errors.size(), 0, "erreurs de validation : %s" % str(errors))


func test_le_point_d_apparition_est_dans_la_salle() -> void:
	assert_true(room.bounds().has_point(room.spawn), "apparition hors salle")


func test_le_point_d_apparition_est_au_sec() -> void:
	assert_false(room.is_in_water(Vector2(room.spawn)),
		"on ne commence pas la partie sous l'eau")


func test_detection_d_eau() -> void:
	var eau: Rect2i = room.water[0]
	var dedans := Vector2(eau.position) + Vector2(eau.size) * 0.5
	var dehors := Vector2(eau.position) - Vector2(10.0, 10.0)
	assert_true(room.is_in_water(dedans), "centre du bassin")
	assert_false(room.is_in_water(dehors), "hors du bassin")


func test_profondeur_croissante() -> void:
	var eau: Rect2i = room.water[0]
	var haut := Vector2(eau.position) + Vector2(eau.size.x * 0.5, 2.0)
	var bas := Vector2(eau.position) + Vector2(eau.size.x * 0.5, eau.size.y - 2.0)
	assert_lt(room.depth_at(haut), room.depth_at(bas), "plus bas = plus profond")
	assert_almost(room.depth_at(haut), 2.0, 0.001, "profondeur juste sous la surface")


func test_profondeur_nulle_hors_de_l_eau() -> void:
	assert_almost(room.depth_at(Vector2(1.0, 1.0)), 0.0, 0.001, "pas d'eau au plafond")


func test_palette_complete() -> void:
	assert_eq(room.palette.size(), 11, "la salle doit definir 11 couleurs")


func test_une_salle_vide_est_rejetee() -> void:
	var vide := RoomData.new()
	var errors: Array[String] = vide.validate()
	assert_gt(float(errors.size()), 0.0, "une salle sans sol doit etre invalide")


func test_aucun_bloc_de_taille_nulle() -> void:
	for r: Rect2i in room.solids:
		assert_gt(float(r.size.x * r.size.y), 0.0, "bloc degenere en %s" % str(r.position))
