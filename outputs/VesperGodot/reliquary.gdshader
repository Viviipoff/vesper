shader_type spatial;
render_mode cull_disabled;
uniform vec3 enamel:source_color;
uniform vec3 fire:source_color;
uniform float rage;
uniform float wound=0.;
uniform bool inspect=false;
uniform int species;
uniform float fracture=0.;
uniform sampler2D hide_map:repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec3 undertone:source_color;
vec4 hide_sample(vec2 coord){
 return texture(hide_map,coord);
}
void fragment(){
 vec2 q=UV;
 float ribs=sin(q.y*56.+4.*cos(q.x*6.283));
 float ridge=pow(abs(cos(q.x*18.85)),8.);
 float rim=pow(1.-abs(dot(NORMAL,VIEW)),3.);
 float vein=smoothstep(.90,.99,ribs)*smoothstep(.42,.85,ridge);
 float gold=smoothstep(.89,.97,ridge)+smoothstep(.92,.97,q.y);
 vec3 bronze=vec3(.85,.46,.14);
 ALBEDO=mix(enamel*(.73+.16*ribs+.29*ridge),bronze,clamp(gold,0.,1.));
 METALLIC=.64;
 ROUGHNESS=.24+.11*ribs;
 EMISSION=fire*(rim*.43+vein*(1.+rage*2.)+smoothstep(.83,1.,q.y)*1.6)*(.82+.24*sin(TIME*3.-q.y*8.));
 if(species!=7 && species!=11){
  float spots=sin(63.*q.x+3.*sin(18.*q.y))*sin(37.*q.y+sin(q.x*51.));
  ALBEDO=enamel*(.84+.13*spots+.15*ridge);
  METALLIC=.09;
  ROUGHNESS=.53;
  EMISSION=fire*rim*.22;
  if(species==0||species==1||species==4){ROUGHNESS=.23; ALBEDO+=vec3(.11,.072,.02)*smoothstep(.68,.91,spots);}
  if(species==2){ALBEDO=mix(enamel,vec3(.96,.27,.39),q.y*q.y);EMISSION+=fire*.25*ridge;}
  if(species==3||species==10){EMISSION=fire*(.15+.46*rim+.09*sin(22.*q.y-TIME*3.));}
  if(species==6){EMISSION=fire*max(0.,spots)*1.35;ALBEDO*=.31;}
  if(species==9){ALBEDO=mix(enamel,vec3(.83,.94,1.),q.y);ROUGHNESS=.13;}
  if(species==12){ALBEDO=mix(enamel,vec3(.81,.59,.37),smoothstep(.4,.96,q.y));}
  if(species==14){ALBEDO=vec3(.17,.057,.032)*(.61+ridge+.14*spots);EMISSION=fire*vein;}
 }
 vec4 hide=hide_sample(q*vec2(1.,1.5));
 float barb=smoothstep(.68,.92,q.y);
 float crest=smoothstep(.46,.79,hide.b);
 ALBEDO=mix(ALBEDO,undertone,.52*crest)*(.43+hide.b);
 ALBEDO=mix(ALBEDO,vec3(.75,.59,.36),barb*.49);
 if(species==6)EMISSION+=fire*.81*(1.-smoothstep(.07,.28,hide.b));
 if(species==3||species==5||species==9||species==13)EMISSION+=fire*crest*.32;
 NORMAL_MAP=vec3(hide.rg,1.);
 NORMAL_MAP_DEPTH=.79;
 ROUGHNESS=clamp(ROUGHNESS*.53+hide.a*.55,.18,.83);
 float crack=1.-smoothstep(.006,.033,abs(hide.b-.38+.049*sin(q.y*32.)));
 ALBEDO*=1.-wound*.48;
 EMISSION+=wound*crack*vec3(2.4,.57,.09);
 EMISSION+=vec3(.08,1.3,1.45)*fracture*(rim+vein+.17);
 if(inspect){
   ALBEDO*=.17;
   EMISSION=vec3(.034,1.3,.73)*(.69+.26*sin(TIME*3.)+.32*rim);
 }
 if(!FRONT_FACING)NORMAL=-NORMAL;
}