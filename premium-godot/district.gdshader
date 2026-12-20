shader_type spatial;
render_mode cull_disabled;
varying vec3 pos;
varying vec3 facing;
uniform float wet = 0.0;
uniform float dusk = 0.0;
uniform bool detail = true;
float grain(vec2 p){
	vec3 q = fract(vec3(p.xyx)*0.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void vertex(){
	pos=VERTEX;
	facing=NORMAL;
}
void fragment(){
	vec3 c=COLOR.rgb;
	float matte=0.84;
	float dist_fade=1.0-smoothstep(25.0,100.0,length(VERTEX));
	float light=0.0;
	if (facing.y>0.8 && pos.y<0.08){
		if(abs(pos.y-0.013)<0.0007){
			float wave=sin(pos.x*3.0+TIME+sin(pos.z*2.7+TIME*0.9))*cos(pos.z*6.0-TIME*3.0);
			c=mix(vec3(0.08,0.31,0.34),vec3(0.39,0.68,0.73),0.4+wave*0.32);
			matte=0.15;
		}else{
			if (detail){
				float n=grain(floor(pos.xz*32.0));
				float patchy=grain(floor(pos.xz*3.0));
				c*=1.0+((n-0.5)*0.26+(patchy-0.5)*0.042)*dist_fade;
				if(abs(pos.y-0.045)<0.0008){
					float track=abs(abs(pos.x-0.058*pos.z)-1.09);
					float lane=1.0-smoothstep(0.08,0.4,track);
					c*=1.0-lane*dist_fade*0.105;
					matte=0.79+0.12*n;
				}
				if(abs(pos.y-0.025)<0.0009 || abs(pos.y-0.015)<0.0009){
					vec2 grid=pos.xz*vec2(1.6,2.4);
					grid.x+=mod(floor(grid.y),2.0)*0.5;
					vec2 f=fract(grid);
					c*=0.86+0.092*grain(floor(grid));
					c*=1.0-0.24*dist_fade*(1.0-smoothstep(0.0,0.04,min(f.x,f.y)));
				}
			}
			c*=1.0-wet*0.28;
			matte-=wet*0.66;
		}
	}else if (facing.y>0.8){
		if(detail)c*=1.0-dist_fade*(0.1+0.07*sin(pos.x*31.4)+0.1*step(0.9,fract(pos.z*3.0)));
	}else{
		vec2 uv=vec2(dot(pos.xz,vec2(facing.z,-facing.x)),pos.y);
		if (detail){
			c*=0.89+0.136*grain(floor(uv*32.0))*dist_fade;
			c*=mix(0.6,1.0,smoothstep(0.0,1.4,pos.y));
			if(c.r>0.48 && c.g>0.35){
				float row=floor(uv.y*4.0);
				vec2 tile=fract(uv*vec2(1.7,4.0)+vec2(row*0.5,0.0));
				c*=1.0-0.09*dist_fade*step(min(tile.x,tile.y),0.045);
			}
		}
		if(COLOR.b>COLOR.r && COLOR.r<0.26){
			matte=0.19;
			light=dusk*step(0.48,grain(floor(uv/vec2(3.0,2.9))));
		}
	}
	ALBEDO=c*vec3(0.913,0.931,0.958);
	ROUGHNESS=matte;
	EMISSION=vec3(1.0,0.58,0.2)*light*0.76;
}
