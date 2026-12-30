shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D grain:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D relief:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform int biome;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
 vec3 weights=pow(abs(n),vec3(4.));
 weights/=max(dot(weights,vec3(1.)),.001);
 vec3 q=world*.18;
 float face=texture(stone,q.yz).r*weights.x+texture(stone,q.xz).r*weights.y+texture(stone,q.xy).r*weights.z;
 vec2 uv=vec2(q.x+q.z,q.y+.12*sin(q.x*4.+q.z));
 float scale=texture(grain,uv*vec2(.68,4.2)).r;
 float strata=sin(uv.y*46.+scale*4.);
 float cap=smoothstep(.28,.77,n.y+face*.63+scale*.33);
 vec3 deep=vec3(.17,.18,.19);
 vec3 top=vec3(.19,.32,.073);
 if(biome==1){deep=vec3(.08,.15,.17);top=vec3(.18,.28,.23);}
 if(biome==2){deep=vec3(.14,.071,.043);top=vec3(.35,.22,.11);}
 if(biome==3){deep=vec3(.09,.24,.35);top=vec3(.84,.92,1.);}
 if(biome==4){deep=vec3(.14,.068,.12);top=vec3(.54,.075,.19);}
 ALBEDO=mix(deep,top,cap)*(.41+face*1.5+scale*1.2+.07*strata)*mix(.48,1.,smoothstep(.0,1.3,world.y));
 ROUGHNESS=biome==3?.29:.86;
 vec2 a=texture(relief,q.yz).rg-.5;
 vec2 b=texture(relief,q.xz).rg-.5;
 vec2 c=texture(relief,q.xy).rg-.5;
 vec3 bump=weights.x*vec3(0.,a)+weights.y*vec3(b.x,0.,b.y)+weights.z*vec3(c,0.);
 float strength=mix(1.65,.43,smoothstep(12.,112.,distance(world,CAMERA_POSITION_WORLD)));
 NORMAL=normalize(mat3(VIEW_MATRIX)*(n+(bump-n*dot(n,bump))*strength));
 ROUGHNESS=clamp(ROUGHNESS+.31*(scale-.25)-cap*.063,.18,.94);
}