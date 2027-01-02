shader_type spatial;
render_mode cull_disabled;
varying vec3 world_pos;
varying vec3 world_normal;
varying vec4 surface_color;
uniform sampler2D urban_atlas : source_color, filter_linear_mipmap;
uniform sampler2D nature_atlas : source_color, filter_linear_mipmap;
// ICGC, 2025 orthophoto. The bounds use the exact game local projection.
uniform sampler2D orthophoto : source_color, filter_linear_mipmap, repeat_disable;
uniform bool real_terrain = false;
const vec2 ORTHO_MIN = vec2(-2235.73,-1530.38);
const vec2 ORTHO_MAX = vec2(1474.47,1523.4);
uniform float wetness : hint_range(0.0,1.0)=0.0;
uniform float dusk : hint_range(0.0,1.0)=0.0;
uniform float detail_strength : hint_range(0.0,1.0)=0.7;
uniform float texture_distance=95.0;
vec3 tile(sampler2D atlas,vec2 p,vec2 cell,float distance_m){
    vec2 uv=cell*0.5+vec2(0.007)+fract(p)*0.486;
    float lod=clamp(log2(max(1.0,distance_m*0.16)),0.0,3.0);
    return textureLod(atlas,uv,lod).rgb;
}
vec3 micro(vec3 base,vec3 sample_color,vec3 approximate_mean,float factor){
    return base*mix(vec3(1.0),clamp(sample_color/max(approximate_mean,vec3(0.04)),vec3(0.55),vec3(1.45)),factor);
}
void vertex(){
    world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
    world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    surface_color=COLOR;
}
void fragment(){
    vec3 c=surface_color.rgb;
    int kind=int(round(surface_color.a*8.0));
    float distance_m=length(VERTEX);
    float detail=detail_strength*(1.0-smoothstep(texture_distance*0.25,texture_distance,distance_m));
    float rough=0.88;
    float spec=0.25;
    if(kind==1){ // grass and earth
        if(real_terrain){
            vec2 uv=(world_pos.xz-ORTHO_MIN)/(ORTHO_MAX-ORTHO_MIN);
            vec2 edged=min(uv,vec2(1.0)-uv);
            float coverage=smoothstep(0.0,0.018,min(edged.x,edged.y));
            if(coverage>0.0){
                vec3 photo=texture(orthophoto,clamp(uv,vec2(0.0),vec2(1.0))).rgb;
                // Blend out close-range pixelization; roads and roofs are separate meshes.
                float aerial=mix(0.43,0.87,smoothstep(20.0,155.0,distance_m));
                c=mix(c,photo*1.12,coverage*aerial);
            }
        }
        if(detail>0.001)c=micro(c,tile(nature_atlas,world_pos.xz/3.5,vec2(0.0,0.0),distance_m),vec3(0.42,0.43,0.28),detail*0.65);
        rough=0.94-wetness*0.13;
    }else if(kind==2){ // asphalt
        if(detail>0.001)c=micro(c,tile(urban_atlas,world_pos.xz/3.0,vec2(0.0,0.0),distance_m),vec3(0.44,0.43,0.42),detail*0.83);
        c*=1.0-0.22*wetness;
        rough=0.86-0.56*wetness;
        spec=0.25+wetness*(0.2+0.1*dusk);
    }else if(kind==3){ // river
        vec2 drift=vec2(TIME*0.012,TIME*0.021);
        if(detail>0.001)c=micro(c,tile(nature_atlas,world_pos.xz/4.0+drift,vec2(1.0,1.0),distance_m),vec3(0.36,0.42,0.39),detail*0.6);
        float riffle=sin(world_pos.x*3.5+TIME*0.9)*sin(world_pos.z*2.7+TIME*1.3);
        c*=1.0+0.06*riffle;
        rough=0.24;
        spec=0.62;
    }else if(kind==4){ // rail
        rough=0.72-0.25*wetness;
        spec=0.38;
    }else if(kind==8){ // pavements and OSM footpaths
        if(detail>0.001){
            c=micro(c,tile(urban_atlas,world_pos.xz/1.2,vec2(1.0,0.0),distance_m),vec3(0.61,0.57,0.49),detail*0.8);
            vec2 grid=fract(world_pos.xz/0.30);
            c*=1.0-0.18*detail*(1.0-smoothstep(0.0,0.045,min(grid.x,grid.y)));
        }
        rough=0.91-wetness*0.27;
        c*=1.0-0.17*wetness;
    }else if(kind==5 || kind==7){ // plaster and masonry
        vec2 uv=vec2(abs(world_normal.x)>abs(world_normal.z)?world_pos.z:world_pos.x,world_pos.y)/2.0;
        if(detail>0.001){
            vec3 t=kind==7?tile(nature_atlas,uv,vec2(0.0,1.0),distance_m):tile(urban_atlas,uv,vec2(0.0,1.0),distance_m);
            vec3 mean=kind==7?vec3(0.56,0.52,0.45):vec3(0.77,0.64,0.46);
            c=micro(c,t,mean,detail*0.42);
            float foundation=1.0-smoothstep(0.0,0.22,fract(world_pos.y/3.1));
            c*=mix(1.0,0.95,foundation*detail);
        }
        rough=0.88;
    }else if(kind==6){ // original terracotta roof
        if(detail>0.001)c=micro(c,tile(nature_atlas,world_pos.xz/2.1,vec2(1.0,0.0),distance_m),vec3(0.65,0.38,0.24),detail*0.64);
        rough=0.88-0.13*wetness;
    }
    ALBEDO=clamp(c,vec3(0.0),vec3(1.0));
    ROUGHNESS=rough;
    SPECULAR=spec;
}
