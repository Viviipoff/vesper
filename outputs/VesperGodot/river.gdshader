shader_type spatial;
render_mode cull_disabled,depth_draw_never;
uniform sampler2D scene:hint_screen_texture,filter_linear_mipmap,repeat_disable;
uniform sampler2D depth_map:hint_depth_texture,filter_nearest,repeat_disable;
uniform sampler2D canal:filter_linear,repeat_disable;
uniform sampler2D ripple:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform bool live;
uniform vec3 swimmer=vec3(999.);
varying vec3 world;
float wave(vec2 p,float t){
 return .03*sin(p.y*2.6-t*2.1+.63*sin(p.x*3.))+.014*cos(p.y*5.1+p.x*4.-3.8*t)+.009*sin(p.x*7.+t);
}
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float h=wave(world.xz,TIME);
 VERTEX.y+=h;
 world.y+=h;
}
float depth_at(vec2 uv,mat4 inv){
 vec4 p=inv*vec4(uv*2.-1.,texture(depth_map,uv).r,1.);
 return -p.z/p.w;
}
void fragment(){
 vec2 p=world.xz;
 vec2 drift=vec2(.013*sin(TIME*.31),-TIME*.32);
 vec2 a=texture(ripple,(p+drift)*vec2(.24,.37)).rg-.5;
 vec2 b=texture(ripple,(p.yx+drift.yx*1.7)*.53).gr-.5;
 vec2 normal=(a+b)*.28;
 normal.y+=.078*cos(p.y*2.6-TIME*2.1+.63*sin(p.x*3.));
 vec2 wake=p-swimmer.xz;
 float d=length(wake);
 float wake_amount=(1.-smoothstep(.2,2.4,d))*(1.-smoothstep(.1,1.3,abs(swimmer.y+.6)));
 normal+=wake/max(.08,d)*wake_amount*.16*sin(17.*d-6.*TIME);
 vec3 n=normalize(mat3(VIEW_MATRIX)*vec3(normal.x,1.,normal.y));
 float thickness=max(0.,depth_at(SCREEN_UV,INV_PROJECTION_MATRIX)+VERTEX.z);
 vec2 offset=normal*.027*smoothstep(.0,.6,thickness);
 vec2 uv=clamp(SCREEN_UV+offset,vec2(.001),vec2(.999));
 float under=depth_at(uv,INV_PROJECTION_MATRIX)+VERTEX.z;
 if(under<0.)uv=SCREEN_UV;
 vec3 bed=textureLod(scene,uv,0.).rgb;
 vec3 absorption=exp(-vec3(1.03,.42,.29)*min(9.,thickness));
 vec3 water=mix(vec3(.009,.17,.168),bed,absorption);
 float fresnel=.065+.87*pow(1.-clamp(dot(n,VIEW),0.,1.),3.8);
 vec2 refl=clamp(vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+normal*.077,vec2(.004),vec2(.996));
 vec3 sky=live?texture(canal,refl).rgb:vec3(.39,.61,.68);
 float edge=1.-smoothstep(.0,.32,2.6-abs(p.x));
 float foam=(edge+1.-smoothstep(.0,.25,thickness)+.24*wake_amount)*smoothstep(.02,.31,a.x+b.y+.17);
 vec3 stream=mix(water,min(sky,vec3(2.)),fresnel);
 ALBEDO=vec3(.004,.019,.022);
 EMISSION=mix(stream,vec3(.76,.94,.85),clamp(foam*.83,0.,.85));
 NORMAL=n;
 ROUGHNESS=.15+.12*foam;
 SPECULAR=.52;
 ALPHA=.99;
}