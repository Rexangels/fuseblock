shader_type canvas_item;

// Realistic Crystalline Frosted Ice Overlay Shader (GL Compatibility / Mobile 60 FPS)
// Vertex COLOR packs per-tile params for single-pass batching:
//   COLOR.r = tile phase seed (0..1) so every frozen gem shimmers independently
//   COLOR.g = flash / crack-hit intensity (0..1)
//   COLOR.b = urgency / prism shimmer boost (0..1)
//   COLOR.a = tile alpha (0..1)

uniform float u_time = 0.0;
uniform bool fine_crystals = true;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

// Crisp 2D cellular Voronoi returning (nearest dist, edge distance to second nearest)
vec2 voronoi_crystal(vec2 x) {
	vec2 n = floor(x);
	vec2 f = fract(x);
	float md1 = 8.0;
	float md2 = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = vec2(hash21(n + g), hash21(n + g + vec2(17.3, 31.7)));
			vec2 r = g + (0.18 + 0.64 * o) - f;
			float d = dot(r, r);
			if (d < md1) {
				md2 = md1;
				md1 = d;
			} else if (d < md2) {
				md2 = d;
			}
		}
	}
	return vec2(sqrt(md1), sqrt(md2) - sqrt(md1));
}

float rounded_box_sdf(vec2 p, vec2 half_sz, float rad) {
	vec2 q = abs(p) - half_sz + vec2(rad);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - rad;
}

varying vec4 tile_params;
void vertex() { tile_params = COLOR; }
void fragment() {
	float seed = tile_params.r;
	float flash = tile_params.g;
	float tile_alpha = tile_params.a;

	// Sample baked base frost texture for organic rim framing
	vec4 base_tex = texture(TEXTURE, UV);

	// Rounded tile SDF so ice hugs the beveled gem cleanly with zero square corners
	vec2 p = UV - vec2(0.5);
	float d_box = rounded_box_sdf(p, vec2(0.475), 0.17);
	float mask = 1.0 - smoothstep(-0.015, 0.012, d_box);
	if (mask <= 0.001 || tile_alpha <= 0.001) {
		discard;
	}

	// Distance inward from tile edge (0 at edge, 1 deep in center)
	float edge_in = clamp(-d_box / 0.16, 0.0, 1.0);
	float rim_frost = 1.0 - edge_in;

	// Crystalline Voronoi ice facets + sharp internal fracture veins
	vec2 v_uv = UV * 4.4 + vec2(seed * 7.13, seed * 3.91);
	vec2 vor = voronoi_crystal(v_uv);
	float facet_id = vor.x;
	float crack_edge = 1.0 - smoothstep(0.015, 0.085, vor.y);

	// Secondary fine frost micro-facets
	float micro_vein = 0.0;
	if (fine_crystals) {
		vec2 vor2 = voronoi_crystal(UV * 8.2 + vec2(seed * 11.7, -seed * 5.3));
		micro_vein = 1.0 - smoothstep(0.01, 0.06, vor2.y);
	}

	// Sweeping crystalline light refraction band across facets
	float sweep_phase = fract(u_time * 0.34 + seed * 1.37);
	float sweep_pos = mix(-0.8, 1.8, sweep_phase);
	float diag = (UV.x * 0.72 + UV.y * 0.68) + (facet_id - 0.5) * 0.18;
	float caustic = exp(-pow((diag - sweep_pos) * 7.5, 2.0));

	// Faceted directional specular catch (light from top-left)
	float top_left = clamp((-p.x * 0.65 - p.y * 0.85) + 0.32, 0.0, 1.0);
	float facet_sparkle = smoothstep(0.45, 0.92, sin(facet_id * 18.0 + u_time * 2.2 + seed * 12.0) * 0.5 + 0.5);

	// Sparkling corner frost diamond glint
	float glint_t = fract(u_time * 0.55 + seed * 2.1);
	float glint_env = sin(clamp(glint_t / 0.35, 0.0, 1.0) * 3.14159265) * step(glint_t, 0.35);
	vec2 gp = UV - vec2(0.24, 0.23);
	float star_glint = exp(-length(gp) * 14.0) * 0.75 +
		exp(-(abs(gp.x) * 32.0 + abs(gp.y) * 6.5)) * 0.6 +
		exp(-(abs(gp.y) * 32.0 + abs(gp.x) * 6.5)) * 0.6;
	star_glint *= glint_env;

	// Arctic ice palette: translucent glacier cyan interior, crisp snow-white rim & fractures
	vec3 deep_ice = vec3(0.42, 0.85, 1.0);
	vec3 bright_ice = vec3(0.86, 0.98, 1.0);
	vec3 pure_frost = vec3(1.0, 1.0, 1.0);

	vec3 col = mix(deep_ice, bright_ice, clamp(top_left * 0.62 + rim_frost * 0.65 + facet_id * 0.28, 0.0, 1.0));
	// Blend in crisp white fracture lines, sweeping caustics, and icy frosted rim
	col = mix(col, pure_frost, clamp(crack_edge * 0.84 + micro_vein * 0.34 + caustic * 0.78 + rim_frost * rim_frost * 0.72, 0.0, 1.0));
	col += vec3(0.75, 0.96, 1.0) * facet_sparkle * rim_frost * 0.28;
	col += pure_frost * star_glint * 1.25;
	col = mix(col, pure_frost, flash * 0.85);

	// Keep center slightly clearer so gem color stays readable while crystal facets & icy rim pop strongly!
	float base_a = mix(0.28, 0.88, pow(rim_frost, 1.25));
	float detail_a = crack_edge * 0.58 + micro_vein * 0.20 + caustic * 0.46 + star_glint * 0.88 + base_tex.a * 0.25;
	float final_a = clamp((base_a + detail_a + flash * 0.35), 0.0, 0.96) * mask * tile_alpha;

	COLOR = vec4(col, final_a);
}
