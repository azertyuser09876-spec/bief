class_name PlayerVisual
extends Sprite2D
## Couche visuelle : elle lit l'état du gameplay, jamais l'inverse.
## (Règle du § 4 du cahier des charges.)

const ROWS: Dictionary = {
	&"idle": 0, &"walk": 1, &"run": 2, &"jump": 3,
	&"crawl": 4, &"swim": 5, &"fear": 6, &"carry": 7,
}
const COUNTS: Dictionary = {
	&"idle": 4, &"walk": 6, &"run": 6, &"jump": 3,
	&"crawl": 4, &"swim": 4, &"fear": 2, &"carry": 2,
}
const FPS: Dictionary = {
	&"idle": 6.0, &"walk": 10.0, &"run": 14.0, &"jump": 8.0,
	&"crawl": 8.0, &"swim": 10.0, &"fear": 4.0, &"carry": 4.0,
}

var facing: int = 1
## Sert au signal visuel de manque d'air : la couleur se vide progressivement.
var breath_ratio: float = 1.0

var _anim: StringName = &"idle"
var _t: float = 0.0


func _ready() -> void:
	hframes = 6
	vframes = 8
	centered = true


func play(anim: StringName) -> void:
	if anim == _anim:
		return
	_anim = anim
	_t = 0.0


func _process(delta: float) -> void:
	_t += delta
	var count: int = int(COUNTS.get(_anim, 1))
	var fps: float = float(FPS.get(_anim, 8.0))
	var row: int = int(ROWS.get(_anim, 0))
	var col: int = int(_t * fps) % count
	frame = row * hframes + col
	flip_h = facing < 0
	# perte de couleur quand l'air manque, sans aucun élément d'interface
	var t: float = clampf(breath_ratio / 0.3, 0.0, 1.0)
	modulate = Color(1.0, 1.0, 1.0).lerp(Color(0.62, 0.70, 0.78), 1.0 - t)
