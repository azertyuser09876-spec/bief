class_name RoomData
extends Resource
## Une salle est décrite par des données, pas par une scène dessinée à la main.
## C'est ce qui permet de la tester en headless et d'en créer de nouvelles en trois lignes.

@export var room_id: StringName = &"room_00"
@export var display_name: String = ""
@export var size: Vector2i = Vector2i(480, 270)
@export var spawn: Vector2i = Vector2i(48, 200)

@export_group("Géométrie")
## Blocs pleins : murs, sol, structures.
@export var solids: Array[Rect2i] = []
## Plateformes traversables par le bas.
@export var platforms: Array[Rect2i] = []
## Volumes d'eau.
@export var water: Array[Rect2i] = []
## Décor sans collision (touffes de végétation posées sur une arête).
@export var vegetation: Array[Rect2i] = []

@export_group("Ambiance")
## 11 couleurs, voir docs/PROMPTS_ASSETS.md § 1.
@export var palette: PackedColorArray = PackedColorArray()


func is_in_water(p: Vector2) -> bool:
	for r: Rect2i in water:
		if Rect2(r).has_point(p):
			return true
	return false


## Ordonnée de la surface au-dessus du point, ou INF si le point n'est pas dans l'eau.
func water_surface_y(p: Vector2) -> float:
	var best: float = INF
	for r: Rect2i in water:
		if Rect2(r).has_point(p):
			best = minf(best, float(r.position.y))
	return best


## Profondeur sous la surface, 0.0 hors de l'eau.
func depth_at(p: Vector2) -> float:
	var surface: float = water_surface_y(p)
	if surface == INF:
		return 0.0
	return maxf(p.y - surface, 0.0)


func bounds() -> Rect2i:
	return Rect2i(Vector2i.ZERO, size)


## Vérifie qu'une salle est jouable. Utilisé par les tests et au chargement.
func validate() -> Array[String]:
	var errors: Array[String] = []
	if size.x <= 0 or size.y <= 0:
		errors.append("taille invalide")
	if not bounds().has_point(spawn):
		errors.append("le point d'apparition est hors de la salle")
	if solids.is_empty():
		errors.append("aucun bloc plein : le joueur tomberait indéfiniment")
	if palette.size() < 11:
		errors.append("palette incomplète : %d couleurs au lieu de 11" % palette.size())
	for r: Rect2i in solids:
		if r.size.x <= 0 or r.size.y <= 0:
			errors.append("bloc plein de taille nulle en %s" % str(r.position))
	return errors
