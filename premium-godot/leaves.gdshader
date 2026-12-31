shader_type spatial;
render_mode cull_disabled;
uniform float season = -1.0;
uniform float wind = 0.6;
void vertex(){
	vec3 w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	float gust = sin(w.x*0.52+w.z*0.26+TIME*1.6)+0.4*sin(w.z*2.7+TIME*3.1);
	VERTEX.x += gust * wind * 0.08;
	VERTEX.y += 0.03*wind*sin(w.x*3.7+TIME*2.0);
}
void fragment(){
	ALBEDO=COLOR.rgb*vec3(0.8,0.88,0.86);
	if(season==0.0) ALBEDO*=vec3(1.08,1.16,0.91);
	if(season==2.0) ALBEDO=mix(ALBEDO,vec3(1.4,0.55,0.15)*COLOR.g,0.8);
	if(season==3.0) ALBEDO=mix(ALBEDO,vec3(0.65,0.75,0.81)*COLOR.g,0.68);
	ROUGHNESS=0.89;
	BACKLIGHT=COLOR.rgb*0.18;
}
