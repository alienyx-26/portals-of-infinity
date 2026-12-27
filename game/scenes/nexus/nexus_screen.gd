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
var _result_rewards: VBoxContainer
var _you_got: Label
var _res_before: int = 0
var _res_before_spin: int = 0
var _shown_crystals: int = 0
var _spin_button: Button
var _overlay: PanelContainer
var _backdrop: ColorRect
var _overlay_title: Label
var _overlay_body: RichTextLabel
var _particles: CPUParticles2D
var _pending: NexusSpinResult
var _stopped_count: int = 0
var _flash_rect: ColorRect
var _voice_label: Label


func _ready() -> void:
	machine = GameState.nexus_machine()
	if not GameState.nexus.unlocked_frequencies.is_empty():
		freq_id = GameState.nexus.unlocked_frequencies[0]
	_build()
	_refresh_all()
	EventBus.locale_changed.connect(func(_l: String) -> void: _refresh_all())


# ------------------------------------------------------------------ montagem

func _build() -> void:
	theme = AlienyxTheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = AlienyxTheme.OBSIDIAN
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
			SceneRouter.change_to(GameState.return_scene if GameState.return_scene != "" else BOOT_SCENE))
	back.custom_minimum_size = Vector2(160, 48)
	var title := _label(top, 40)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.text = "NEXUS"
	title.add_theme_font_override("font", AlienyxTheme.title_font(800))
	title.add_theme_color_override("font_color", AlienyxTheme.VIOLET_LIGHT)
	_freq_label = _label(top, 22)
	_freq_label.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)
	_freq_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_freq_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_energy_label = _label(top, 24)
	_energy_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_energy_label.add_theme_color_override("font_color", AlienyxTheme.ANCIENT_LIGHT)
	_crystal_label = _label(top, 24)
	_crystal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_crystal_label.add_theme_color_override("font_color", AlienyxTheme.VIOLET_LIGHT)
	_crystal_label.pivot_offset = Vector2(60, 16)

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
	res_title.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)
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
		lb.custom_minimum_size = Vector2(260, 48)
		lb.add_theme_font_size_override("font_size", 19)
		lb.toggled.connect(_on_lock_toggled.bind(i))
		locks_row.add_child(lb)
		_lock_buttons.append(lb)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(520, 0)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 10)
	center.add_child(right)
	_result_tier = _label(right, 20, HORIZONTAL_ALIGNMENT_LEFT, 520)
	_result_tier.add_theme_font_override("font", AlienyxTheme.title_font(700))
	_result_title = _label(right, 38, HORIZONTAL_ALIGNMENT_LEFT, 520)
	_result_title.add_theme_font_override("font", AlienyxTheme.text_font(650))
	_result_lore = _label(right, 19, HORIZONTAL_ALIGNMENT_LEFT, 520)
	_result_lore.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)
	_you_got = _label(right, 16)
	_you_got.add_theme_font_override("font", AlienyxTheme.title_font(700))
	_you_got.add_theme_color_override("font_color", AlienyxTheme.OLD_GOLD)
	_result_rewards = VBoxContainer.new()
	_result_rewards.add_theme_constant_override("separation", 10)
	right.add_child(_result_rewards)

	# Barra inferior
	_status_label = _label(col, 22, HORIZONTAL_ALIGNMENT_CENTER)
	_status_label.add_theme_color_override("font_color", AlienyxTheme.GOLD_LIGHT)
	# A voz do NEXUS (Santuário nível 1 na Vigília): reage ao que acontece, sem mudar as chances.
	_voice_label = _label(col, 19, HORIZONTAL_ALIGNMENT_CENTER)
	_voice_label.add_theme_color_override("font_color", AlienyxTheme.VIOLET_LIGHT)
	_voice_label.add_theme_font_override("font", AlienyxTheme.text_font(400))
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 20)
	col.add_child(bottom)
	_button(bottom, "NEXUS_CODEX", _show_codex).custom_minimum_size = Vector2(220, 56)
	_spin_button = _button(bottom, "NEXUS_SPIN", _on_spin)
	_spin_button.custom_minimum_size = Vector2(360, 72)
	_spin_button.add_theme_font_size_override("font_size", 30)
	_button(bottom, "NEXUS_RESOURCES", _show_resources).custom_minimum_size = Vector2(220, 56)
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
	_backdrop.color = Color(AlienyxTheme.OBSIDIAN, 0.85)
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.visible = false
	add_child(_backdrop)
	var center_box := CenterContainer.new()
	center_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	center_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.add_child(center_box)
	_overlay = PanelContainer.new()
	_overlay.custom_minimum_size = Vector2(1100, 780)
	center_box.add_child(_overlay)
	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation", 12)
	_overlay.add_child(ov)
	var ov_top := HBoxContainer.new()
	ov.add_child(ov_top)
	_overlay_title = _label(ov_top, 32)
	_overlay_title.add_theme_font_override("font", AlienyxTheme.title_font(700))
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
	_res_before_spin = GameState.nexus.resonance
	_voice_label.text = ""
	_shown_crystals = GameState.wallet.crystals
	var r: NexusSpinResult = machine.spin(freq_id, lock_index)
	if not r.ok:
		_status_label.text = tr("NEXUS_NO_ENERGY") if r.error == "no_energy" else tr("NEXUS_CANNOT_LOCK")
		return
	busy = true
	_pending = r
	_res_before = _res_before_spin
	_stopped_count = 0
	_spin_button.disabled = true
	_status_label.text = tr("NEXUS_GUARANTEED") if r.forced_reason == "resonance" else \
		(tr("NEXUS_LEGENDARY_CHARGE") if r.forced_reason == "legendary_charge" else "")
	_result_title.text = "…"
	_result_tier.text = ""
	_result_lore.text = ""
	_clear_rewards()
	for i: int in _reels.size():
		_reels[i].locked = i == r.lock_index
		_reels[i].spin_to(ContentRegistry.get_def(r.reels[i]) as NexusSymbolDef, SPIN_DURATIONS[i])
	_refresh_hud(true)


func _on_reel_stopped(_index: int) -> void:
	_stopped_count += 1
	if _stopped_count < _reels.size():
		return
	var tier: int = -1
	if _pending.combo_id != "":
		tier = (ContentRegistry.get_def(_pending.combo_id) as NexusComboDef).tier
	if tier >= NexusTypes.Tier.RARE:
		# Suspense curto: as rodas acendem antes da revelação.
		for rv: ReelView in _reels:
			rv.flash(GlyphDrawer.tier_color(tier))
		await get_tree().create_timer(0.45).timeout
	_show_result(_pending)
	busy = false
	_spin_button.disabled = false
	lock_index = -1
	for i: int in _lock_buttons.size():
		_lock_buttons[i].set_pressed_no_signal(false)
		_reels[i].locked = false
	SaveService.save_campaign(SaveService.AUTOSAVE_SLOT)
	SaveService.save_profile()
	_refresh_hud(true)
	_animate_crystals()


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
	_clear_rewards()
	var freq: NexusFrequencyDef = machine.frequency(freq_id)
	if r.combo_id == "":
		_result_title.text = tr("NEXUS_NOTHING")
		_result_tier.text = ""
		_result_lore.text = tr("NEXUS_NOTHING_LORE")
		var cap: float = maxf(float(GameState.nexus_rules.resonance_capacity), 1.0)
		var now_pct: int = int(round(GameState.nexus.resonance / cap * 100.0))
		var gain: int = maxi(0, now_pct - int(round(_res_before / cap * 100.0)))
		if machine.next_forced_reason() == "resonance":
			_add_row(tr("NEXUS_RES_FULL"), "", AlienyxTheme.GOLD_LIGHT)
		else:
			_add_row(tr("NEXUS_RES_GAIN") % gain, tr("NEXUS_RES_HINT") % now_pct, AlienyxTheme.ANCIENT_LIGHT)
	else:
		var combo: NexusComboDef = ContentRegistry.get_def(r.combo_id) as NexusComboDef
		var tcol: Color = GlyphDrawer.tier_color(combo.tier)
		_result_title.text = tr(combo.name_key)
		_result_title.add_theme_color_override("font_color", tcol if combo.tier >= NexusTypes.Tier.RARE else AlienyxTheme.ANCIENT_LIGHT)
		_result_tier.text = tr("NEXUS_TIER_" + NexusTypes.tier_name(combo.tier).to_upper()).to_upper()
		_result_tier.add_theme_color_override("font_color", tcol)
		_result_lore.text = tr(combo.lore_key)
		_you_got.text = tr("NEXUS_YOU_GOT")
		_you_got.visible = true
		for reward: Dictionary in r.rewards:
			var d: Dictionary = NexusRewardText.describe(reward, GameState.wallet)
			_add_row(d.title, d.hint, d.color)
		for rv: ReelView in _reels:
			rv.flash(tcol)
		_celebrate(combo.tier)
	if r.first_in_codex and freq != null:
		_add_row(tr("NEXUS_NEW_DISCOVERY"), tr("NEXUS_CODEX_PROGRESS") % [machine.discovered_count(freq), freq.combos.size()], AlienyxTheme.GOLD_LIGHT)
	for m: Dictionary in r.milestones_reached:
		_add_row(tr("NEXUS_MILESTONE"), tr("NEXUS_MILESTONE_HINT") % int(m.get("required", 0)), AlienyxTheme.GOLD_LIGHT)
		for reward: Dictionary in m.get("rewards", []):
			var d: Dictionary = NexusRewardText.describe(reward, GameState.wallet)
			_add_row(d.title, d.hint, d.color)
	if r.lock_refunded:
		_add_row(tr("NEXUS_LOCK_REFUNDED"), "", AlienyxTheme.TEXT_DIM)
	_reveal_rows()
	_voice_label.text = voice_line(r)


## Fala do NEXUS para um resultado (vazia se o Santuário ainda não foi restaurado).
func voice_line(r: NexusSpinResult) -> String:
	if not CampService.nexus_speaks(GameState.camp):
		return ""
	var pool: String = "NOTHING"
	if r.combo_id != "":
		var tier: int = (ContentRegistry.get_def(r.combo_id) as NexusComboDef).tier
		pool = "LEGENDARY" if tier == NexusTypes.Tier.LEGENDARY else ("RARE" if tier == NexusTypes.Tier.RARE else "COMMON")
	if r.first_in_codex:
		pool = "NEW"
	var n: int = 3
	var idx: int = 1 + (GameState.nexus.spins % n)
	return "“%s”" % tr("NEXUS_VOICE_%s_%d" % [pool, idx])


func _clear_rewards() -> void:
	_you_got.visible = false
	_result_title.remove_theme_color_override("font_color")
	for c: Node in _result_rewards.get_children():
		c.queue_free()


## Uma linha de recompensa: barra colorida + "o que ganhou" + "o que isso faz".
func _add_row(title: String, hint: String, col: Color) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.modulate.a = 0.0
	var bar := ColorRect.new()
	bar.color = col
	bar.custom_minimum_size = Vector2(5, 0)
	row.add_child(bar)
	var txt := VBoxContainer.new()
	txt.add_theme_constant_override("separation", 2)
	row.add_child(txt)
	var t := _label(txt, 24, HORIZONTAL_ALIGNMENT_LEFT, 480)
	t.text = title
	t.add_theme_font_override("font", AlienyxTheme.text_font(650))
	t.add_theme_color_override("font_color", col)
	if hint != "":
		var h := _label(txt, 17, HORIZONTAL_ALIGNMENT_LEFT, 480)
		h.text = hint
		h.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)
	_result_rewards.add_child(row)


func _reveal_rows() -> void:
	var delay: float = 0.0
	for row: Node in _result_rewards.get_children():
		var tw: Tween = create_tween()
		tw.tween_interval(delay)
		tw.tween_property(row, "modulate:a", 1.0, 0.25)
		delay += 0.14


func _celebrate(tier: int) -> void:
	_particles.position = size / 2.0
	_particles.color = GlyphDrawer.tier_color(tier)
	_particles.amount = 40 + 50 * tier
	_particles.restart()
	if tier >= NexusTypes.Tier.RARE:
		var c: Color = GlyphDrawer.tier_color(tier)
		_flash_rect.color = Color(c, 0.3 if tier == NexusTypes.Tier.LEGENDARY else 0.16)
		create_tween().tween_property(_flash_rect, "color:a", 0.0, 0.8)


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


func _refresh_hud(keep_crystals: bool = false) -> void:
	_energy_label.text = "%s: %d" % [tr("NEXUS_ENERGY"), GameState.wallet.energy]
	if not keep_crystals:
		_shown_crystals = GameState.wallet.crystals
	_set_crystal_text(_shown_crystals)
	_ring.set_value(GameState.nexus.resonance, GameState.nexus_rules.resonance_capacity, machine.next_forced_reason() != "")
	for i: int in _lock_buttons.size():
		_lock_buttons[i].text = tr("NEXUS_LOCKED") if i == lock_index else tr("NEXUS_LOCK_COST")
		_lock_buttons[i].disabled = busy or (not machine.can_lock(freq_id) and i != lock_index)


func _set_crystal_text(v: int) -> void:
	_crystal_label.text = "%s: %d" % [tr("NEXUS_CRYSTALS"), v]


## Os cristais ganhos "entram" no contador, para o jogador ver para onde foram.
func _animate_crystals() -> void:
	var target: int = GameState.wallet.crystals
	if target == _shown_crystals:
		return
	var from: int = _shown_crystals
	_shown_crystals = target
	var tw: Tween = create_tween()
	tw.tween_method(func(v: float) -> void: _set_crystal_text(int(round(v))), float(from), float(target), 0.6)
	if target < from:
		return
	var pulse: Tween = create_tween()
	pulse.tween_property(_crystal_label, "scale", Vector2(1.25, 1.25), 0.15)
	pulse.tween_property(_crystal_label, "scale", Vector2.ONE, 0.3)


func _show_resources() -> void:
	var w: Wallet = GameState.wallet
	var t: PackedStringArray = PackedStringArray()
	t.append(tr("NEXUS_RESOURCES_EXPLAIN"))
	t.append("")
	t.append("[b]%s[/b]  %d" % [tr("NEXUS_ENERGY"), w.energy])
	t.append("[b]%s[/b]  %d" % [tr("NEXUS_CRYSTALS"), w.crystals])
	var other: int = 0
	var bonds: int = 0
	var tactical: int = 0
	for key: String in w.resources.keys():
		var n: int = int(w.resources[key])
		if key.begins_with("bond:"):
			bonds += n
		elif key.begins_with("tactical:"):
			tactical += n
		else:
			var id: String = key.trim_prefix("item:")
			t.append("[b]%s[/b]  %d" % [tr("RES_" + id.to_upper()), n])
			other += 1
	var worlds: int = 0
	for f: String in GameState.campaign.flags.keys():
		if f.begins_with("coordinates:"):
			worlds += 1
	if worlds > 0:
		t.append("[b]%s[/b]  %d" % [tr("NEXUS_RES_WORLDS"), worlds])
	if bonds > 0:
		t.append("[b]%s[/b]  %d" % [tr("NEXUS_RES_BONDS"), bonds])
	if tactical > 0:
		t.append("[b]%s[/b]  %d" % [tr("NEXUS_RES_TACTICAL"), tactical])
	if other + worlds + bonds + tactical == 0:
		t.append("")
		t.append("[i]%s[/i]" % tr("NEXUS_RESOURCES_EMPTY"))
	_open_overlay(tr("NEXUS_RESOURCES"), "\n".join(t))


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
			if CampService.codex_shows_silhouettes(GameState.camp):
				t.append("    [color=#%s]%s %s[/color]" % [AlienyxTheme.VIOLET_LIGHT.to_html(false), tr("NEXUS_SILHOUETTE"), silhouette(c)])
	_open_overlay(tr("NEXUS_CODEX"), "\n".join(t))


## Silhueta de uma combinação ainda não descoberta (Santuário nível 2): mostra a FORMA do padrão,
## não os símbolos. Ex.: "[mesma categoria] [qualquer] [mesma categoria]".
func silhouette(c: NexusComboDef) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for p: String in c.pattern:
		if p == "any":
			parts.append("[%s]" % tr("NEXUS_SIL_ANY"))
		elif p.begins_with("$"):
			parts.append("[%s]" % tr("NEXUS_SIL_SAME"))
		elif p.begins_with("cat:"):
			parts.append("[%s]" % tr("NEXUS_CAT_" + p.substr(4).to_upper()))
		else:
			parts.append("[%s]" % tr("NEXUS_SIL_EXACT"))
	return " ".join(parts)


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
	b.add_theme_font_size_override("font_size", 21)
	b.pressed.connect(on_pressed)
	parent.add_child(b)
	return b
