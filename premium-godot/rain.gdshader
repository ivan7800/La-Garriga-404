shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	float seed=fract(float(INSTANCE_ID)*0.61803);
	float fall=TIME*(9.0+seed*3.0);
	p.y-=fall;
	p.y=mod(p.y-CAMERA_POSITION_WORLD.y+6.0,12.0)-6.0+CAMERA_POSITION_WORLD.y;
	p.x+=sin(float(INSTANCE_ID)+TIME)*0.24;
	p.x-=VERTEX.y*0.21;
	p+=INV_VIEW_MATRIX[0].xyz*VERTEX.x+vec3(0.0,VERTEX.y,0.0);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.0);
}
void fragment(){
	ALBEDO=vec3(0.66,0.78,0.88);
	ALPHA=0.32*sin(UV.y*3.14159);
}
