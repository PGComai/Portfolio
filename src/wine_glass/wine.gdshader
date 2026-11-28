//https://godotshaders.com/shader/fill-liquid-volume/

shader_type spatial;
render_mode unshaded, cull_disabled, blend_mul;

uniform vec3 fill_color: source_color;
uniform vec3 surface_color: source_color;
uniform float fill_level: hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float ang_x: hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform float ang_z: hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform vec3 pos_offset;
uniform float wave_scale = 0.05;
uniform float wine_seethru = 0.0;


void fragment() {
	float cos_x = cos(ang_x);
	float sin_x = sin(ang_x);
	float cos_z = cos(ang_z);
	float sin_z = sin(ang_z);
	
	mat3 rot_x = mat3(vec3(1.0, 0.0, 1.0), vec3(0.0, cos_x, sin_x), vec3(0.0, -sin_x, cos_x));
	mat3 rot_z = mat3(vec3(cos_z, sin_z, 0.0), vec3(-sin_z, cos_z, 0.0), vec3(0.0, 0.0, 1.0));
	vec3 ws_pos = (inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 ws_saved = ws_pos.xz;
	ws_pos = rot_x * rot_z * (ws_pos - pos_offset);
	
	float wave = (cos((TIME * 4.0) - (((ws_pos.x * 3.0) * PI/16.0) + (ws_pos.z * 3.0) * PI/16.0))) * wave_scale;
	float concave = (sin(ws_saved.x + (PI/2.0)) * sin(ws_saved.y + 1.5) - 0.5) * 0.2;
	float edgeness = min(pow(length(ws_saved) * 0.7, 2.0), 0.5) + clamp((ws_pos.y + wave + concave + 0.3) * 0.5, 0.0, 0.5);
	bool empty = fill_level < ws_pos.y + wave + concave; 
	
	if (empty){
		ALPHA = 0.0;
	}else{
		ALBEDO = mix(fill_color, vec3(1.0, 1.0, 1.0), wine_seethru + edgeness);
		if (!FRONT_FACING){
			ALBEDO = mix(surface_color, vec3(1.0, 1.0, 1.0), wine_seethru + edgeness);
			}
	}
	//ALPHA_SCISSOR_THRESHOLD = 0.5;
}
