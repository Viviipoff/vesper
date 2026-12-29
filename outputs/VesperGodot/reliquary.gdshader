shader_type spatial;
render_mode cull_disabled;
uniform vec3 enamel:source_color;
uniform vec3 fire:source_color;
uniform float rage;
uniform int species;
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
  if(species==3||species==10){EMISSION=fire*(.4+rim+.18*sin(22.*q.y-TIME*3.));}
  if(species==6){EMISSION=fire*max(0.,spots)*3.;ALBEDO*=.31;}
  if(species==9){ALBEDO=mix(enamel,vec3(.83,.94,1.),q.y);ROUGHNESS=.13;}
  if(species==12){ALBEDO=mix(enamel,vec3(.81,.59,.37),smoothstep(.4,.96,q.y));}
  if(species==14){ALBEDO=vec3(.17,.057,.032)*(.61+ridge+.14*spots);EMISSION=fire*vein;}
 }
 if(!FRONT_FACING)NORMAL=-NORMAL;
}