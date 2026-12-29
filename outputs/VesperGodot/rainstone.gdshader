shader_type spatial;
uniform sampler2D stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tiling;
uniform vec4 tint : source_color;
uniform sampler2D canal : filter_linear,repeat_disable;
uniform bool live;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=UV*tiling;
 vec2 p=world.xz;
 float pools=.5+.19*sin(p.x*1.6+p.y*.47)+.16*sin(p.y*2.7-p.x*.82)+.12*sin(p.x*4.+p.y*1.2);
 float grit=texture(grain,uv).r;
 float wet=smoothstep(.35,.68,pools+.45*(.5-grit));
 ALBEDO=tint.rgb*texture(stone,uv).rgb*mix(1.,.58,wet);
 NORMAL_MAP=texture(relief,uv).rgb;
 NORMAL_MAP_DEPTH=mix(.37,.065,wet);
 ROUGHNESS=mix(.42,.095,wet);
 // Mirror the lantern rows across the paving, breaking up highlights with the stone normal.
 vec3 ray=normalize(world-CAMERA_POSITION_WORLD);
 vec2 ripple=texture(relief,uv).xy-.5;
 vec2 mirror=world.xz+ray.xz*4.11/max(.04,-ray.y);
 mirror+=ripple*vec2(1.7,4.2);
 float index=clamp(round(mirror.y/8.),-5.,5.);
 float lamp_z=index*8.+(mod(abs(index),3.)<.1?2.97:0.);
 vec2 gap=vec2(abs(mirror.x)-6.86,mirror.y-lamp_z);
 float glint=exp(-dot(gap*vec2(1.8,.34),gap*vec2(1.8,.34)));
 float moon=exp(-abs(ray.x+.04+ripple.x*.25)*19.)*smoothstep(.72,.97,-ray.z);
 float shine=wet*wet*(.36+1.6*abs(ripple.y));
 EMISSION=shine*(glint*vec3(2.4,.95,.23)+moon*vec3(.85,.51,.25)+vec3(.028,.052,.11));
 if(live && (INV_VIEW_MATRIX*vec4(NORMAL,0.)).y>.7){
  vec2 duv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
  float mask=smoothstep(.22,.62,pools+.18*(.52-grit));
  float facing=abs(dot(NORMAL,VIEW));
  vec2 drift=ripple*vec2(.014,.055)*mix(1.,.28,mask);
  vec2 cell=p*1.45;
  float seed=fract(sin(dot(floor(cell),vec2(23.37,63.41)))*157.13);
  float age=fract(TIME*.87+seed*3.);
  vec2 offset=fract(cell)-.5+.19*vec2(sin(seed*61.),cos(seed*33.));
  float dist=length(offset);
  float ring=dist-age*.36;
  float drop=sin(ring*126.)*exp(-abs(ring)*34.)*(1.-age)*mask;
  drift+=offset/max(.001,dist)*drop*.029;
  vec3 reflected=texture(canal,duv+drift).rgb;
  reflected+=vec3(.21,.32,.49)*max(0.,drop);
  float weight=(.17+.59*mask)*(1.-.84*facing);
  ALBEDO*=1.-weight;
  EMISSION=EMISSION*.38+min(reflected,vec3(3.))*weight;
 }
 SPECULAR=.58;
 METALLIC=.08;
}