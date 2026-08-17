extends TestCase
## Tests du déplacement. Ils tournent sans monde physique : c'est tout l'intérêt
## d'avoir isolé les calculs dans PlayerMotion.

var cfg: MotionConfig = load("res://data/player/motion_default.tres")


func test_gravite_atteint_la_vitesse_terminale() -> void:
	var v := Vector2.ZERO
	for i in 120:
		v = PlayerMotion.apply_gravity(v, 1.0 / 60.0, cfg)
	assert_almost(v.y, cfg.max_fall_speed, 0.01, "vitesse terminale")


func test_gravite_ne_depasse_jamais_le_maximum() -> void:
	var v := Vector2(0.0, cfg.max_fall_speed)
	v = PlayerMotion.apply_gravity(v, 1.0, cfg)
	assert_almost(v.y, cfg.max_fall_speed, 0.01, "pas de depassement en un grand pas")


func test_saut_est_deterministe() -> void:
	var a: Vector2 = PlayerMotion.jump(Vector2(30.0, 12.0), cfg)
	var b: Vector2 = PlayerMotion.jump(Vector2(30.0, -140.0), cfg)
	assert_eq(a.y, b.y, "le saut ne depend pas de la vitesse verticale precedente")
	assert_almost(a.x, 30.0, 0.001, "le saut ne touche pas a l'horizontale")


func test_hauteur_de_saut_plausible() -> void:
	# h = v^2 / (2g) — doit permettre de franchir une plateforme, sans voler.
	var h: float = (cfg.jump_speed * cfg.jump_speed) / (2.0 * cfg.gravity)
	assert_gt(h, 22.0, "saut trop bas pour la geometrie des salles")
	assert_lt(h, 42.0, "saut trop haut, le personnage volerait")


func test_saut_ecrete_a_la_relache() -> void:
	var v: Vector2 = PlayerMotion.cut_jump(Vector2(0.0, -cfg.jump_speed), cfg)
	assert_almost(v.y, -cfg.jump_cut_speed, 0.001, "montee ecretee")
	var descente: Vector2 = PlayerMotion.cut_jump(Vector2(0.0, 50.0), cfg)
	assert_almost(descente.y, 50.0, 0.001, "une chute n'est jamais ecretee")


func test_acceleration_au_sol_converge() -> void:
	var v := Vector2.ZERO
	for i in 60:
		v = PlayerMotion.ground_horizontal(v, 1.0, cfg.run_speed, 1.0 / 60.0, cfg)
	assert_almost(v.x, cfg.run_speed, 0.01, "vitesse de course atteinte")


func test_friction_ramene_a_zero() -> void:
	var v := Vector2(cfg.run_speed, 0.0)
	for i in 60:
		v = PlayerMotion.ground_horizontal(v, 0.0, cfg.walk_speed, 1.0 / 60.0, cfg)
	assert_almost(v.x, 0.0, 0.01, "arret complet sans entree")


func test_nage_est_bornee() -> void:
	var v := Vector2.ZERO
	for i in 300:
		v = PlayerMotion.swim(v, Vector2(1.0, 1.0), 30.0, 1.0 / 60.0, cfg)
	assert_lt(v.length(), cfg.swim_speed * 1.7, "la nage ne s'emballe pas")


func test_flottabilite_fait_remonter() -> void:
	var profond: Vector2 = PlayerMotion.swim(Vector2.ZERO, Vector2.ZERO, 60.0, 1.0, cfg)
	assert_lt(profond.y, 0.0, "en profondeur, on remonte")
	var surface: Vector2 = PlayerMotion.swim(Vector2.ZERO, Vector2.ZERO, 0.0, 1.0, cfg)
	assert_almost(surface.y, 0.0, 0.001, "en surface, pas de poussee")


func test_entree_dans_l_eau_amortit() -> void:
	var v: Vector2 = PlayerMotion.on_water_entry(Vector2(0.0, 400.0), cfg)
	assert_lt(v.y, 400.0, "la chute est amortie a l'entree dans l'eau")
	assert_gt(v.y, 0.0, "mais on continue de descendre")


func test_respiration_se_vide_et_se_recharge() -> void:
	var b: float = cfg.breath_seconds
	for i in 60:
		b = PlayerMotion.breath_after(b, true, 1.0 / 60.0, cfg)
	assert_almost(b, cfg.breath_seconds - 1.0, 0.01, "une seconde sous l'eau")
	b = PlayerMotion.breath_after(b, false, 1.0, cfg)
	assert_almost(b, cfg.breath_seconds, 0.01, "recharge rapide a l'air libre")


func test_respiration_ne_devient_pas_negative() -> void:
	var b: float = PlayerMotion.breath_after(0.05, true, 10.0, cfg)
	assert_almost(b, 0.0, 0.0001, "plancher a zero")
