shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tissue:repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec3 base:source_color;
uniform vec3 glow:source_color;
uniform int species;
uniform float seed;
uniform bool inspect=false;
void vertex(){
 VERTEX.z+=.048*sin(TIME*3.8+UV.x*7.+seed)*UV.y*UV.y*sin(UV.x*3.14159);
}
void fragment(){
 vec4 grain=texture(tissue,UV*.76);
 vec2 p=UV;
 float lane=p.x*(species==0?8.:6.)-.26*p.y*p.y;
 float rib=abs(fract(lane+.5)-.5);
 float vein=1.-smoothstep(.008,.04+fwidth(lane),rib);
 float minor=abs(fract(lane*2.+3.7*p.y+.11*sin(p.y*14.))-.5);
 float narrow=1.-smoothstep(.004,.023+fwidth(lane),minor);
 float outer=smoothstep(.86,.99,p.y);
 float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.);
 float iridescence=.5+.5*cos(p.x*7.+p.y*2.+rim*4.+grain.b);
 vec3 hue=mix(base,glow,.13+.38*iridescence);
 vec3 deep=mix(base*.28,vec3(.002,.016,.025),.36);
 float outline=clamp(vein*.89+outer+.28*narrow,0.,1.);
 ALBEDO=mix(hue*(.49+.77*grain.b),deep,outline);
 if(!FRONT_FACING)NORMAL=-NORMAL;
 NORMAL_MAP=vec3(grain.xy,1.);
 NORMAL_MAP_DEPTH=.27;
 ROUGHNESS=.32+.34*grain.a;
 METALLIC=.19;
 EMISSION=glow*(.17*rim+.042*narrow+.068*vein)*(1.-outer);
 BACKLIGHT=hue*.34;
 if(inspect)EMISSION=vec3(.034,1.3,.73)*(.65+.26*sin(TIME*3.)+.32*rim);
}