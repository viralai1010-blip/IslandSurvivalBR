shader_type spatial;
varying float v_h;
varying vec3 v_n;
void vertex() {
v_h = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
vec3 sand = vec3(0.76, 0.70, 0.50);
vec3 grass = vec3(0.18, 0.38, 0.14);
vec3 rock = vec3(0.36, 0.35, 0.33);
vec3 col = mix(grass, sand, 1.0 - smoothstep(1.5, 4.5, v_h));
col = mix(col, rock, smoothstep(0.32, 0.52, 1.0 - clamp(v_n.y, 0.0, 1.0)));
ALBEDO = col;
ROUGHNESS = 0.88;
}
