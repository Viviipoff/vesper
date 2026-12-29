shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D geometry : hint_normal_roughness_texture, repeat_disable, filter_nearest;
uniform float strength=.29;
uniform bool forest;
uniform bool shafts;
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
 float luma=dot(plate,vec3(.2126,.7152,.0722));
 vec3 graded=mix(vec3(luma),plate,forest?1.17:1.04);
 if(forest && shafts){
  vec3 sun=mat3(VIEW_MATRIX)*normalize(vec3(-.43,.57,-.8));
  vec4 projected=PROJECTION_MATRIX*vec4(sun,0.);
  if(projected.w>.32){
   vec2 light=projected.xy/projected.w*.5+.5;
   vec2 delta=(light-st)*.023;
   float jitter=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))));
   float sum=0.;
   for(int i=0;i<24;i++){
    vec2 sample_uv=st+delta*(float(i)+jitter);
    float gap=1.-smoothstep(.00002,.00055,textureLod(depth_map,sample_uv,0.).x);
    sum+=gap*(1.-float(i)*.032)*smoothstep(0.,.09,min(sample_uv.y,1.-sample_uv.y));
   }
   graded+=vec3(1.,.79,.41)*sum*.032*smoothstep(.32,.65,projected.w)*(1.-smoothstep(.001,.007,d));
  }
 }
 graded=max(graded-vec3(.009,.007,.006),vec3(0.));
 graded*=mix(vec3(.71,.81,.94),vec3(1.13,1.06,1.),smoothstep(.003,.32,luma));
 graded*=mix(vec3(.88,.97,1.13),vec3(1.09,1.025,.95),smoothstep(.018,.39,luma));
 ALBEDO=max(graded,vec3(0.))*(1.-.69*dot(p,p));
 ALPHA=1.;
}
