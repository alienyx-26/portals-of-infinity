## Comparação de versões no formato MAJOR.MINOR.PATCH ("1.2.3").
class_name Semver
extends RefCounted


## Retorna -1 se a < b, 0 se iguais, 1 se a > b. Partes ausentes valem 0.
static func compare(a: String, b: String) -> int:
	var pa: PackedStringArray = a.strip_edges().split(".")
	var pb: PackedStringArray = b.strip_edges().split(".")
	for i: int in 3:
		var va: int = int(pa[i]) if i < pa.size() else 0
		var vb: int = int(pb[i]) if i < pb.size() else 0
		if va != vb:
			return -1 if va < vb else 1
	return 0


static func is_valid(v: String) -> bool:
	var parts: PackedStringArray = v.strip_edges().split(".")
	if parts.size() != 3:
		return false
	for p: String in parts:
		if not p.is_valid_int() or int(p) < 0:
			return false
	return true
