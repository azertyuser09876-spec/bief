class_name TestCase
extends RefCounted
## Micro-framework de test, sans dépendance externe (décision D6).
## Chaque fichier tests/**/test_*.gd étend TestCase ; chaque méthode test_* est exécutée.

var failures: PackedStringArray = []
var assertions: int = 0

var _current: String = ""


func set_current(name: String) -> void:
	_current = name


func fail(message: String) -> void:
	failures.append("%s : %s" % [_current, message])


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		fail(message)


func assert_true(condition: bool, message: String = "attendu vrai") -> void:
	check(condition, message)


func assert_false(condition: bool, message: String = "attendu faux") -> void:
	check(not condition, message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	check(actual == expected, "%s (obtenu %s, attendu %s)" % [message, str(actual), str(expected)])


func assert_almost(actual: float, expected: float, tolerance: float = 0.001,
		message: String = "") -> void:
	check(absf(actual - expected) <= tolerance,
		"%s (obtenu %.4f, attendu %.4f +/- %.4f)" % [message, actual, expected, tolerance])


func assert_gt(actual: float, threshold: float, message: String = "") -> void:
	check(actual > threshold, "%s (obtenu %.4f, attendu > %.4f)" % [message, actual, threshold])


func assert_lt(actual: float, threshold: float, message: String = "") -> void:
	check(actual < threshold, "%s (obtenu %.4f, attendu < %.4f)" % [message, actual, threshold])
