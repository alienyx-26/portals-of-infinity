## Desenha os glifos provisórios do NEXUS com formas geométricas originais (sem arte externa).
## A arte final dos glifos chega na Fase 6; os IDs de glifo continuam os mesmos.
class_name GlyphDrawer
extends RefCounted

const CATEGORY_COLORS: Array[Color] = [
	Color(1.0, 0.45, 0.3),   # guerreiro
	Color(0.45, 0.95, 0.5),  # criatura
	Color(0.85, 0.9, 1.0),   # arma
	Color(1.0, 0.8, 0.3),    # artefato
	Color(0.75, 0.45, 1.0),  # cristal
	Color(0.3, 0.9, 1.0),    # energia
	Color(0.4, 0.6, 1.0),    # portal
	Color(1.0, 0.4, 0.85),   # poder
]
const TIER_COLORS: Array[Color] = [
	Color(0.75, 0.78, 0.85), Color(0.4, 0.9, 0.6), Color(0.45, 0.7, 1.0), Color(1.0, 0.75, 0.25)]


static func color_for(sym: NexusSymbolDef) -> Color:
	return CATEGORY_COLORS[sym.category]


static func tier_color(tier: int) -> Color:
	return TIER_COLORS[tier] if tier >= 0 and tier < TIER_COLORS.size() else Color(0.6, 0.6, 0.65)


## Desenha o glifo centrado em `c` com raio `r`. `deciphered=false` desenha o glifo apagado.
static func draw(ci: CanvasItem, glyph: String, c: Vector2, r: float, col: Color, deciphered: bool = true) -> void:
	var w: float = maxf(2.0, r * 0.09)
	if not deciphered:
		# Glifo apagado: anel tracejado com pontos internos (sem forma reconhecível de propósito).
		var dim := Color(0.45, 0.45, 0.58, 0.9)
		for i: int in 10:
			var a0: float = TAU * float(i) / 10.0
			ci.draw_arc(c, r * 0.78, a0, a0 + TAU / 20.0, 6, dim, w * 0.7, true)
		ci.draw_circle(c + Vector2(-r * 0.2, -r * 0.12), r * 0.07, dim)
		ci.draw_circle(c + Vector2(r * 0.2, r * 0.12), r * 0.07, dim)
		ci.draw_circle(c + Vector2(0, -r * 0.32), r * 0.05, Color(dim, 0.6))
		return
	# Halo
	ci.draw_circle(c, r * 0.95, Color(col, 0.10))
	match glyph:
		"circle":
			ci.draw_arc(c, r * 0.7, 0.0, TAU, 48, col, w, true)
			ci.draw_arc(c, r * 0.4, 0.0, TAU, 48, col, w * 0.6, true)
		"ring":
			ci.draw_arc(c, r * 0.75, 0.0, TAU, 48, col, w, true)
			ci.draw_circle(c, r * 0.28, col)
		"triangle":
			_poly(ci, _ngon(c, r * 0.8, 3, -PI / 2.0), col, w)
		"diamond":
			_poly(ci, _ngon(c, r * 0.8, 4, -PI / 2.0), col, w)
			ci.draw_line(c + Vector2(0, -r * 0.8), c + Vector2(0, r * 0.8), Color(col, 0.6), w * 0.5, true)
		"square":
			_poly(ci, _ngon(c, r * 0.75, 4, PI / 4.0), col, w)
			_poly(ci, _ngon(c, r * 0.35, 4, PI / 4.0), col, w * 0.6)
		"hexagon":
			_poly(ci, _ngon(c, r * 0.8, 6, 0.0), col, w)
			ci.draw_circle(c + Vector2(-r * 0.22, -r * 0.1), r * 0.09, col)
			ci.draw_circle(c + Vector2(r * 0.22, -r * 0.1), r * 0.09, col)
		"star":
			var pts: PackedVector2Array = PackedVector2Array()
			for i: int in 8:
				var rr: float = r * (0.85 if i % 2 == 0 else 0.35)
				pts.append(c + Vector2.from_angle(TAU * i / 8.0 - PI / 2.0) * rr)
			_poly(ci, pts, col, w)
		"cross":
			ci.draw_line(c + Vector2(-r, -r) * 0.6, c + Vector2(r, r) * 0.6, col, w, true)
			ci.draw_line(c + Vector2(r, -r) * 0.6, c + Vector2(-r, r) * 0.6, col, w, true)
			ci.draw_arc(c, r * 0.3, 0.0, TAU, 32, col, w * 0.6, true)
		"chevron":
			for k: int in 2:
				var y: float = r * (0.15 + 0.35 * k) - r * 0.35
				ci.draw_polyline(PackedVector2Array([c + Vector2(-r * 0.6, y + r * 0.3), c + Vector2(0, y - r * 0.2), c + Vector2(r * 0.6, y + r * 0.3)]), col, w, true)
		"eye":
			var top: PackedVector2Array = PackedVector2Array()
			var bottom: PackedVector2Array = PackedVector2Array()
			for i: int in 17:
				var t: float = float(i) / 16.0
				var x: float = lerpf(-r * 0.85, r * 0.85, t)
				var h: float = sin(t * PI) * r * 0.45
				top.append(c + Vector2(x, -h))
				bottom.append(c + Vector2(x, h))
			ci.draw_polyline(top, col, w, true)
			ci.draw_polyline(bottom, col, w, true)
			ci.draw_circle(c, r * 0.22, col)
		"crown":
			var pts2: PackedVector2Array = PackedVector2Array([
				c + Vector2(-r * 0.7, r * 0.45), c + Vector2(-r * 0.7, -r * 0.35), c + Vector2(-r * 0.35, r * 0.05),
				c + Vector2(0, -r * 0.6), c + Vector2(r * 0.35, r * 0.05), c + Vector2(r * 0.7, -r * 0.35),
				c + Vector2(r * 0.7, r * 0.45)])
			_poly(ci, pts2, col, w)
		"spiral":
			var sp: PackedVector2Array = PackedVector2Array()
			for i: int in 60:
				var t2: float = float(i) / 59.0
				sp.append(c + Vector2.from_angle(t2 * TAU * 2.2) * r * 0.8 * t2)
			ci.draw_polyline(sp, col, w, true)
		"bolt":
			ci.draw_polyline(PackedVector2Array([c + Vector2(r * 0.2, -r * 0.8), c + Vector2(-r * 0.3, r * 0.05),
				c + Vector2(r * 0.25, r * 0.05), c + Vector2(-r * 0.2, r * 0.8)]), col, w * 1.2, true)
		"shard":
			_poly(ci, PackedVector2Array([c + Vector2(0, -r * 0.85), c + Vector2(r * 0.35, -r * 0.1),
				c + Vector2(r * 0.15, r * 0.8), c + Vector2(-r * 0.25, r * 0.6), c + Vector2(-r * 0.4, -r * 0.2)]), col, w)
		"fang":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-r * 0.7, -r * 0.5), c + Vector2(-r * 0.35, r * 0.7),
				c + Vector2(0, -r * 0.2), c + Vector2(r * 0.35, r * 0.7), c + Vector2(r * 0.7, -r * 0.5)]), col, w, true)
		"arc":
			ci.draw_arc(c, r * 0.75, PI * 0.9, PI * 2.1, 32, col, w, true)
			ci.draw_arc(c + Vector2(0, r * 0.25), r * 0.45, PI * 1.1, PI * 1.9, 24, col, w * 0.7, true)
		_:
			ci.draw_circle(c, r * 0.5, col)


static func _ngon(c: Vector2, r: float, n: int, start: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in n:
		pts.append(c + Vector2.from_angle(start + TAU * float(i) / float(n)) * r)
	return pts


static func _poly(ci: CanvasItem, pts: PackedVector2Array, col: Color, w: float) -> void:
	var closed: PackedVector2Array = pts.duplicate()
	closed.append(pts[0])
	ci.draw_polyline(closed, col, w, true)
