shader_type canvas_item;
render_mode blend_add;

// Additive Studio Energy Shader for Bomb Fireballs, Color Nova Supernovas, & T3 Prism Auras!
// Uses GPU additive blending + subtle polar heat turbulence + prismatic edge dispersion.
uniform float u_time = 0.0;
uniform float u_turbulence = 0.016;
uniform float u_chroma = 0.012;
uniform float u_intensity = 1.22;

varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
	vec2 centered = UV - vec2(0.5);
	float r = length(centered);
	float ang = atan(centered.y, centered.x);

	// Organic radial heat/plasma ripple that stays zero at center and edges (zero UV clipping!)
	float radial_mask = smoothstep(0.02, 0.18, r) * (1.0 - smoothstep(0.36, 0.50, r));
	float wave = sin(ang * 6.0 + u_time * 9.0 - r * 14.0) * 0.55 +
	             cos(ang * 10.0 - u_time * 13.0 + r * 18.0) * 0.45;
	vec2 dir = (r > 0.001) ? (centered / r) : vec2(0.0);
	vec2 uv_warp = UV + dir * (wave * u_turbulence * radial_mask);

	// Subtle chromatic RGB dispersion near outer shockwave ring
	vec2 c_off = dir * (u_chroma * radial_mask);
	float cr = texture(TEXTURE, clamp(uv_warp + c_off, vec2(0.001), vec2(0.999))).r;
	vec4 cg_a = texture(TEXTURE, clamp(uv_warp, vec2(0.001), vec2(0.999)));
	float cb = texture(TEXTURE, clamp(uv_warp - c_off, vec2(0.001), vec2(0.999))).b;

	vec3 rgb = vec3(cr, cg_a.g, cb) * u_intensity;
	// Circular vignette fade so edges never show hard quad seams
	float soft_edge = 1.0 - smoothstep(0.42, 0.50, r);
	float a = cg_a.a * soft_edge * tint.a;

	COLOR = vec4(rgb * tint.rgb, a);
}
