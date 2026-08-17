class_name MotionConfig
extends Resource
## Tous les réglages de déplacement du protagoniste.
## Aucune valeur de gameplay ne doit être écrite en dur ailleurs.

@export_group("Sol")
@export var walk_speed: float = 70.0
@export var run_speed: float = 122.0
@export var crawl_speed: float = 42.0
@export var ground_accel: float = 900.0
@export var ground_friction: float = 1200.0
@export var floor_max_angle_deg: float = 50.0

@export_group("Air")
@export var gravity: float = 900.0
@export var max_fall_speed: float = 420.0
@export var jump_speed: float = 232.0
@export var jump_cut_speed: float = 78.0
@export var air_accel: float = 520.0
@export var air_control: float = 0.75
@export var coyote_time: float = 0.10
@export var jump_buffer: float = 0.12

@export_group("Pente")
@export var slide_angle_deg: float = 44.0
@export var slide_accel: float = 260.0

@export_group("Eau")
@export var swim_speed: float = 62.0
@export var swim_accel: float = 420.0
@export var swim_damping: float = 3.2
@export var buoyancy: float = 55.0
@export var water_entry_damping: float = 0.45
@export var surface_jump_speed: float = 190.0

@export_group("Respiration")
@export var breath_seconds: float = 25.0
@export var breath_warning_ratio: float = 0.30
@export var breath_recovery_per_second: float = 12.0
