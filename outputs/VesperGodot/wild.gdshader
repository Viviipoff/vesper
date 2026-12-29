shader_type spatial;
render_mode cull_disabled;
uniform int kind;
uniform int season;
uniform sampler2D rock : source_color, repeat_enable,filter_linear_mipmap;
uniform sampler2D detail_tex : source_color,repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying float shade;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 shade=.5+.5*sin(dot(MODEL_MATRIX[3].xz,vec2(23.41,31.9)));
 if(kind==9)VERTEX=vec3(VERTEX.x,0.,VERTEX.y);
 if(kind==10)VERTEX.z+=.11*(1.-UV.y);
 if(kind==4||kind==5||kind==7||kind==8){
  float w=sin(TIME*1.7+p.x*.47+p.z*.29)+.5*sin(TIME*2.9+p.z*1.8);
  VERTEX.x+=w*(kind==7?.096:.18*(1.-UV.y));
 }
}
void fragment(){
 vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
 vec2 uv=abs(n.y)>.68?p.xz:vec2(abs(n.z)>.65?p.x:p.z,p.y);
 vec3 c=vec3(0.);
 if(kind==9){
  vec2 q=UV-.5;
  float theta=atan(q.y,q.x);
  if(length(q)>.45+.025*sin(theta*11.)||abs(theta)<.16)discard;
  c=mix(vec3(.019,.084,.032),vec3(.31,.44,.079),shade)*(.87+.13*cos(theta*24.));
  NORMAL=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
 }else if(kind==10){
  if(length(UV-.5)>.49)discard;
  c=mix(vec3(1.,.18,.27),vec3(1.7,1.46,1.29),UV.y);
  EMISSION=c*.34;
 }else if(kind==8){
  vec2 q=UV-.5;
  q.x+=.085*sin(q.y*5.+shade*7.);
  float lobes=.89+.11*cos(atan(q.y,q.x+.0001)*5.);
  if(length(q*vec2(1.28,1.))>(.43-.23*q.y)*lobes)discard;
  c=mix(vec3(.017,.056,.024),vec3(.24,.42,.061),shade)*(.68+.32*smoothstep(-.04,.04,q.x));
  float vein=exp(-abs(q.x)*95.)+.35*pow(abs(cos((q.y+abs(q.x)*.69)*24.)),17.);
  c*=.81+vein*.44+texture(detail_tex,UV*.37).r*1.6;
 }else if(kind==4){
  float u=UV.x*9.;float y=1.-UV.y;
  float idx=floor(u);
  float blade=abs(fract(u)-.5+.36*y*y*sin(idx*17.+shade*5.));
  float height=.66+.32*cos(idx*7.+shade*5.); if(blade>.21*(1.-y/height)||y>height)discard;
  c=mix(vec3(.018,.054,.023),vec3(.39,.52,.094),y)*(.51+shade*.9);
 }else if(kind==5){
  vec2 q=UV-.5;
  if(length(q)>.31+.1*cos(atan(q.y,q.x)*5.))discard;
  c=mix(vec3(1.,.51,.055),vec3(1.,.97,.78),smoothstep(.06,.13,length(q)));
 }else if(kind==7){
  float hue=sin(dot(floor(p*1.6),vec3(1.7,3.8,2.1)));
  c=mix(vec3(.025,.109,.052),vec3(.42,.59,.109),.5+.45*hue);
  c*=.43+.75*smoothstep(4.,25.,p.y);
 }else{
  vec3 t=texture(rock,uv*.14).rgb;
  float gr=texture(detail_tex,uv*.46).r;
  float patina=texture(rock,uv*vec2(.22,.047)).r;
  float stains=.29+.88*patina+.35*sin(p.y*.51+p.x*.7+sin(p.z))+.22*sin(p.x*3.3+p.z*3.6)+gr;
  c=(.32+t*1.8)*vec3(.55,.53,.47)*(.37+gr*2.6+patina*.66);
  if(kind==1)c*=vec3(.58,.68,.66);
  if(kind==2)c=vec3(.081,.059,.038);
  if(kind==6){
   float bark=texture(rock,vec2((p.x+p.z)*.55,p.y*.073)).r;
   c=vec3( .24,.17,.091)*(.16+2.7*bark+gr*.66);
  }
  float moss=smoothstep(.72,1.08,stains+max(n.y,0.)*.29-p.y*.014);
  if(kind==3)moss=1.;
  c=mix(c,vec3(.083,.218,.048)*(.18+gr*3.+t.r*.91),moss);
  c*=.47+.53*smoothstep(.0,1.6,p.y);
  
  NORMAL=normalize(NORMAL+.16*vec3(dFdx(gr),dFdy(gr),0.)/max(.014,length(fwidth(p))));
 }
 if(!FRONT_FACING && kind!=9)NORMAL=-NORMAL;
 if(kind==7||kind==8||kind==4||kind==3){
  if(season==1 && kind==7)c=mix(c,vec3(.88,.32,.41),smoothstep(.51,.89,shade)*.72);
  if(season==3)c=mix(c,vec3(1.,.23,.035)*(.21+c.g*1.35),.63+shade*.36);
  if(season==5)c=c.g*mix(vec3(.4,.8,.82),vec3(1.5,.18,.43),shade);
 }
 if(season==4)c=mix(c,vec3(.72,.83,.94),smoothstep(.05,.81,n.y+shade*.38)*.86);
 if(season>0 && (kind==0||kind==1)){
  vec2 panel=fract(uv*vec2(.43,.58));
  vec2 joint=min(panel,1.-panel);
  float line=smoothstep(.002,.012,min(joint.x,joint.y));
  float drip=texture(rock,uv*vec2(.81,.037)).r;
  c*=mix(.58,1.,line)*(.85+drip*.61);
  c=mix(c,c*vec3(.39,.57,.45),smoothstep(.42,.77,drip)*.71);
 }
 if(kind==7)c*=.82+.45*texture(detail_tex,p.xz*.19+p.y*.08).r;
 ALBEDO=c;
 if(kind==4||kind==5||kind==7)EMISSION=c*.28;
 ROUGHNESS=.89;
}