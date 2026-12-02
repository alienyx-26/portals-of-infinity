## Medidor de ressonância em anel (pilar da progressão garantida: sempre visível).
class_name ResonanceRing
extends Control

var value: float = 0.0
var capacity: float = 100.0
var charged: bool = false   # próximo giro garantido
var _shown: float = 0.0
var _pulse: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(220, 220)


func set_value(v: float, cap: float, is_charged: bool) -> void:
	value = v
	capacity = cap
	charged = is_charged
	set_process(true)


func _process(delta: float) -> void:
	_shown = move_toward(_shown, value, capacity * delta * 1.5)
	_pulse += delta * 3.0
	queue_redraw()
	if is_equal_approx(_shown, value) and not charged:
		set_process(false)


func _draw() -> void:
	var c: Vector2 = size / 2.0
	var r: float = minf(size.x, size.y) * 0.42
	draw_arc(c, r, 0.0, TAU, 64, AlienyxTheme.DEEP_COSMOS, 14.0, true)
	var frac: float = clampf(_shown / maxf(capacity, 1.0), 0.0, 1.0)
	var col: Color = AlienyxTheme.ANCIENT_LIGHT.lerp(AlienyxTheme.GOLD_LIGHT, frac)
	if charged:
		col = Color(AlienyxTheme.GOLD_LIGHT, 0.75 + 0.25 * sin(_pulse))
		frac = 1.0
	if frac > 0.0:
		draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * frac, 64, col, 14.0, true)
	var font: Font = AlienyxTheme.text_font(650)   # Orbitron desenha o zero cortado (parece Ø)
	var txt: String = "%d%%" % int(round(frac * 100.0))
	var fs: int = 34
	var ts: Vector2 = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
	draw_string(font, c + Vector2(-ts.x / 2.0, ts.y / 3.0), txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs, col)
