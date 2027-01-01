shader_type spatial;
render_mode cull_back;
uniform float breeze : hint_range(0.0,1.0)=0.35;
varying vec4 tint;
void vertex(){
    tint=COLOR;
    float phase=float(INSTANCE_ID)*0.81;
    VERTEX.x+=sin(TIME*1.7+phase)*0.035*breeze*(VERTEX.y+1.0);
    VERTEX.z+=cos(TIME*1.1+phase)*0.022*breeze*(VERTEX.y+1.0);
}
void fragment(){
    ALBEDO=tint.rgb;
    ROUGHNESS=0.94;
    SPECULAR=0.18;
}
