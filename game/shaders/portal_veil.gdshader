// Véu de energia do portal de monólitos (docs/13, assets/reference/03-formas/portal-monolitos-v1.jpg).
// Violeta em movimento lento, com um "outro mundo" mais claro ao fundo e bordas que se dissolvem.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform vec4 veil_color : source_color = vec4(0.47, 0.39, 0.78, 1.0);   // Mystic Violet
uniform vec4 far_color : source_color = vec4(0.65, 0.79, 0.91, 1.0);    // Ancient Light
uniform float intensity = 1.4;
uniform float awaken = 1.0;   // 0 = adormecido, 1 = desperto

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.1; a *= 0.5; }
	return v;
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * 0.25;
	float n = fbm(vec2(uv.x * 3.0, uv.y * 4.0 - t * 2.0) + fbm(uv * 2.0 + t));
	// bordas suaves: some nas laterais e nas pontas
	float edge = smoothstep(0.0, 0.18, uv.x) * smoothstep(1.0, 0.82, uv.x) * smoothstep(0.0, 0.1, uv.y) * smoothstep(1.0, 0.9, uv.y);
	// "janela" para o outro mundo no centro
	float window = smoothstep(0.45, 0.0, length((uv - vec2(0.5, 0.55)) * vec2(1.6, 1.0)));
	vec3 col = mix(veil_color.rgb * (0.5 + n), far_color.rgb, window * 0.55);
	float streak = smoothstep(0.6, 1.0, noise(vec2(uv.x * 22.0, uv.y * 2.0 - TIME * 1.5)));
	col += far_color.rgb * streak * 0.35;
	ALBEDO = col * intensity * awaken;
	ALPHA = edge * (0.55 + 0.45 * n) * awaken;
}
