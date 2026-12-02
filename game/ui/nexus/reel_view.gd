## Um rolo do NEXUS: mostra o símbolo atual e anima o giro com parada desacelerada.
class_name ReelView
extends Control

signal stopped(index: int)

var index: int = 0
var symbols_pool: Array[NexusSymbolDef] = []
var is_deciphered: Callable = func(_s: NexusSymbolDef) -> bool: return true
var locked: bool = false

var _current: NexusSymbolDef
var _strip: Array[NexusSymbolDef] = []   # símbolos visíveis durante o giro
var _offset: float = 0.0
var _speed: float = 0.0
var _spinning: bool = false
var _stop_at: float = 0.0
var _elapsed: float = 0.0
var _target: NexusSymbolDef
var _flash: float = 0.0
var _flash_col: Color = Color.WHITE
var glow: Color = Color(0, 0, 0, 0)   # borda acesa enquanto o resultado está na tela


func _ready() -> void:
	clip_contents = true
	custom_minimum_size = Vector2(260, 340)


func set_symbol(sym: NexusSymbolDef) -> void:
	_current = sym
	queue_redraw()


func spin_to(target: NexusSymbolDef, duration: float) -> void:
	_target = target
	if locked:
		_current = target
		queue_redraw()
		stopped.emit.call_deferred(index)
		return
	glow = Color(0, 0, 0, 0)
	_spinning = true
	_elapsed = 0.0
	_stop_at = duration
	_speed = 2400.0
	_strip = [_random(), _random(), _random()]
	set_process(true)


func flash(col: Color = Color.WHITE) -> void:
	_flash_col = col
	glow = col
	_flash = 1.0
	set_process(true)


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 1.6)
		queue_redraw()
	if not _spinning:
		if _flash <= 0.0:
			set_process(false)
		return
	_elapsed += delta
	var t: float = clampf(_elapsed / _stop_at, 0.0, 1.0)
	_speed = lerpf(2400.0, 500.0, ease(t, 0.6))
	_offset += _speed * delta
	var cell: float = size.y / 2.0
	while _offset >= cell:
		_offset -= cell
		_strip.pop_back()
		_strip.push_front(_target if _elapsed >= _stop_at else _random())
	if _elapsed >= _stop_at and _strip[1] == _target:
		_spinning = false
		_offset = 0.0
		_current = _target
		var tw: Tween = create_tween()
		tw.tween_method(func(v: float) -> void:
			_offset = v
			queue_redraw(), -28.0, 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		stopped.emit(index)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), AlienyxTheme.PANEL)
	var border: Color = AlienyxTheme.OLD_GOLD if locked else Color(AlienyxTheme.MYSTIC_VIOLET, 0.55)
	var border_w: float = 2.0
	if glow.a > 0.0 and not locked:
		border = glow
		border_w = 3.0
	if _flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(_flash_col, 0.22 * _flash))
	var cell: float = size.y / 2.0
	var r: float = minf(size.x, cell) * 0.38
	if _spinning:
		for i: int in _strip.size():
			var y: float = (i - 0.5) * cell + _offset
			_draw_sym(_strip[i], Vector2(size.x / 2.0, y), r, 0.55)
	elif _current != null:
		_draw_sym(_current, Vector2(size.x / 2.0, size.y / 2.0 + _offset), r * 1.15, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), border, false, border_w)
	# Sombra no topo e na base para dar profundidade
	for k: int in 12:
		var a: float = 0.5 * (1.0 - k / 12.0)
		draw_rect(Rect2(0, k * 3, size.x, 3), Color(AlienyxTheme.OBSIDIAN, a))
		draw_rect(Rect2(0, size.y - (k + 1) * 3, size.x, 3), Color(AlienyxTheme.OBSIDIAN, a))


func _draw_sym(sym: NexusSymbolDef, center: Vector2, r: float, alpha: float) -> void:
	if sym == null:
		return
	var col: Color = GlyphDrawer.color_for(sym)
	col.a = alpha
	GlyphDrawer.draw(self, sym.glyph, center, r, col, is_deciphered.call(sym))


func _random() -> NexusSymbolDef:
	return symbols_pool[randi() % symbols_pool.size()] if not symbols_pool.is_empty() else null
