shader_type sky;
uniform sampler2D peaks:source_color,filter_linear_mipmap;
void sky(){
 vec3 d=normalize(EYEDIR);
 float longitude=atan(d.x,-d.z);
 float u=1.-abs(fract(longitude/6.2831853+.25)*2.-1.);
 float y=asin(clamp(d.y,-1.,1.));
 vec3 panorama=texture(peaks,vec2(u,clamp(.65-y*1.04,.002,.998))).rgb;
 vec3 zenith=mix(vec3(.29,.72,.87),vec3(.042,.23,.47),smoothstep(.38,1.56,y));
 vec3 c=mix(panorama*1.19,zenith,smoothstep(.48,.64,y));
 c=mix(c,vec3(.57,.84,.86),1.-smoothstep(-.46,-.21,y));
 float sun=max(0.,dot(d,normalize(vec3(-.72,.39,-.62))));
 COLOR=c+vec3(1.,.72,.31)*(.43*pow(sun,21.)+5.*pow(sun,550.));
}