shader_type sky;
uniform int realm;
uniform vec3 tint:source_color=vec3(1.);
float h(vec2 p){return fract(sin(dot(p,vec2(41.3,17.1)))*7492.32);}
float noise(vec2 p){
 vec2 a=floor(p);vec2 b=smoothstep(vec2(0.),vec2(1.),fract(p));
 return mix(mix(h(a),h(a+vec2(1,0)),b.x),mix(h(a+vec2(0,1)),h(a+1.),b.x),b.y);
}
void sky(){
 vec3 d=EYEDIR;
 float y=max(.001,d.y);
 vec2 p=d.xz/(y+.04)*1.6;
 float clouds=noise(p)*.5+noise(p*2.23)*.26+noise(p*5.2)*.14+noise(p*10.4)*.07+noise(p*24.)*.04;
 float sun=max(dot(d,normalize(vec3(-.43,.57,-.8))),0.);
 vec3 sky=mix(vec3(1.08,1.32,1.31),vec3(.074,.36,.63),pow(y,.56));
 sky=mix(sky,vec3(1.84,1.85,1.67),smoothstep(.43,.69,clouds));
 if(realm>0){
  float wisps=noise(p*vec2(4.,17.)+vec2(TIME*.014,0.));
  sky=mix(sky,sky*vec3(.58,.68,.85),.32*wisps);
  if(realm==4||realm==5){
   float band=d.y-.32-.12*sin(d.x*7.+TIME*.18)-.08*cos(d.z*9.);
   sky*=realm==4?vec3(.42,.55,.72):vec3(.27,.19,.42);
   sky+=vec3(.18,.95,.77)*exp(-9.*abs(band))*(.36+.56*noise(d.xz*vec2(128.,21.)));
   sky+=step(.997,h(floor(d.xz*420.)))*smoothstep(.1,.6,y);
  }
  if(realm==2){
    sky*=mix(vec3(.74,.48,.31),vec3(.09,.24,.46),smoothstep(.0,.48,y));
    sun*=.94;
  }
  if(realm==4||realm==5){
    vec3 pole=normalize(vec3(.31,.31,-1.));
    float arc=length(d-pole);
    float disc=1.-smoothstep(.105,.108,arc);
    float halo=exp(-arc*6.);
    float dust=noise(d.xy*63.)*.36+noise(d.xy*18.)*.64;
    vec3 moon=realm==4?vec3(.51,.81,1.):vec3(1.,.26,.14);
    sky*=realm==4?vec3(.046,.089,.22):vec3(.22,.072,.16);
    sky+=moon*(disc*(1.9-.83*dust)+halo*.43);
    sky+=step(.998,h(floor(d.xz*572.)))*smoothstep(.1,.45,y);
    float curtain=d.y-.23-.08*cos(d.x*8.+TIME*.074)-.06*sin(d.z*14.);
    sky+=vec3(.043,.39,.33)*exp(-9.*abs(curtain))*(.2+.8*noise(d.xz*vec2(128.,21.)))*float(realm==4);
    sun=0.;
  }
  sun*=.986;
  sky*=.84;
  vec3 mist=vec3(.69,.86,.92);
  if(realm==2)mist=vec3(.82,.77,.66);
  if(realm==3)mist=vec3(1.,.61,.39);
  if(realm==4)mist=vec3(.061,.108,.26);
  if(realm==5)mist=vec3(.15,.052,.13);
  sky=mix(mist,sky,smoothstep(.018,.28,y));
 }
 COLOR=sky*tint+vec3(1.,.87,.52)*(1.55*pow(sun,18.)+12.*pow(sun,510.));
}