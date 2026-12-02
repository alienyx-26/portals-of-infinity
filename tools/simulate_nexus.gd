## Simulação do NEXUS (docs/12, seção 7). Uso:
##   godot --headless --path . -s res://tools/simulate_nexus.gd -- --spins=100000 --campaigns=300 --out=docs/perf/nexus-sim-primordial.md
## Sai com código 1 se alguma garantia for violada.
extends SceneTree

const FREQ: String = "base:nexus.freq.primordial"

var spins_total: int = 100000
var campaigns: int = 300
var campaign_len: int = 300
var out_path: String = ""


func _init() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--spins="): spins_total = int(a.get_slice("=", 1))
		elif a.begins_with("--campaigns="): campaigns = int(a.get_slice("=", 1))
		elif a.begins_with("--out="): out_path = a.get_slice("=", 1)
	var catalog := ContentCatalog.new()
	ContentLoader.load_into(catalog, "res://game/content")
	var rules: NexusRules = load("res://game/config/nexus_rules.tres")
	var t0: int = Time.get_ticks_msec()
	var failures: PackedStringArray = PackedStringArray()

	# ---------- Parte 1: 100 mil giros contínuos
	var m := _new_machine(catalog, rules, 20261202, spins_total + 10)
	var odds: Dictionary = m.odds(FREQ)
	var natural_counts: Dictionary = {}
	var natural_n: int = 0
	var forced_n: int = 0
	var tier_counts: Array[int] = [0, 0, 0, 0, 0]  # nada, comum, incomum, raro, lendário
	var streak: int = 0
	var worst_streak: int = 0
	var first_legendary: int = -1
	for i: int in spins_total:
		var r: NexusSpinResult = m.spin(FREQ)
		tier_counts[r.tier + 1] += 1
		if r.forced:
			forced_n += 1
		else:
			natural_n += 1
			natural_counts[r.combo_id] = int(natural_counts.get(r.combo_id, 0)) + 1
		if r.tier >= NexusTypes.Tier.RARE:
			streak = 0
		else:
			streak += 1
			worst_streak = maxi(worst_streak, streak)
		if r.tier == NexusTypes.Tier.LEGENDARY and first_legendary < 0:
			first_legendary = i + 1

	var limit: int = rules.max_spins_without_guarantee() - 1
	if worst_streak > limit:
		failures.append("sequência sem Raro = %d (> %d)" % [worst_streak, limit])
	for t: int in range(1, 5):
		if tier_counts[t] == 0:
			failures.append("nível %s nunca saiu" % NexusTypes.tier_name(t - 1))

	# Natural x calculado (z-score por combinação, usando giros naturais).
	# Atenção: giros naturais acontecem com ressonância baixa, então a amostra é condicionada;
	# a comparação continua válida porque a ressonância não altera os pesos, só força giros.
	var rows: Array[String] = []
	var max_z: float = 0.0
	var keys: Array = odds.keys()
	keys.sort()
	for k: String in keys:
		var p: float = float(odds[k])
		var observed: float = float(natural_counts.get(k, 0)) / float(maxi(natural_n, 1))
		var sigma: float = sqrt(maxf(p * (1.0 - p) / float(maxi(natural_n, 1)), 1e-12))
		var z: float = absf(observed - p) / sigma
		max_z = maxf(max_z, z)
		var name: String = k.get_slice(".", 2) if k != "" else "(nenhuma)"
		rows.append("| %s | %.3f%% | %.3f%% | %.2f |" % [name, p * 100.0, observed * 100.0, z])
	if max_z > 5.0:
		failures.append("frequência observada diverge do cálculo (z máx = %.2f)" % max_z)

	# ---------- Parte 2: campanhas curtas (progressão)
	var to_milestone: Array[int] = []
	var to_legendary: Array[int] = []
	for c: int in campaigns:
		var cm := _new_machine(catalog, rules, 1000 + c, campaign_len + 10)
		var got_ms: int = -1
		var got_leg: int = -1
		for i: int in campaign_len:
			var r: NexusSpinResult = cm.spin(FREQ)
			if got_ms < 0 and cm.state.claimed_milestones.has(FREQ + "#8"):
				got_ms = i + 1
			if got_leg < 0 and r.tier == NexusTypes.Tier.LEGENDARY:
				got_leg = i + 1
		to_milestone.append(got_ms if got_ms > 0 else campaign_len + 1)
		to_legendary.append(got_leg if got_leg > 0 else campaign_len + 1)
	var legendary_unreached: int = to_legendary.count(campaign_len + 1)
	if legendary_unreached > 0:
		failures.append("%d campanha(s) sem lendária em %d giros" % [legendary_unreached, campaign_len])

	var elapsed: float = float(Time.get_ticks_msec() - t0) / 1000.0
	var report: String = _report(spins_total, natural_n, forced_n, tier_counts, worst_streak, limit,
		first_legendary, rows, max_z, to_milestone, to_legendary, failures, elapsed)
	print(report)
	if out_path != "":
		var f := FileAccess.open(ProjectSettings.globalize_path("res://" + out_path) if not out_path.begins_with("/") else out_path, FileAccess.WRITE)
		if f:
			f.store_string(report)
			f.close()
	quit(0 if failures.is_empty() else 1)


func _new_machine(catalog: ContentCatalog, rules: NexusRules, seed_value: int, energy: int) -> NexusMachine:
	var st := NexusState.new()
	st.start(seed_value, FREQ)
	var w := Wallet.new()
	w.energy = energy
	return NexusMachine.new(catalog, rules, st, w, CampaignState.new(), ProfileData.new())


func _stats(values: Array[int]) -> String:
	var s: Array[int] = values.duplicate()
	s.sort()
	var total: int = 0
	for v: int in s:
		total += v
	return "média %.1f · mediana %d · 90%% até %d · pior %d" % [
		float(total) / s.size(), s[s.size() / 2], s[int(s.size() * 0.9)], s[s.size() - 1]]


func _report(n: int, natural_n: int, forced_n: int, tiers: Array[int], worst: int, limit: int,
		first_leg: int, rows: Array[String], max_z: float, to_ms: Array[int], to_leg: Array[int],
		failures: PackedStringArray, elapsed: float) -> String:
	var t: PackedStringArray = PackedStringArray()
	t.append("# Simulação do NEXUS — Frequência Primordial")
	t.append("")
	t.append("Gerado por `tools/simulate_nexus.gd` em %s (%.1f s). Seed fixa: resultado reproduzível." % [Time.get_datetime_string_from_system(), elapsed])
	t.append("")
	t.append("**Resultado: %s**" % ("✅ todas as garantias cumpridas" if failures.is_empty() else "❌ " + "; ".join(failures)))
	t.append("")
	t.append("## 1. %d giros seguidos" % n)
	t.append("| Nível | Giros | % |")
	t.append("|---|---|---|")
	var names: PackedStringArray = ["Nenhuma", "Comum", "Incomum", "Raro", "Lendário"]
	for i: int in 5:
		t.append("| %s | %d | %.2f%% |" % [names[i], tiers[i], 100.0 * tiers[i] / n])
	t.append("")
	t.append("- Giros garantidos pela ressonância/carga: %d (%.2f%%)" % [forced_n, 100.0 * forced_n / n])
	t.append("- Maior sequência sem Raro: **%d** (limite: %d)" % [worst, limit])
	t.append("- Primeira lendária no giro: %d" % first_leg)
	t.append("")
	t.append("## 2. Probabilidade calculada × observada (giros naturais: %d)" % natural_n)
	t.append("| Combinação | Calculada | Observada | Desvio (z) |")
	t.append("|---|---|---|---|")
	t.append_array(rows)
	t.append("")
	t.append("Maior desvio: z = %.2f (aceitável até 5)." % max_z)
	t.append("")
	t.append("## 3. Progressão em %d campanhas de %d giros" % [to_ms.size(), campaign_len])
	t.append("- Giros até o marco do Códice de 8 descobertas (→ carga lendária garantida): %s" % _stats(to_ms))
	t.append("- Giros até a 1ª lendária: %s" % _stats(to_leg))
	t.append("- Com 3 a 6 de energia por missão (≈4,5 giros), a 1ª lendária chega, em média, em ≈%.0f missões." % (_avg(to_leg) / 4.5))
	return "\n".join(t) + "\n"


func _avg(v: Array[int]) -> float:
	var s: int = 0
	for x: int in v:
		s += x
	return float(s) / v.size()
