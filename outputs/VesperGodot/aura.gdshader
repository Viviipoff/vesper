shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
uniform vec3 tint : source_color;
uniform float style=0.;
uniform float fade=1.;
varying vec3 local;
void vertex(){
 local=VERTEX;
 float t=TIME*1.6;
 VERTEX.xz*=1.+.024*sin(VERTEX.y*6.+t+VERTEX.x*4.);
}
void fragment(){
 vec3 n=normalize(local);
 float theta=atan(n.z,n.x+.00001);
 float edge=pow(1.-abs(dot(NORMAL,VIEW)),3.);
 float wave=sin(7.*theta+TIME*2.7+n.y*9.);
 float line=abs(fract(n.y*3.-TIME*.37+wave*.09)-.5);
 float arc=exp(-92.*line)*(.6+.4*sin(3.*theta+TIME));
 float foot=exp(-abs(n.y)*8.);
 float a=.34*edge+.41*arc+.23*foot;
 if(style==1.){
  float fire=.5+.5*sin(theta*17.+sin(theta*27.+TIME*2.)*1.6+TIME*4.-n.y*6.);
  a=(.04+.28*fire)*pow(1.-abs(n.y),2.6);
 }
 if(style==2.)a=.6*edge+arc+foot*.32;
 ALBEDO=style==1.?vec3(1.36,.15,.014):tint*(1.24+2.*arc)+vec3(.11,.12,.08)*edge;
 ALPHA=clamp(a*fade,0.,.9);
}