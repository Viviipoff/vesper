shader_type spatial;
render_mode cull_disabled;
uniform int kind;
uniform bool bevel=false;
uniform sampler2D surface_color:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D surface_normal:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D surface_rough:repeat_enable,filter_linear_mipmap_anisotropic;
uniform int season;
uniform sampler2D rock : source_color, repeat_enable,filter_linear_mipmap;
uniform sampler2D detail_tex : source_color,repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying float shade;
varying float wear;
void vertex(){
 wear=0.;
 if(bevel){
  vec3 dims=max(vec3(.001),vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz)));
  vec3 axis=sign(VERTEX);
  vec3 mask=step(vec3(.4),abs(VERTEX));
  float radius=min(kind==2?.035:.092,min(dims.x,min(dims.y,dims.z))*.21);
  vec3 outward=normalize(mask*axis);
  VERTEX=axis*(.5-radius/dims)+outward*radius/dims;
  NORMAL=normalize(outward*dims);
  wear=clamp(dot(mask,vec3(1.))-1.,0.,1.);
 }
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 shade=.5+.5*sin(dot(MODEL_MATRIX[3].xz,vec2(23.41,31.9)));
 if(kind==9)VERTEX=vec3(VERTEX.x,0.,VERTEX.y);
 if(kind==10)VERTEX.z+=.11*(1.-UV.y);
 if(kind==4){
  float t=1.-UV.y;
  vec2 d=p.xz-CAMERA_POSITION_WORLD.xz;
  float gust=sin(dot(p.xz,vec2(.52,.33))-TIME*1.94)+.33*sin(p.z*3.1-TIME*3.5);
  vec2 sway=vec2(.083,.043)*gust+d/max(.12,length(d))*.32*(1.-smoothstep(.17,1.08,length(d)))*(1.-smoothstep(2.,4.,abs(CAMERA_POSITION_WORLD.y-p.y)));
  VERTEX+=inverse(mat3(MODEL_MATRIX))*vec3(sway.x,-length(sway)*.38,sway.y)*t*t;
 }
 if(kind==5||kind==7||kind==8){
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
  float y=1.-UV.y;
  float patchTone=.5+.5*sin(p.x*.62+sin(p.z*.73)*2.);
  vec3 tip=mix(vec3(.055,.242,.085),vec3(.46,.59,.131),patchTone*.68+shade*.18);
  if(season==5)tip=mix(vec3(.32,.048,.125),vec3(.97,.32,.41),shade);
  c=mix(vec3(.026,.078,.015),tip,pow(y,1.35))*(.79+.34*UV.x);
  float rib=exp(-abs(UV.x-.5)*24.);
  c*=.9+.13*UV.x+.11*rib;
  c+=vec3(.11,.072,.016)*smoothstep(.72,1.,y)*smoothstep(.52,.92,shade);
  NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(n.x*.4,.92,n.z*.4));
 }else if(kind==5){
  vec2 q=UV-.5;
  if(length(q)>.31+.1*cos(atan(q.y,q.x)*5.))discard;
  c=mix(vec3(1.,.51,.055),vec3(1.,.97,.78),smoothstep(.06,.13,length(q)));
 }else if(kind==7){
  float hue=clamp(sin(p.x*.62+p.z*.31+sin(p.y))*.57+sin(p.z*2.7-p.y*1.7)*.23+shade*.4-.2,-1.,1.);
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
 if(season>0 && kind==2){
  vec2 panel=fract(uv*vec2(.59,.91));
  vec2 seam=min(panel,1.-panel);
  float inset=smoothstep(.02,.036,min(seam.x,seam.y));
  float rivet=1.-smoothstep(.024,.043,length(seam-.085));
  vec3 alloy=season==4?vec3(.24,.38,.48):vec3(.42,.205,.068);
  c=mix(alloy,c*(.67+texture(rock,uv*.28).r*2.),inset);
  c+=rivet*alloy*1.9;
  METALLIC=.69;
 }
 if(season>0 && (kind<=3||kind==6)){
  float grit=texture(rock,uv*1.07).r;
  float runoff=texture(detail_tex,uv*vec2(.72,.058)).r;
  float patina=smoothstep(.15,.55,runoff+grit*.38);
  vec3 edge=kind==2?vec3(.69,.394,.156):vec3(.68,.58,.41);
  if(season==4)edge=vec3(.55,.74,.91);
  c=mix(c,edge,wear*(.12+.43*patina));
  c*=mix(.72,1.14,patina)*(.85+.46*grit);
  if(kind==2 && season==2)c=mix(c,vec3(.04,.21,.18),patina*.49);
 }
 float haze=smoothstep(12.,64.,distance(p,CAMERA_POSITION_WORLD));
 if(kind==4||kind==7||kind==8)c=mix(c,vec3(.046,.137,.064),haze*.24);
 if(kind<4||kind==6){
   float foot=smoothstep(-.08,1.52,p.y);
   c*=mix(.54,1.,foot);
   c=mix(c,vec3(dot(c,vec3(.24,.66,.1))),.19*haze);
 }
 ALBEDO=c;
 if(kind==4||kind==5||kind==7)EMISSION=c*.14;
 ROUGHNESS=kind==2?.38:.89;
 if(kind<=3||kind==6){
   // Project in metres so giant structures retain the same grain as small pieces.
   vec3 u=abs(n.y)>.68||abs(n.z)>.65?vec3(1,0,0):vec3(0,0,1);
   vec3 v=abs(n.y)>.68?vec3(0,0,1):vec3(0,1,0);
   vec2 st=uv*(kind==6?vec2(.45,.19):vec2(kind==1?.31:.24));
   vec3 sample_c=texture(surface_color,st).rgb;
   vec2 slope=texture(surface_normal,st).xy*2.-1.;
   float rough=texture(surface_rough,st).r;
   float lum=dot(sample_c,vec3(.25,.65,.1));
   float near_weight=1.-smoothstep(20.,90.,distance(p,CAMERA_POSITION_WORLD));
   vec3 grain=u*slope.x+v*slope.y;
   float amount=kind==1?1.13:(kind==2?.53:.82);
   vec3 mapped=n+(grain-dot(n,grain)*n)*amount*(.4+.6*near_weight)*(1.-.7*wear);
   NORMAL=normalize(mat3(VIEW_MATRIX)*mapped);
   float variation=clamp(.65+lum*1.65,.53,1.52);
   ALBEDO=c*mix(1.,variation,.45+.55*near_weight);
   if(kind==6)ALBEDO=mix(ALBEDO,sample_c*vec3(.67,.52,.39),.34);
   ROUGHNESS=clamp(mix(ROUGHNESS,rough,.57)-wear*.13,.22,.96);
   if(kind==2){
     ROUGHNESS=clamp(.17+.46*rough-wear*.08,.16,.68);
     ALBEDO+=vec3(.109,.061,.021)*wear;
   }
   if(season==2)ROUGHNESS*=.78;
   if(kind==6 && bevel && n.y>.86){
     // Stagger the ends and caulk the joints on horizontal timber.
     float row=floor(p.z/.42);
     vec2 cell=vec2(p.x/4.2+fract(row*.38197),p.z/.42);
     vec2 edge_dist=(.5-abs(fract(cell)-.5))*vec2(4.2,.42);
     float joint=min(edge_dist.x,edge_dist.y);
     float aa=max(.002,fwidth(joint)*.68);
     float seam=1.-smoothstep(.005,.011+aa,joint);
     float board=fract(sin(dot(floor(cell),vec2(17.23,31.89)))*431.51);
     float bolt=1.-smoothstep(.013,.019+aa,length(edge_dist-vec2(.079,.071)));
     float clear=1.-smoothstep(.018,.085,aa);
     vec3 timber=mix(vec3(.092,.044,.023),vec3(.29,.146,.069),board)*(.54+lum*1.35);
     ALBEDO=mix(ALBEDO,timber,.59)*(1.-seam*.83*clear);
     ALBEDO=mix(ALBEDO,vec3(.26,.155,.066),bolt*clear*(1.-smoothstep(.007,.032,aa)));
     float lip=sign(fract(cell.y)-.5)*exp(-edge_dist.y*95.)*clear;
     NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(0.,0.,lip*.8));
     ROUGHNESS=mix(.37,.61,board)+seam*.19*clear+.12*(rough-.5);
   }
 }
}