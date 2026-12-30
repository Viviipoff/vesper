shader_type spatial;
uniform sampler2D ground_detail:repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D canal:filter_linear,repeat_disable;
uniform sampler2D rock:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D grain:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D road:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D tar:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;

uniform bool live;
uniform bool village=false;
float hash(vec2 p){vec3 a=fract(p.xyx*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float field(vec2 p){
 vec2 i=floor(p),u=fract(p);u=u*u*(3.-2.*u);
 return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
uniform int season;
uniform vec2 site0;
uniform vec2 site1;
uniform vec2 site2;
uniform vec3 inlay:source_color;
float stroke(float d,float width){
 float aa=max(fwidth(d),.002);
 return 1.-smoothstep(width,width+aa,abs(d));
}
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
 if(village && abs(p.x)<2.6 && p.y> -48. && p.y<36.)discard;

 vec2 q=mat2(vec2(.8,.6),vec2(-.6,.8))*p;
 float patchiness=field(q*.093)*.54+field(p*.37)*.29+field(q*1.14)*.17;
 float edge=field(p*2.7)*.09;
 float fade=smoothstep(.35,.68,patchiness+edge);
 vec3 t=mix(texture(rock,p*.19).rgb,texture(rock,q*.124+.43).rgb,fade);
 float asphalt=smoothstep(.29,.57,field(p*.073+5.)*.64+.23*patchiness+edge);
 vec3 grit=mix(texture(road,p*.13).rgb,texture(road,q*.32).rgb,fade);
 t=mix(t,grit*1.16,asphalt);
 float contour=length(p-vec2(-42.,27.))+sin(p.y*.64)*.7+sin(p.x*.33);
 float lake=1.-smoothstep(19.,21.,contour);
 float noise=.54*field(p*.21)+.23*field(q*.61)+.14*field(p*1.42)+edge;
 float wet=max(lake,smoothstep(.44,.55,noise+t.r*.26)*(1.-smoothstep(3.,7.,abs(p.x))));
 float moss=smoothstep(2.6,6.,abs(p.x)+patchiness*7.-2.);
 vec3 fine=texture(rock,p*.94+vec2(.34,.81)).rgb;
 float soil=smoothstep(.08,.35,texture(rock,p*.027).r+.074*noise);
 vec3 base=mix(t*vec3(.87,.86,.81),(.31*t+.69*fine)*mix(vec3(.26,.45,.12),vec3(.91,1.07,.26),soil),moss);
 base*=.69+.66*field(q*.26);
 base=mix(base,vec3(.145,.116,.071)*(.45+fine.r*3.),moss*smoothstep(.49,.76,patchiness));
 vec2 wave=texture(grain,p*vec2(.055,.18)+vec2(.01,.025)*TIME).xy-.5;
 wave+=texture(grain,p*.25-vec2(.017,.01)*TIME).xy-.5;
 float ring=length(p-vec2(-42.,27.));
 wave+=lake*.055*sin(ring*6.2-TIME*2.6+wave.x*2.)*normalize(p-vec2(-42.01,27.));
 vec2 drift=wave*vec2(.026,.078)*(.17+.86*lake);
 vec2 st=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
 if(village && abs(p.x)<20. && p.y> -50. && p.y<38.)wet=0.;
 if(season>0)wet=max(wet,smoothstep(.57,.68,noise+t.r*.26));
 if(season==1){
   float river=abs(p.x-43.*sin(p.y*.026)-90.*sin(p.y*.009));
   wet=max(wet,1.-smoothstep(5.,9.,river+noise*4.));
 }
 if(season==2){
   float channel=abs(mod(p.x+56.,112.)-56.);
   wet=max(wet,mix(.8,1.,smoothstep(3.,7.,channel+noise*2.)));
   base=mix(grit,base,.26);
 }
 if(season==3){
   float rail=abs(mod(p.y+28.,56.)-28.);
   base=mix(grit*.65,t,smoothstep(4.,12.,rail));
   wet*=.28;
 }
 if(season==4)wet*=.27;
 if(season==5){
   float tide=abs(sin(length(p)*.075+noise*.53));
   wet=max(wet,1.-smoothstep(.16,.33,tide));
 }
 if(season==4)base=mix(base,vec3(.82,.89,.98),.82);
 if(season==3)base*=vec3(1.5,.77,.45);
 if(season==5)base*=vec3(.72,.59,1.3);
 vec3 reflected=live?texture(canal,st+drift).rgb:vec3(.28,.48,.54);
 float fresnel=pow(1.-abs(dot(NORMAL,VIEW)),3.);
 if(season==4){
   float ice=1.-smoothstep(.38,.57,field(p*.103)+.13*noise);
   base=mix(base,vec3(.044,.12,.19),ice);
   wet=max(wet,.87*ice);
 }
 ALBEDO=mix(base,mix(vec3(.013,.072,.062),vec3(.004,.054,.062),lake),wet);
 EMISSION=wet*min(reflected,vec3(3.))*(.12+.52*fresnel);
 if(season==3){
   float seam=abs(mod(p.y+28.,56.)-28.);
   EMISSION+=vec3(1.,.18,.018)*(1.-smoothstep(.05,.21,abs(seam-3.)))*(.74+.26*sin(TIME*2.+p.x));
 }
 if(season==5)EMISSION+=vec3(.29,.012,.09)*wet*field(q*.17+TIME*.09);
 if(season>0){
   vec2 local=p-site0;
   float order=0.;
   if(length(p-site1)<length(local)){local=p-site1;order=1.;}
   if(length(p-site2)<length(local)){local=p-site2;order=2.;}
   float radius=length(local);
   float angle=atan(local.y,local.x+.0001);
   if(season==4 && abs(local.y)<28. && abs(local.x)<4.4){
     float border=abs(local.x);
     float brocade=abs(fract(local.y*.62)-.5);
     float thread=stroke(border-3.85,.024)+stroke(border-4.21,.04)+stroke(border-3.12-brocade,.034);
     vec3 textile=mix(vec3(.026,.037,.13),vec3(.13,.027,.093),noise)*(.72+fine.r*2.);
     ALBEDO=mix(ALBEDO,mix(textile,vec3(.87,.53,.2),clamp(thread,0.,1.)),smoothstep(10.,14.,radius)*.87);
   }
   float sweep=angle*(6.+order*2.+float(season));
   float court=smoothstep(14.,21.,radius)*(1.-smoothstep(48.,58.,radius));
   float path=abs(sin(sweep*.5))*radius/(3.+order+float(season)*.5);
   float roadbed=1.-smoothstep(2.4,3.8,path+noise*.65);
   float rim=abs(radius-43.-3.*sin(sweep));
   float walk=max(roadbed,1.-smoothstep(2.2,3.7,rim));
   vec3 paving=mix(t*vec3(.62,.67,.73),base,.34)*(.72+.47*noise);
   ALBEDO=mix(ALBEDO,paving,court*walk*(season==2?.25:.78));
   float trim=stroke(path-2.1,.068)+stroke(rim-1.92,.072);
   float fleck=smoothstep(.32,.54,noise+.12*field(q*.83));
   ALBEDO=mix(ALBEDO,inlay,clamp(trim*court*fleck*.56,0.,1.));
   EMISSION+=inlay*trim*court*.085;
   float petal=cos(angle*(5.+order*2.+float(season)));
   float pave=1.-smoothstep(11.,16.,radius+noise*2.);
   float bands=stroke(radius-10.,.044)+stroke(radius-10.29,.018)+stroke(radius-4.1,.035);
   float crest=stroke(radius-7.-2.4*petal,.027)+stroke(radius-7.+2.4*petal,.027);
   float ticks=step(.73,cos(72.*angle))*stroke(radius-9.69,.13);
   float seams=stroke(sin(radius*2.7),.018)+stroke(sin(angle*18.),.009);
   float gold=clamp(bands*.78+ticks*.42+crest*.34,0.,1.)*(.44+noise*.65);
   vec3 slab=mix(t*vec3(.39,.5,.56),base,.34)*(.76+.3*noise)*(1.-.25*seams);
   ALBEDO=mix(ALBEDO,slab,pave*.76);
   ALBEDO=mix(ALBEDO,inlay,gold*pave);
   EMISSION+=inlay*gold*pave*(.14+.045*sin(radius*1.6-TIME*1.7));
 }
 if(season==2){
   float ripples=sin(p.x*3.1+wave.x*5.+TIME*.8)*cos(p.y*6.4+wave.y*4.-TIME);
   float offshore=smoothstep(16.,65.,distance(world,CAMERA_POSITION_WORLD));
   vec3 lagoon=mix(vec3(.006,.078,.093),vec3(.046,.22,.208),smoothstep(.26,.75,noise));
   ALBEDO=mix(ALBEDO,lagoon,offshore*.87);
   float gleam=smoothstep(.83,.99,ripples)*(1.-offshore);
   EMISSION+=vec3(.16,.27,.25)*wet*gleam;
   EMISSION=mix(EMISSION,vec3(.081,.158,.183),offshore*.71);
 }
 if(season==4){
   float fissure=abs(field(p*.49+noise*.29+field(q*1.3)*.06)-.53);
   EMISSION+=vec3(.035,.18,.27)*wet*(1.-smoothstep(.001,.012,fissure));
 }
 vec3 relief=vec3(0.);

 float depthFade=smoothstep(6.,39.,distance(world,CAMERA_POSITION_WORLD));
 // Preserve the orientation of the second, rotated stone projection.
 vec2 r=texture(grain,q*.124+.43).rg-.5;
 relief.xy=mix(texture(grain,p*.19).rg,vec2(.5)+vec2(.8*r.x+.6*r.y,-.6*r.x+.8*r.y),fade);
 vec2 coarse=mix(relief.xy,texture(tar,p*.13).xy,asphalt)-.5;
 vec2 micro=texture(tar,q*.83).xy-.5;
 float closeup=1.-smoothstep(3.,16.,distance(world,CAMERA_POSITION_WORLD));
 vec4 district=texture(ground_detail,p*.37);
 vec2 pores=district.rg-.5;
 float imprint=(district.b-.5)*closeup;
 ALBEDO*=1.+imprint*(1.-wet)*.76;
 vec2 dry=coarse+(micro*(.18+.16*patchiness)+pores*.49)*closeup;
 if(season==2)wave+=pores*.43*closeup;
 if(season==3)EMISSION+=vec3(.31,.043,.005)*(1.-smoothstep(.17,.28,district.b))*closeup;
 if(season==4)ALBEDO+=vec3(.13,.21,.23)*(1.-smoothstep(.24,.34,district.b))*closeup;
 if(season==4)dry=mix(dry,micro*.39,.63);
 NORMAL_MAP=vec3(.5+mix(dry,wave*.24,wet),1.);
 NORMAL_MAP_DEPTH=mix(.76,.19,depthFade);
 if(season==1){
   float meadow=field(p*.092+noise*.32);
   vec3 mossbed=mix(vec3(.021,.062,.032),vec3(.143,.214,.051),meadow);
   ALBEDO=mix(ALBEDO,mossbed*(.83+.58*noise),moss*(1.-wet)*.56);
 }
 EMISSION*=1.-.54*depthFade;
 ROUGHNESS=mix(.51+.29*patchiness+.08*noise,.18+.14*noise,wet);
 if(season==4)ROUGHNESS=mix(.83,.16+.15*noise,wet);
 ROUGHNESS=clamp(ROUGHNESS+(district.a-.5)*.24*closeup,.13,.96);
}