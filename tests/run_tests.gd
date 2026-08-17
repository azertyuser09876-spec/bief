extends SceneTree
## Exécuteur de tests. Lancement :
##   godot --headless --path . --script tests/run_tests.gd
## Renvoie 0 si tout passe, 1 sinon — ce qui suffit à faire échouer la CI.

const ROOTS: PackedStringArray = ["res://tests/unit", "res://tests/integration"]


func _initialize() -> void:
	var files: PackedStringArray = []
	for root: String in ROOTS:
		_collect(root, files)
	files.sort()

	var total_tests: int = 0
	var total_assertions: int = 0
	var all_failures: PackedStringArray = []

	print("")
	print("=== Bief : suite de tests (%d fichiers) ===" % files.size())

	for path: String in files:
		var script: GDScript = load(path) as GDScript
		if script == null:
			all_failures.append("%s : script illisible" % path)
			continue
		var instance: TestCase = script.new() as TestCase
		if instance == null:
			all_failures.append("%s : le script n'étend pas TestCase" % path)
			continue

		var names: PackedStringArray = []
		for m: Dictionary in instance.get_method_list():
			var n: String = String(m.get("name", ""))
			if n.begins_with("test_") and not names.has(n):
				names.append(n)
		names.sort()

		var before: int = instance.failures.size()
		for n: String in names:
			instance.set_current(n)
			instance.call(n)
			total_tests += 1
		total_assertions += instance.assertions

		var failed: int = instance.failures.size() - before
		var short: String = path.get_file()
		if failed == 0:
			print("  OK    %-28s %d test(s)" % [short, names.size()])
		else:
			print("  ECHEC %-28s %d test(s), %d erreur(s)" % [short, names.size(), failed])
		for f: String in instance.failures:
			all_failures.append("%s :: %s" % [short, f])

	print("")
	print("--- %d test(s), %d assertion(s), %d echec(s) ---"
		% [total_tests, total_assertions, all_failures.size()])
	for f: String in all_failures:
		print("  ! " + f)
	print("")

	quit(1 if all_failures.size() > 0 else 0)


func _collect(dir_path: String, out: PackedStringArray) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name: String = dir.get_next()
	while name != "":
		var full: String = dir_path.path_join(name)
		if dir.current_is_dir():
			_collect(full, out)
		elif name.begins_with("test_") and name.ends_with(".gd"):
			out.append(full)
		name = dir.get_next()
	dir.list_dir_end()
