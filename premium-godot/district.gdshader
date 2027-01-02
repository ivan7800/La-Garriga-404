shader_type spatial;
render_mode cull_disabled;
varying vec3 pos;
varying vec3 facing;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
// Origin and axis scaling match tools/compile-osm.py and ICGC WMS crop.
uniform sampler2D roof_atlas : source_color, filter_linear_mipmap;
uniform sampler2D orthophoto : source_color, filter_linear_mipmap,repeat_disable;
const vec2 ORTHO_MIN = vec2(-2235.73,-1530.38);
const vec2 ORTHO_MAX = vec2(1474.47,1523.4);
vec3 material_tile(vec2 uv,vec2 cell,float distance_m){
	vec2 t=0.5*cell+0.006+0.488*fract(uv);
	return textureLod(atlas,t,clamp(log2(max(1.0,distance_m*0.18)),0.0,3.0)).rgb;
}
uniform float wet = 0.0;
uniform float dusk = 0.0;
uniform sampler2D bricks : filter_linear_mipmap,repeat_enable;
uniform sampler2D aggregate : filter_linear_mipmap,repeat_enable;
uniform sampler2D lawn : filter_linear_mipmap,repeat_enable;
uniform bool detail = true;
uniform bool lite_detail = false;
float grain(vec2 p){
	vec3 q = fract(vec3(p.xyx)*0.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
// Project a wet road sample towards the mirrored lamp plane.
// Two grids match rambla.gd. This approximates a highlight, not scene visibility.
float lantern_glint(vec3 surface,vec3 eye,float jitter){
	vec2 ray=surface.xz-eye.xz;
	vec2 hit=surface.xz+ray*(4.005/max(eye.y-surface.y,0.35));
	bool median=hit.y>48.0;
	float z=median ? clamp(round((hit.y-64.0)/18.0)*18.0+64.0,64.0,244.0)
	               : clamp(round(hit.y/16.0)*16.0,-32.0,32.0);
	float axis=median ? 4.1+(z-55.0)*0.057 : z*0.059;
	float offset=median ? 2.9 : 4.08;
	vec2 delta=hit-vec2(axis+(hit.x<axis ? -offset : offset),z);
	vec2 dir=ray/max(length(ray),0.01);
	float across=dot(delta,vec2(-dir.y,dir.x))+jitter;
	float along=dot(delta,dir);
	return (1.0-smoothstep(0.0,1.45,abs(across)))*(1.0-smoothstep(0.0,7.5,abs(along)));
}
void vertex(){
	pos=VERTEX;
	facing=NORMAL;
}
void fragment(){
	vec3 c=COLOR.rgb;
	// Geometry tags only base earth and green polygons. Close to the player
	// use a low-frequency colour wash so aerial objects do not look painted on.
	if (COLOR.a<0.2 && facing.y>0.8 && pos.y<0.01){
		vec2 uv=(pos.xz-ORTHO_MIN)/(ORTHO_MAX-ORTHO_MIN);
		vec2 edge=min(uv,vec2(1.0)-uv);
		float coverage=smoothstep(0.0,0.018,min(edge.x,edge.y));
		float distance_m=length(VERTEX);
		float lod=mix(3.0,0.4,smoothstep(28.0,120.0,distance_m));
		vec3 photo=textureLod(orthophoto,clamp(uv,vec2(0.0),vec2(1.0)),lod).rgb;
		c=mix(c,photo*1.12,coverage*mix(0.22,0.68,smoothstep(25.0,120.0,distance_m)));
	}
	float matte=0.84;
	float dist_fade=1.0-smoothstep(25.0,100.0,length(VERTEX));
	float light=0.0;
	vec3 glow=vec3(1.0,0.55,0.19);
	float closeup=1.0-smoothstep(12.0,45.0,length(VERTEX));
	float grit=0.0;
	if (facing.y>0.8 && pos.y<0.08){
		if(abs(pos.y-0.013)<0.0007){
			float wave=sin(pos.x*3.0+TIME+sin(pos.z*2.7+TIME*0.9))*cos(pos.z*6.0-TIME*3.0);
			c=mix(vec3(0.055,0.16,0.15),vec3(0.24,0.45,0.39),0.4+wave*0.17);
			matte=0.15;
		}else{
			if (!detail && lite_detail && dist_fade>0.0 && (abs(pos.y-0.045)<0.0008 || abs(pos.y-0.025)<0.0009 || abs(pos.y-0.019)<0.0007)){
				vec2 cell=abs(pos.y-0.045)<0.0008?vec2(0.0):vec2(1.0,0.0);
				vec3 tile=material_tile(pos.xz/1.6,cell,length(VERTEX));
				c*=mix(vec3(1.0),clamp(tile*1.9,vec3(0.55),vec3(1.45)),dist_fade*0.52);
			}
			if (detail && dist_fade>0.0){
				float n=texture(aggregate,pos.xz*0.77).r;
				if (abs(pos.y-0.008)<0.0007 && c.g>c.r){
					c*=mix(1.0,0.51+texture(lawn,pos.xz*0.248).r,dist_fade);
				}
				if(abs(pos.y-0.019)<0.0007){
					vec2 stone=fract(vec2(pos.x+pos.z*0.066,pos.z-pos.x*0.066)*1.6);
					vec2 joint=min(stone,1.0-stone);
					c*=1.0-0.26*(1.0-smoothstep(0.0,0.035,min(joint.x,joint.y)))*closeup;
					float ring=length(pos.xz-vec2(-165.0,-218.0));
					c=mix(c,vec3(0.42,0.27,0.19),dist_fade*(1.0-smoothstep(0.08,0.14,abs(ring-6.2))));
				}
				float patchy=grain(floor(pos.xz*3.0));
				c*=1.0+((n-0.5)*0.26+(patchy-0.5)*0.042)*dist_fade;
				if(abs(pos.y-0.045)<0.0008){
					vec3 asphalt=material_tile(pos.xz/3.2,vec2(0.0),length(VERTEX));
					c*=mix(vec3(1.0),clamp(asphalt*2.35,vec3(0.42),vec3(1.65)),dist_fade*0.68);
					float avenue_axis=pos.x-0.059*pos.z;
					if(pos.z>50.0)avenue_axis=abs(pos.x-(4.1+(pos.z-55.0)*0.057))-7.55;
					float track=abs(abs(avenue_axis)-1.09);
					grit=n*0.09+asphalt.r*0.055;
					float shoulder=smoothstep(2.85,3.42,abs(avenue_axis));
					if(abs(avenue_axis)<3.42 && pos.z> -39.0 && pos.z<261.0){
						c*=1.0-0.36*shoulder*dist_fade;
					}
					float lane=1.0-smoothstep(0.08,0.4,track);
					c*=1.0-lane*dist_fade*0.105;
					float basin=smoothstep(0.39,0.66,texture(aggregate,pos.xz*0.038).r)*wet*dist_fade;
					c=mix(c,vec3(0.27,0.36,0.41),0.38*basin);
					matte=0.78+0.09*n-0.21*basin;
					if(wet>0.02 && closeup>0.0){
						vec2 drop=pos.xz*1.25;
						float age=fract(TIME*1.33+grain(floor(drop)));
						float radius=length(fract(drop)-0.5);
						float ripple=sin(radius*88.0-32.0*age)*(1.0-smoothstep(0.0,0.12,abs(radius-age*0.45)))*(1.0-age);
						grit+=0.012*ripple*basin;
						float grazing=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),4.0);
						c=mix(c,vec3(0.33,0.44,0.55),basin*grazing*0.62);
					}
					if(basin>0.0 && dusk>0.02 && pos.z> -39.0 && pos.z<261.0 && abs(avenue_axis)<4.0){
						light=basin*dusk*0.54*lantern_glint(pos,CAMERA_POSITION_WORLD,(n-0.5)*1.3);
					}
				}
				if(abs(pos.y-0.025)<0.0009 || abs(pos.y-0.015)<0.0009 || abs(pos.y-0.019)<0.0007){
					vec3 panot=material_tile(pos.xz/1.2,vec2(1.0,0.0),length(VERTEX));
					c*=mix(vec3(1.0),panot*1.72,dist_fade);
					vec2 grid=pos.xz/0.30;

					vec2 f=fract(grid);
					grit=panot.r*0.058+grain(floor(grid))*0.018;
					c*=0.86+0.092*grain(floor(grid));
					c*=1.0-0.24*dist_fade*(1.0-smoothstep(0.0,0.04,min(f.x,f.y)));
				}
			}
			c*=1.0-wet*0.28;
			matte=max(0.074,matte-wet*0.61);
		}
	}else if (facing.y>0.8){
		if(abs(COLOR.a-0.65)<0.02 && dist_fade>0.0){
			vec2 uv=vec2(0.506,0.006)+0.488*fract(pos.xz/2.1);
			vec3 tiles=textureLod(roof_atlas,uv,clamp(log2(max(1.0,length(VERTEX)*0.16)),0.0,3.0)).rgb;
			c*=mix(vec3(1.0),clamp(tiles/vec3(0.65,0.38,0.24),vec3(0.55),vec3(1.45)),dist_fade*0.68);
			matte=0.86-wet*0.13;
		}else if(detail)c*=1.0-dist_fade*(0.1+0.07*sin(pos.x*31.4)+0.1*step(0.9,fract(pos.z*3.0)));
	}else{
		vec2 uv=vec2(dot(pos.xz,vec2(facing.z,-facing.x)),pos.y);
		if (!detail && lite_detail && dist_fade>0.0 && c.r>0.36 && c.g>0.27){
			float plaster=material_tile(uv/2.7,vec2(0.0,1.0),length(VERTEX)).r;
			c*=1.0+(plaster-0.57)*0.22*dist_fade;
		}
		if (detail && dist_fade>0.0){
			float stucco=material_tile(uv/2.7,vec2(0.0,1.0),length(VERTEX)).r;
			c*=1.0+(stucco-0.57)*0.22*dist_fade;
			c*=mix(0.6,1.0,smoothstep(0.0,1.4,pos.y));
			if(c.r>0.36 && c.g>0.27){
				float brick=texture(bricks,uv.yx*vec2(0.73,0.54)).r;
				if(pos.y<0.44 || (c.r>c.g*1.3 && c.b<0.46)){
					c*=mix(1.0,0.56+brick*1.16,dist_fade);
				}
				float row=floor(uv.y*4.0);
				vec2 tile=fract(uv*vec2(1.7,4.0)+vec2(row*0.5,0.0));
				c*=1.0-0.09*dist_fade*step(min(tile.x,tile.y),0.045);
			}
		}
		if(COLOR.b>COLOR.r && COLOR.r<0.26){
			matte=0.19;
			float room=grain(floor(uv/vec2(3.0,2.9))+floor(pos.xz*0.08));
			light=smoothstep(0.1,0.95,dusk)*step(0.42,room);
			glow=mix(vec3(1.0,0.5,0.16),vec3(0.62,0.78,1.0),smoothstep(0.82,1.0,room));
			if(detail && pos.y<3.6 && dist_fade>0.0){
				float slat=smoothstep(0.05,0.16,fract(uv.x*1.35));
				light*=mix(1.0,slat,dist_fade*0.75);
			}
		}
	}
	if(detail && facing.y>0.8 && pos.y<0.08 && closeup>0.0){
		vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
		vec3 r1=cross(dy,NORMAL),r2=cross(NORMAL,dx);
		float determinant=dot(dx,r1);
		vec3 slope=(dFdx(grit)*r1+dFdy(grit)*r2)*sign(determinant);
		NORMAL=normalize(NORMAL-clamp(slope/max(0.00001,abs(determinant)),vec3(-0.19),vec3(0.19))*closeup*0.55);
	}
	ALBEDO=c*vec3(0.913,0.931,0.958);
	ROUGHNESS=matte;
	EMISSION=glow*light*1.03;
}
