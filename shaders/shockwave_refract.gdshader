shader_type canvas_item;

// Real Screen-Space Refractive Shockwave Lens Shader for Bomb 3x3 & Color Nova Detonations!
// Vertex COLOR packs per-wave params so multiple simultaneous waves batch cleanly:
//   COLOR.r = normalized progress (0.0 .. 1.0)
//   COLOR.g = distortion strength (0.0 .. 1.0)
//   COLOR.b = chromatic prism split (0.0 .. 1.0; higher on Color Nova)
//   COLOR.a = overall alpha/fade (0.0 .. 1.0)

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

void fragment() {
	float progress = COLOR.r;
	float strength = COLOR.g;
	float chroma = COLOR.b;
	float fade = COLOR.a;

	vec2 p = UV - vec2(0.5);
	float dist = length(p);
	float ring_r = mix(0.05, 0.44, progress);
	float thickness = mix(0.11, 0.045, progress);

	float diff = dist - ring_r;
	// Smooth bell-shaped wave profile strictly localized to the expanding shockwave ring
	float offset = diff / max(thickness, 0.01);
	float wave = exp(-offset * offset);
	float edge_guard = 1.0 - smoothstep(0.43, 0.50, dist);
	float mask = wave * edge_guard * fade;

	if (mask < 0.008) {
		discard;
	}

	vec2 dir = (dist > 0.001) ? (p / dist) : vec2(0.0);
	float disp = -diff * wave * strength * 0.14 * fade * edge_guard;
	vec2 base_uv = SCREEN_UV + dir * disp;

	// Chromatic aberration RGB split across the glass/plasma wave front
	vec2 c_shift = dir * (chroma * 0.0055 * mask);
	float r_ch = texture(screen_tex, clamp(base_uv + c_shift, vec2(0.001), vec2(0.999))).r;
	float g_ch = texture(screen_tex, clamp(base_uv, vec2(0.001), vec2(0.999))).g;
	float b_ch = texture(screen_tex, clamp(base_uv - c_shift, vec2(0.001), vec2(0.999))).b;

	// Subtle luminous rim highlight on the wave crest
	vec3 rim_tint = mix(vec3(1.0, 0.84, 0.55), vec3(0.75, 0.94, 1.0), chroma);
	vec3 final_col = vec3(r_ch, g_ch, b_ch) + rim_tint * (mask * 0.22);

	COLOR = vec4(final_col, smoothstep(0.008, 0.14, mask));
}
