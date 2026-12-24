shader_type canvas_item;
render_mode blend_add, unshaded;
// Red selects the surface, green carries local time and blue controls strength.
varying vec4 params;
void vertex() { params = COLOR; }
void fragment() {
	vec2 q = abs(UV-0.5);
	float t = params.g;
	float d = length(max(q-vec2(0.30),vec2(0.0))) - 0.18;
	float edge = 1.0-smoothstep(-0.02,0.0,d);
	vec3 light = vec3(0.8,0.97,1.0);
	float alpha;
	if (params.r < 0.15) {
		float stripe = abs(UV.x+UV.y*0.58-t*2.1+0.25);
		alpha = (1.0-smoothstep(0.02,0.17,stripe))*edge*0.4;
		if (params.a < 0.8) {
			light = 0.65+0.35*cos(6.283*(vec3(0.0,0.33,0.67)+UV.x+t));
			alpha += edge*0.18*(1.0-abs(t*2.0-1.0));
		}
	} else if (params.r < 0.36) {
		light = vec3(0.36,1.0,0.87);
		alpha = 0.75*(1.0-smoothstep(0.0,0.072,abs(d+0.035)))+edge*0.1;
	} else if (params.r < 0.58) {
		// Fusion streams converge into the center of a gem.
		vec2 p = UV-0.5;
		float a = atan(p.y,p.x+0.0001);
		float r = length(p);
		float rays = max(0.0,sin(6.0*a+10.0*r+6.28*t));
		alpha = (rays*rays+0.3)*(1.0-smoothstep(0.0,0.14,abs(r-0.43*t)))*edge;
	} else if (params.r < 0.8) {
		vec2 p = q-vec2(0.446);
		float border = abs(length(max(p,vec2(0.0)))+min(max(p.x,p.y),0.0)-0.044);
		float a = atan(UV.y-0.5,UV.x-0.4999);
		float flow = 0.5+0.5*cos(4.0*a-6.283*t);
		light = mix(vec3(1.0,0.2,0.42),vec3(1.0,0.85,0.22),flow*params.a);
		alpha = (0.45+0.55*flow)*(1.0-smoothstep(0.0,0.017,border));
	} else {
		float grit = fract(sin(dot(floor(UV*16.0),vec2(12.989,78.233)))*4375.54);
		alpha = edge*0.74*(1.0-smoothstep(0.0,0.24,abs(UV.x*0.75+grit*0.25-t)));
	}
	COLOR=vec4(light,alpha*params.b);
}