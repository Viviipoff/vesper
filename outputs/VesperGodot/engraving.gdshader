shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D geometry : hint_normal_roughness_texture, repeat_disable, filter_nearest;
uniform float strength=.44;
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
void fragment(){
 vec2 texel=1./VIEWPORT_SIZE;
 vec2 st=SCREEN_UV;
 vec3 color=textureLod(scene,st,0.).rgb;
 float d=textureLod(depth_map,st,0.).x;
 vec3 normal=textureLod(geometry,st,0.).xyz*2.-1.;
 vec3 blur=vec3(0.);
 float outline=0.;
 float fold=0.;
 for(int i=0;i<4;i++){
  vec2 stepdir=i==0?vec2(1,0):(i==1?vec2(-1,0):(i==2?vec2(0,1):vec2(0,-1)));
  vec2 sample_st=st+texel*stepdir;
  float depth2=textureLod(depth_map,sample_st,0.).x;
  float slope=(d-depth2)/max(.00001,d);
  float mask=smoothstep(.027,.119,slope);
  outline=max(outline,mask);
  vec3 n=textureLod(geometry,sample_st,0.).xyz*2.-1.;
  float crease=1.-dot(normal,n);
  fold=max(fold,smoothstep(.28,.92,crease)*(1.-smoothstep(.005,.04,abs(slope))));
  blur+=textureLod(scene,sample_st,0.).rgb*.25;
 }
 float near_factor=smoothstep(.00045,.0018,d);
 float line=max(outline,fold*.46)*(.48+.52*near_factor)*strength;
 vec3 ink=vec3(.007,.005,.015);
 vec3 sharp=color+clamp((color-blur)*.16,-color*.1,vec3(.055));
 vec3 plate=mix(sharp,min(sharp,ink),line);
 vec2 p=st-.5;
 ALBEDO=plate*(1.-.21*dot(p,p));
 ALPHA=1.;
}
