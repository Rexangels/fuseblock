shader_type canvas_item;

// Animated Living Theme Backdrop Shader (GL Compatibility / Mobile 60 FPS)
// Renders silky flowing aurora ribbons, breathing ambient light pools, and Fever Mode energy!
uniform float u_time = 0.0;
uniform vec4 u_top_col : source_color = vec4(0.06, 0.075, 0.13, 1.0);
uniform vec4 u_bot_col : source_color = vec4(0.11, 0.125, 0.21, 1.0);
uniform vec4 u_orb_a : source_color = vec4(0.45, 0.36, 0.95, 0.22);
uniform vec4 u_orb_b : source_color = vec4(0.16, 0.72, 0.88, 0.18);
uniform vec4 u_fever_col : source_color = vec4(1.0, 0.72, 0.28, 1.0);
uniform float u_fever = 0.0;
uniform float u_impact = 0.0;

void fragment() {
	vec2 uv = UV;
	float t = u_time * 0.38;

	// Smooth vertical depth gradient
	vec3 col = mix(u_top_col.rgb, u_bot_col.rgb, smoothstep(0.0, 1.0, uv.y));

	// Two slowly drifting breathing volumetric light orbs
	vec2 p1 = vec2(0.22 + 0.11 * sin(t * 0.8), 0.24 + 0.08 * cos(t * 0.65));
	vec2 p2 = vec2(0.80 + 0.10 * cos(t * 0.7), 0.66 + 0.09 * sin(t * 0.55));
	float d1 = length((uv - p1) * vec2(1.0, 1.55));
	float d2 = length((uv - p2) * vec2(1.0, 1.55));
	float g1 = exp(-d1 * d1 * 4.2);
	float g2 = exp(-d2 * d2 * 3.8);

	col += u_orb_a.rgb * (g1 * u_orb_a.a * 1.35);
	col += u_orb_b.rgb * (g2 * u_orb_b.a * 1.35);

	// Soft silk aurora ribbon flowing behind the puzzle board
	float wave1 = sin(uv.x * 4.5 + t * 1.15 + sin(uv.y * 3.2 - t * 0.6) * 0.9);
	float wave2 = cos(uv.x * 3.1 - t * 0.85 + uv.y * 2.8);
	float aurora = smoothstep(0.15, 0.95, (wave1 * 0.5 + wave2 * 0.5) * 0.5 + 0.5);
	float band_d = (uv.y - 0.42 - 0.06 * sin(uv.x * 3.5 + t)) * 3.6;
	float band = exp(-band_d * band_d);
	col += u_impact * mix(u_orb_a.rgb, u_orb_b.rgb, uv.x) * (g1 + g2) * 0.14;
	col += mix(u_orb_a.rgb, u_orb_b.rgb, uv.x) * (aurora * band * 0.12);

	// Subtle Fever Mode golden-warm radiant edge pulse
	if (u_fever > 0.01) {
		float pulse = 0.65 + 0.35 * sin(u_time * 4.2);
		float edge = smoothstep(0.18, 0.72, length(uv - vec2(0.5)));
		float f_wave = 0.5 + 0.5 * sin(uv.y * 9.0 - u_time * 3.2 + uv.x * 3.0);
		col += u_fever_col.rgb * (edge * (0.14 + 0.10 * f_wave) * pulse * u_fever);
	}

	// Subtle cinematic radial vignette to keep focus locked on the gem board
	float vig = 1.0 - smoothstep(0.45, 0.98, length(uv - vec2(0.5)) * 1.08);
	col *= mix(0.84, 1.0, vig);

	COLOR = vec4(col, 1.0);
}
