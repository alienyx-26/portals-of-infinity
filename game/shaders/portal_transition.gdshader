// Transição de "portal": um anel de energia que fecha sobre a tela e reabre na cena nova.
// progress = 0 -> tela livre; progress = 1 -> tela coberta.
shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 core_color : source_color = vec4(0.067, 0.075, 0.114, 1.0);   // Obsidian
uniform vec4 ring_color : source_color = vec4(0.612, 0.541, 0.902, 1.0);   // violeta claro da paleta
uniform float ring_width = 0.06;
uniform vec2 aspect = vec2(1.7778, 1.0);

void fragment() {
	vec2 p = (UV - 0.5) * aspect;
	float dist = length(p);
	float angle = atan(p.y, p.x);
	// raio do "buraco" que ainda mostra a cena: diminui conforme progress sobe
	float max_r = length(aspect * 0.5) + ring_width;
	float hole = mix(max_r, 0.0, progress);
	// leve ondulação para parecer energia
	hole += 0.015 * sin(angle * 8.0 + TIME * 6.0) * step(0.001, progress) * (1.0 - progress);
	float covered = smoothstep(hole - 0.005, hole + 0.005, dist);
	float ring = 1.0 - smoothstep(0.0, ring_width, abs(dist - hole));
	vec4 col = mix(vec4(0.0), core_color, covered);
	col = mix(col, ring_color, ring * step(0.001, progress) * step(progress, 0.999));
	col.a = max(covered, ring * step(0.001, progress) * step(progress, 0.999));
	COLOR = col;
}
