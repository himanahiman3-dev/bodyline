shader_type canvas_item;
// Эффект бодикамеры: рыбий глаз, хроматическая аберрация, виньетка, шум, сканлайны.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float distortion = 0.2;
uniform float aberration = 0.0035;
uniform float vignette = 0.75;
uniform float grain = 0.055;
uniform float desat = 0.22;
uniform float contrast = 1.08;
uniform float scanlines = 0.025;

float rand21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 c = uv - 0.5;
	float r2 = dot(c, c);
	vec2 d = c * (1.0 + distortion * r2 * 2.0) * 0.93;
	vec2 suv = d + 0.5;
	vec2 off = c * aberration * (1.0 + r2 * 6.0);
	vec3 col;
	col.r = texture(screen_tex, suv + off).r;
	col.g = texture(screen_tex, suv).g;
	col.b = texture(screen_tex, suv - off).b;
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(l), desat);
	col = (col - 0.5) * contrast + 0.5;
	col *= vec3(0.98, 1.0, 1.02);
	float v = 1.0 - smoothstep(0.2, 0.95, length(c) * 1.25);
	col *= mix(1.0 - vignette, 1.0, v);
	float n = rand21(floor(uv * vec2(960.0, 540.0)) + fract(TIME) * 77.0);
	col += (n - 0.5) * grain;
	col -= scanlines * (0.5 + 0.5 * sin(uv.y * 1080.0 * 3.14159));
	COLOR = vec4(col, 1.0);
}
