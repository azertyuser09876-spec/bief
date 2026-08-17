class_name PlayerMotion
extends RefCounted
## Mathématiques du déplacement, sans dépendance au moteur physique ni aux nœuds.
## Tout est statique et pur : entrée -> sortie. C'est ce qui rend le contrôleur testable
## en headless, sans monde physique.


static func apply_gravity(velocity: Vector2, delta: float, cfg: MotionConfig) -> Vector2:
	var v: Vector2 = velocity
	v.y = minf(v.y + cfg.gravity * delta, cfg.max_fall_speed)
	return v


static func ground_horizontal(velocity: Vector2, input_x: float, target_speed: float,
		delta: float, cfg: MotionConfig) -> Vector2:
	var v: Vector2 = velocity
	if is_zero_approx(input_x):
		v.x = move_toward(v.x, 0.0, cfg.ground_friction * delta)
	else:
		v.x = move_toward(v.x, input_x * target_speed, cfg.ground_accel * delta)
	return v


static func air_horizontal(velocity: Vector2, input_x: float, target_speed: float,
		delta: float, cfg: MotionConfig) -> Vector2:
	var v: Vector2 = velocity
	if is_zero_approx(input_x):
		return v
	var target: float = input_x * target_speed * cfg.air_control
	if absf(v.x) > absf(target) and signf(v.x) == signf(target):
		return v  # on ne freine pas un saut lancé
	v.x = move_toward(v.x, target, cfg.air_accel * delta)
	return v


static func jump(velocity: Vector2, cfg: MotionConfig) -> Vector2:
	var v: Vector2 = velocity
	v.y = -cfg.jump_speed
	return v


## Saut à hauteur variable : relâcher la touche écrête la montée.
static func cut_jump(velocity: Vector2, cfg: MotionConfig) -> Vector2:
	var v: Vector2 = velocity
	if v.y < -cfg.jump_cut_speed:
		v.y = -cfg.jump_cut_speed
	return v


static func swim(velocity: Vector2, input: Vector2, depth_below_surface: float,
		delta: float, cfg: MotionConfig) -> Vector2:
	var v: Vector2 = velocity
	if input.length_squared() > 0.0:
		var target: Vector2 = input.normalized() * cfg.swim_speed
		v = v.move_toward(target, cfg.swim_accel * delta)
	else:
		v = v.move_toward(Vector2.ZERO, cfg.swim_damping * 60.0 * delta)
	# Flottabilité : d'autant plus forte qu'on est profond, nulle en surface.
	if depth_below_surface > 0.0:
		v.y -= cfg.buoyancy * delta * clampf(depth_below_surface / 40.0, 0.0, 1.0)
	v.y = clampf(v.y, -cfg.swim_speed * 1.6, cfg.swim_speed * 1.6)
	return v


## Amortissement à l'entrée dans l'eau : on ne plonge pas comme une pierre.
static func on_water_entry(velocity: Vector2, cfg: MotionConfig) -> Vector2:
	return velocity * cfg.water_entry_damping


static func breath_after(current: float, submerged: bool, delta: float,
		cfg: MotionConfig) -> float:
	if submerged:
		return maxf(current - delta, 0.0)
	return minf(current + cfg.breath_recovery_per_second * delta, cfg.breath_seconds)
