shader_type sky;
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
 COLOR=sky*tint+vec3(1.,.87,.52)*(1.55*pow(sun,18.)+12.*pow(sun,510.));
}