## Tela do NEXUS (protótipo da Fase 2). Só apresenta: todas as regras estão em NexusMachine.
extends Control

const BOOT_SCENE: String = "res://game/scenes/boot/boot.tscn"
const SPIN_DURATIONS: Array[float] = [0.9, 1.25, 1.6]

var machine: NexusMachine
var freq_id: String = ""
var lock_index: int = -1
var busy: bool = false

var _reels: Array[ReelView] = []
var _lock_buttons: Array[Button] = []
var _ring: ResonanceRing
var _energy_label: Label
var _crystal_label: Label
var _freq_label: Label
var _status_label: Label
var _result_title: Label
var _result_tier: Label
var _result_lore: Label
var _result_rewards: Label
var _spin_button: Button
var _overlay: PanelContainer
var _backdrop: ColorRect
var _overlay_title: Label
var _overlay_body: RichTextLabel
var _particles: CPUParticles2D
var _pending: NexusSpinResult
var _stopped_count: int = 0
var _flash_rect: ColorRect


func _ready() -> void:
	machine = GameState.nexus_machine()
	if not GameState.nexus.unlocked_frequencies.is_empty():
		freq_id = GameState.nexus.unlocked_frequencies[0]
	_build()
	_refresh_all()
	EventBus.locale_changed.connect(func(_l: String) -> void: _refresh_all())


# ------------------------------------------------------------------ montagem

func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 18)
	add_child(root)
	var margin := MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 22)
	margin.add_child(col)

	# Barra superior
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 24)
	col.add_child(top)
	var back := _button(top, "MENU_BACK", func() -> void:
		if not busy:
			SceneRouter.change_to(BOOT_SCENE))
	back.custom_minimum_size = Vector2(160, 48)
	var title := _label(top, 40)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.text = "NEXUS"
	title.modulate = Color(0.75, 0.6, 1.0)
	_freq_label = _label(top, 22)
	_freq_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_freq_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_energy_label = _label(top, 24)
	_energy_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_energy_label.modulate = Color(0.4, 0.9, 1.0)
	_crystal_label = _label(top, 24)
	_crystal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_crystal_label.modulate = Color(0.8, 0.55, 1.0)

	# Centro: ressonância | rolos | resultado
	var center := HBoxContainer.new()
	center.add_theme_constant_override("separation", 40)
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(center)

	var left := VBoxContainer.new()
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(left)
	var res_title := _label(left, 20, HORIZONTAL_ALIGNMENT_CENTER)
	res_title.set_meta("tr_key", "NEXUS_RESONANCE")
	_ring = ResonanceRing.new()
	left.add_child(_ring)

	var reels_box := VBoxContainer.new()
	reels_box.alignment = BoxContainer.ALIGNMENT_CENTER
	reels_box.add_theme_constant_override("separation", 12)
	center.add_child(reels_box)
	var reels_row := HBoxContainer.new()
	reels_row.add_theme_constant_override("separation", 16)
	reels_box.add_child(reels_row)
	var locks_row := HBoxContainer.new()
	locks_row.add_theme_constant_override("separation", 16)
	reels_box.add_child(locks_row)
	var pool: Array[NexusSymbolDef] = []
	for d: ContentDef in ContentRegistry.list("nexus_symbol"):
		pool.append(d as NexusSymbolDef)
	for i: int in NexusTypes.REEL_COUNT:
		var rv := ReelView.new()
		rv.index = i
		rv.symbols_pool = pool
		rv.is_deciphered = func(s: NexusSymbolDef) -> bool: return GameState.nexus.is_deciphered(s)
		rv.stopped.connect(_on_reel_stopped)
		reels_row.add_child(rv)
		_reels.append(rv)
		var lb := Button.new()
		lb.toggle_mode = true
		lb.custom_minimum_size = Vector2(230, 44)
		lb.toggled.connect(_on_lock_toggled.bind(i))
		locks_row.add_child(lb)
		_lock_buttons.append(lb)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(460, 0)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 10)
	center.add_child(right)
	_result_tier = _label(right, 20, HORIZONTAL_ALIGNMENT_LEFT, 460)
	_result_title = _label(right, 34, HORIZONTAL_ALIGNMENT_LEFT, 460)
	_result_lore = _label(right, 18, HORIZONTAL_ALIGNMENT_LEFT, 460)
	_result_lore.modulate = Color(0.75, 0.75, 0.85)
	_result_rewards = _label(right, 20, HORIZONTAL_ALIGNMENT_LEFT, 460)
	_result_rewards.modulate = Color(1.0, 0.9, 0.6)

	# Barra inferior
	_status_label = _label(col, 22, HORIZONTAL_ALIGNMENT_CENTER)
	_status_label.modulate = Color(1.0, 0.85, 0.45)
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 20)
	col.add_child(bottom)
	_button(bottom, "NEXUS_CODEX", _show_codex).custom_minimum_size = Vector2(220, 56)
	_spin_button = _button(bottom, "NEXUS_SPIN", _on_spin)
	_spin_button.custom_minimum_size = Vector2(360, 72)
	_spin_button.add_theme_font_size_override("font_size", 30)
	_button(bottom, "NEXUS_ODDS", _show_odds).custom_minimum_size = Vector2(260, 56)
	if OS.is_debug_build():
		_button(bottom, "NEXUS_DEV_ENERGY", func() -> void:
			GameState.wallet.energy += 10
			_refresh_hud()).custom_minimum_size = Vector2(220, 56)

	# Efeitos
	_particles = CPUParticles2D.new()
	_particles.emitting = false
	_particles.one_shot = true
	_particles.amount = 90
	_particles.lifetime = 1.2
	_particles.explosiveness = 0.95
	_particles.spread = 180.0
	_particles.initial_velocity_min = 220.0
	_particles.initial_velocity_max = 520.0
	_particles.gravity = Vector2(0, 260)
	_particles.scale_amount_min = 3.0
	_particles.scale_amount_max = 7.0
	add_child(_particles)
	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color(1, 1, 1, 0)
	add_child(_flash_rect)

	# Painel sobreposto (Códice / Leituras): fundo escurecido + painel opaco
	_backdrop = ColorRect.new()
	_backdrop.color = Color(0, 0, 0, 0.7)
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.visible = false
	add_child(_backdrop)
	var center_box := CenterContainer.new()
	center_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	center_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.add_child(center_box)
	_overlay = PanelContainer.new()
	_overlay.custom_minimum_size = Vector2(1100, 780)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.06, 0.14)
	style.border_color = Color(0.45, 0.4, 0.85)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(28)
	_overlay.add_theme_stylebox_override("panel", style)
	center_box.add_child(_overlay)
	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation", 12)
	_overlay.add_child(ov)
	var ov_top := HBoxContainer.new()
	ov.add_child(ov_top)
	_overlay_title = _label(ov_top, 32)
	_overlay_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(ov_top, "MENU_BACK", func() -> void: _backdrop.visible = false).custom_minimum_size = Vector2(160, 48)
	_overlay_body = RichTextLabel.new()
	_overlay_body.bbcode_enabled = true
	_overlay_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_overlay_body.add_theme_font_size_override("normal_font_size", 20)
	_overlay_body.add_theme_font_size_override("bold_font_size", 22)
	ov.add_child(_overlay_body)


# ------------------------------------------------------------------ ações

func _on_spin() -> void:
	if busy or freq_id == "":
		return
	var r: NexusSpinResult = machine.spin(freq_id, lock_index)
	if not r.ok:
		_status_label.text = tr("NEXUS_NO_ENERGY") if r.error == "no_energy" else tr("NEXUS_CANNOT_LOCK")
		return
	busy = true
	_pending = r
	_stopped_count = 0
	_spin_button.disabled = true
	_status_label.text = tr("NEXUS_GUARANTEED") if r.forced_reason == "resonance" else \
		(tr("NEXUS_LEGENDARY_CHARGE") if r.forced_reason == "legendary_charge" else "")
	_result_title.text = "…"
	_result_tier.text = ""
	_result_lore.text = ""
	_result_rewards.text = ""
	for i: int in _reels.size():
		_reels[i].locked = i == r.lock_index
		_reels[i].spin_to(ContentRegistry.get_def(r.reels[i]) as NexusSymbolDef, SPIN_DURATIONS[i])
	_refresh_hud()


func _on_reel_stopped(_index: int) -> void:
	_stopped_count += 1
	if _stopped_count < _reels.size():
		return
	_show_result(_pending)
	busy = false
	_spin_button.disabled = false
	lock_index = -1
	for i: int in _lock_buttons.size():
		_lock_buttons[i].set_pressed_no_signal(false)
		_reels[i].locked = false
	SaveService.save_campaign(SaveService.AUTOSAVE_SLOT)
	SaveService.save_profile()
	_refresh_hud()


func _on_lock_toggled(pressed: bool, index: int) -> void:
	if busy:
		_lock_buttons[index].set_pressed_no_signal(lock_index == index)
		return
	if pressed and not machine.can_lock(freq_id):
		_lock_buttons[index].set_pressed_no_signal(false)
		_status_label.text = tr("NEXUS_CANNOT_LOCK")
		return
	lock_index = index if pressed else -1
	for i: int in _lock_buttons.size():
		_lock_buttons[i].set_pressed_no_signal(i == lock_index)
		_reels[i].locked = i == lock_index
		_reels[i].queue_redraw()
	_refresh_hud()


# ------------------------------------------------------------------ exibição

func _show_result(r: NexusSpinResult) -> void:
	var lines: PackedStringArray = PackedStringArray()
	if r.combo_id == "":
		_result_title.text = tr("NEXUS_NOTHING")
		_result_tier.text = ""
		_result_lore.text = tr("NEXUS_NOTHING_LORE")
	else:
		var combo: NexusComboDef = ContentRegistry.get_def(r.combo_id) as NexusComboDef
		_result_title.text = tr(combo.name_key)
		_result_tier.text = tr("NEXUS_TIER_" + NexusTypes.tier_name(combo.tier).to_upper())
		_result_tier.modulate = GlyphDrawer.tier_color(combo.tier)
		_result_lore.text = tr(combo.lore_key)
		for reward: Dictionary in r.rewards:
			lines.append("• " + reward_text(reward))
		for i: int in _reels.size():
			_reels[i].flash()
		_celebrate(combo.tier)
	if r.first_in_codex:
		lines.append("★ " + tr("NEXUS_NEW_DISCOVERY"))
	for m: Dictionary in r.milestones_reached:
		lines.append("✦ " + tr("NEXUS_MILESTONE"))
		for reward: Dictionary in m.get("rewards", []):
			lines.append("   • " + reward_text(reward))
	if r.lock_refunded:
		lines.append(tr("NEXUS_LOCK_REFUNDED"))
	_result_rewards.text = "\n".join(lines)


func _celebrate(tier: int) -> void:
	_particles.position = size / 2.0
	_particles.color = GlyphDrawer.tier_color(tier)
	_particles.amount = 40 + 50 * tier
	_particles.restart()
	if tier >= NexusTypes.Tier.RARE:
		var c: Color = GlyphDrawer.tier_color(tier)
		_flash_rect.color = Color(c, 0.35 if tier == NexusTypes.Tier.LEGENDARY else 0.2)
		create_tween().tween_property(_flash_rect, "color:a", 0.0, 0.8)


func reward_text(reward: Dictionary) -> String:
	var type: String = str(reward.get("type", ""))
	var target: String = str(reward.get("target", ""))
	var amount: int = int(reward.get("amount", 1))
	match type:
		"resource", "item":
			return tr("REWARD_RESOURCE") % [tr("RES_" + target.to_upper()), amount]
		"crystal":
			return tr("REWARD_CRYSTAL") % amount
		"coordinates":
			return tr("REWARD_COORDINATES")
		"event":
			return tr("REWARD_EVENT")
		"bond":
			return tr("REWARD_BOND")
		"tactical_resonance":
			return tr("REWARD_TACTICAL")
		"decipher":
			var s: NexusSymbolDef = ContentRegistry.get_def(target) as NexusSymbolDef
			return tr("REWARD_DECIPHER") % (tr(s.name_key) if s != null else target)
		"legendary_charge":
			return tr("REWARD_LEGENDARY_CHARGE")
	return type


func _refresh_all() -> void:
	for n: Node in find_children("*", "Label", true, false):
		if n.has_meta("tr_key"):
			(n as Label).text = tr(str(n.get_meta("tr_key")))
	for b: Node in find_children("*", "Button", true, false):
		if b.has_meta("tr_key"):
			(b as Button).text = tr(str(b.get_meta("tr_key")))
	var freq: NexusFrequencyDef = machine.frequency(freq_id)
	_freq_label.text = "%s: %s" % [tr("NEXUS_FREQUENCY"), tr(freq.name_key) if freq else "-"]
	var last: PackedStringArray = GameState.nexus.last_reels.get(freq_id, PackedStringArray())
	for i: int in _reels.size():
		var sid: String = last[i] if i < last.size() else ""
		var sym: NexusSymbolDef = ContentRegistry.get_def(sid) as NexusSymbolDef if sid != "" else null
		if sym == null and not _reels[i].symbols_pool.is_empty():
			sym = _reels[i].symbols_pool[i * 3 % _reels[i].symbols_pool.size()]
		_reels[i].set_symbol(sym)
	if _result_title.text == "":
		_result_lore.text = tr(freq.lore_key) if freq else ""
	_refresh_hud()


func _refresh_hud() -> void:
	_energy_label.text = "%s: %d" % [tr("NEXUS_ENERGY"), GameState.wallet.energy]
	_crystal_label.text = "%s: %d" % [tr("NEXUS_CRYSTALS"), GameState.wallet.crystals]
	_ring.set_value(GameState.nexus.resonance, GameState.nexus_rules.resonance_capacity, machine.next_forced_reason() != "")
	for i: int in _lock_buttons.size():
		_lock_buttons[i].text = tr("NEXUS_LOCKED") if i == lock_index else "%s (1 ◆)" % tr("NEXUS_LOCK")
		_lock_buttons[i].disabled = busy or (not machine.can_lock(freq_id) and i != lock_index)


func _show_codex() -> void:
	var freq: NexusFrequencyDef = machine.frequency(freq_id)
	var t: PackedStringArray = PackedStringArray()
	var discovered: int = 0
	for cid: String in freq.combos:
		if GameState.profile.codex_entries.has(cid):
			discovered += 1
	t.append(tr("NEXUS_DISCOVERED_COUNT") % [discovered, freq.combos.size()])
	t.append("")
	for c: NexusComboDef in NexusOdds.sorted_combos(freq, ContentRegistry.catalog):
		var tier_col: String = GlyphDrawer.tier_color(c.tier).to_html(false)
		var tier_txt: String = tr("NEXUS_TIER_" + NexusTypes.tier_name(c.tier).to_upper())
		if GameState.profile.codex_entries.has(c.full_id()):
			t.append("[color=#%s][b]%s[/b] — %s[/color]" % [tier_col, tr(c.name_key), tier_txt])
			t.append("    [i]%s[/i]" % tr(c.lore_key))
		else:
			t.append("[color=#%s][b]%s[/b] — %s[/color]" % [tier_col, tr("NEXUS_UNKNOWN"), tier_txt])
			t.append("    [i]%s[/i]" % (tr(c.hint_key) if c.hint_key != "" else tr("NEXUS_NOT_DISCOVERED")))
	_open_overlay(tr("NEXUS_CODEX"), "\n".join(t))


func _show_odds() -> void:
	var freq: NexusFrequencyDef = machine.frequency(freq_id)
	var odds: Dictionary = machine.odds(freq_id)
	var t: PackedStringArray = PackedStringArray()
	t.append(tr("NEXUS_ODDS_EXPLAIN"))
	t.append("")
	for c: NexusComboDef in NexusOdds.sorted_combos(freq, ContentRegistry.catalog):
		var known: bool = GameState.profile.codex_entries.has(c.full_id())
		var tier_col: String = GlyphDrawer.tier_color(c.tier).to_html(false)
		t.append("[color=#%s]%s[/color]  %s  —  [b]%s[/b]" % [tier_col,
			tr("NEXUS_TIER_" + NexusTypes.tier_name(c.tier).to_upper()),
			tr(c.name_key) if known else tr("NEXUS_UNKNOWN"), _pct(float(odds.get(c.full_id(), 0.0)))])
	t.append("%s  —  [b]%s[/b]" % [tr("NEXUS_NOTHING"), _pct(float(odds.get("", 0.0)))])
	_open_overlay(tr("NEXUS_ODDS"), "\n".join(t))


func _open_overlay(title: String, body: String) -> void:
	_overlay_title.text = title
	_overlay_body.text = body
	_backdrop.visible = true


# ------------------------------------------------------------------ utilidades

## Porcentagem no formato do idioma (vírgula em pt-BR).
func _pct(p: float) -> String:
	var txt: String = "%.2f%%" % (p * 100.0)
	return txt.replace(".", ",") if TranslationServer.get_locale().begins_with("pt") else txt


func _label(parent: Control, size_px: int, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wrap_width: float = 0.0) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size_px)
	l.horizontal_alignment = align
	if wrap_width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(wrap_width, 0)
	parent.add_child(l)
	return l


func _button(parent: Control, key: String, on_pressed: Callable) -> Button:
	var b := Button.new()
	b.set_meta("tr_key", key)
	b.text = tr(key)
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(on_pressed)
	parent.add_child(b)
	return b
