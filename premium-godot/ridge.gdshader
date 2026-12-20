shader_type spatial;
render_mode cull_disabled,shadows_disabled;
void vertex(){
	POSITION = PROJECTION_MATRIX * vec4(mat3(VIEW_MATRIX)*VERTEX,1.);
	POSITION.z = mix(CLIP_SPACE_FAR,1.0,0.00001)*POSITION.w;
}
void fragment(){
	ALBEDO=COLOR.rgb*0.79;
	ROUGHNESS=1.0;
}
