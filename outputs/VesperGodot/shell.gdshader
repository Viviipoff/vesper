shader_type spatial;
uniform int species;
uniform vec3 pigment:source_color;
uniform vec3 ember:source_color;
uniform sampler2D hide_tex:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D relief:hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D hide_map:repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec3 undertone:source_color;
vec4 hide_sample(vec2 coord){
 return texture(hide_map,coord);
}
void fragment(){
 vec2 uv=UV*vec2(6.,3.);
 float grain=texture(hide_tex,uv).r;
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 float bands=UV.y*12.+.31*sin(UV.x*25.13274)+grain*.23;
 float groove=1.-smoothstep(.012,.078,abs(fract(bands)-.5));
 float plate=sin(bands*6.28318)*.5+.5;
 float lengthwise=pow(abs(cos(UV.x*37.699)),9.);
 vec3 col=pigment*(.66+grain*1.6+.24*plate);
 float gloss=.46;
 float metal=.12;
 float bump=.42;
 vec3 light=vec3(0.);
 if(species==0||species==1||species==4||species==8||species==12){
  col*=1.-groove*.46;
  col+=rim*vec3(.042,.083,.061)+lengthwise*.035;
  gloss=.23+.28*grain;
  metal=.36;
 }else if(species==3||species==5||species==10||species==13){
  float vein=pow(abs(sin(UV.x*56.5487+.58*sin(UV.y*13.))),19.);
  light=ember*(.18*vein+.35*rim)*(.64+.36*sin(TIME*2.7-UV.y*11.));
  col+=ember*.036*plate;
  gloss=.19;
  bump=.19;
 }else if(species==9||species==11){
  float ice=texture(hide_tex,uv*.39).r;
  col=mix(col,vec3(.39,.63,.89),smoothstep(.16,.42,ice)*.62+rim*.32);
  light=ember*groove*.13;
  gloss=.16+.25*grain;
  metal=.45;
 }else if(species==6||species==7){
  metal=.76;
  gloss=.27+grain*.39;
  col+=vec3(.19,.084,.023)*lengthwise;
  light=ember*groove*.78;
 }else{
  col*=.79+.41*lengthwise;
  light=ember*rim*.22;
 }
 // Shallow overlapping scutes, fading out before they alias.
 float detail=1.-smoothstep(.012,.07,length(fwidth(UV)));
 vec2 tile=UV*vec2(24.,14.);
 tile.x+=.5*mod(floor(tile.y),2.);
 vec2 cell=fract(tile)-.5;
 float border=cell.y+.84*cell.x*cell.x-.28;
 float scale_mask=exp(-abs(border)*19.)*detail;
 vec2 normal_slope=texture(relief,uv).xy-.5;
 if(species==0||species==1||species==4||species==8||species==12||species==14){
   col*=1.-.39*scale_mask;
   col+=vec3(.13,.074,.025)*scale_mask*smoothstep(-.05,.01,border);
   normal_slope+=vec2(1.68*cell.x,1.)*sign(border)*scale_mask*.41;
   gloss+=scale_mask*.19;
 }else{
   normal_slope.y+=.32*detail*sin(bands*6.28318);
   gloss+=detail*.055*(plate-.5);
 }
 NORMAL_MAP=vec3(.5+normal_slope,1.);
 NORMAL_MAP_DEPTH=bump;
 vec4 hide=hide_sample(UV*vec2(2.,1.));
 float crest=smoothstep(.43,.88,hide.b);
 col=mix(col,undertone,crest*.51)*(.49+.94*hide.b);
 NORMAL_MAP.xy=clamp(NORMAL_MAP.xy+(hide.rg-.5)*1.44,vec2(.02),vec2(.98));
 NORMAL_MAP_DEPTH=max(bump,.51);
 ALBEDO=col;
 ROUGHNESS=clamp(.62*gloss+.47*hide.a,.18,.89);
 METALLIC=metal;
 EMISSION=light;
}