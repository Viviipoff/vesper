shader_type spatial;
render_mode cull_disabled;
uniform vec4 pigment : source_color = vec4(1.);
uniform vec4 flame : source_color = vec4(0.);
uniform vec2 repeat_uv=vec2(1.);
uniform sampler2D canvas : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D fibers : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform float metal=0.;
uniform float bump=0.;
uniform float focus=0.;
uniform float scale=1.;
varying vec3 object_pos;
void vertex(){object_pos=VERTEX;}
void fragment(){
 vec2 uv=UV*repeat_uv;
 vec3 ink=texture(canvas,uv).rgb*pigment.rgb;
 vec3 n=FRONT_FACING?NORMAL:-NORMAL;
 vec2 brush_uv=UV*scale;
 float broad=texture(fibers,brush_uv*.34).r;
 float dry=texture(fibers,brush_uv*vec2(2.1,4.7)).r;
 float paint=clamp(.65*broad+.35*dry,0.,1.);
 ink*=.54+.82*paint;
 float tone=dot(ink,vec3(.23,.66,.11));
 vec3 base=mix(ink,vec3(tone),.095);
 float visibility=mix(.26,1.05,smoothstep(.02,.94,COLOR.r));
 vec3 world_n=normalize(mat3(INV_VIEW_MATRIX)*n);
 float vertical=dot(world_n,normalize(vec3(-.58,.81,.31)));
 float plane=smoothstep(.25,.55,vertical+paint*.17);
 float aged=metal*smoothstep(.0,.123,ink.r-ink.b);
 float patina=aged*(.10+.56*(1.-visibility))*smoothstep(.56,.85,broad);
 base=mix(base,vec3(tone)*vec3(1.11,1.,.81),aged*.38);
 base*=1.-metal*.205;
 base*=mix(.78,1.08,smoothstep(.24,.81,paint));
 base=mix(base,base*vec3(.27,.75,.98)+vec3(.006,.026,.026),patina);
 float face=smoothstep(-.69,.88,vertical);
 vec3 shadow=vec3(.39,.46,.64);
 vec3 sun=vec3(1.37,1.22,1.03);
 base*=mix(shadow,sun,.65*face+.35*plane)*visibility;
 float cloth=(.5+.5*world_n.y)*visibility;
 float mark=smoothstep(.64,.87,vertical+dry*.19);
 base+=vec3(.081,.077,.058)*metal*mark*visibility;
 float v=clamp(dot(n,VIEW),0.,1.);
 float inkline=1.-.24*(1.-smoothstep(.025,.19,v));
 ALBEDO=base*inkline*1.12;
 NORMAL=n;
 NORMAL_MAP=texture(relief,uv).rgb;
 NORMAL_MAP_DEPTH=bump*1.76;
 METALLIC=0.;
 SPECULAR=.18+.49*metal;
 ROUGHNESS=clamp(.83-.59*metal+.21*(dry-.5),.18,1.);
 vec3 bounce=mix(vec3(.004,.004,.012),vec3(.048,.059,.093),cloth*cloth)*(.23+.65*focus);
 bounce+=vec3(.053,.054,.072)*focus*visibility*(.16+.84*smoothstep(-.26,.84,dot(n,normalize(vec3(-.84,.55,.09)))));
 bounce+=vec3(.045,.03,.016)*smoothstep(.59,.87,vertical)*visibility*focus;
 bounce+=vec3(.031,.052,.086)*smoothstep(.52,.92,dot(n,normalize(vec3(.83,.43,-.23))))*focus*visibility;
 
 float rim=pow(1.-v,3.)*focus*visibility;
 EMISSION=rim*mix(vec3(.09,.36,.52),vec3(.62,.27,.078),smoothstep(-.4,.4,n.x))+flame.rgb*.81+base*(.12+.09*focus)+bounce*(1.-smoothstep(.004,.145,tone));
}
void light(){
 float nl=dot(NORMAL,LIGHT);
 float band=.24*smoothstep(-.38,.05,nl)+.52*smoothstep(.04,.23,nl)+.28*smoothstep(.59,.82,nl);
 vec3 shift=mix(vec3(.58,.68,1.02),vec3(1.,.945,.84),smoothstep(.05,.4,nl));
 float power=LIGHT_IS_DIRECTIONAL?ATTENUATION:min(ATTENUATION,.86)*.89;
 vec3 half_dir=normalize(LIGHT+VIEW);
 float gloss=pow(max(0.,dot(NORMAL,half_dir)),mix(12.,112.,metal));
 SPECULAR_LIGHT+=LIGHT_COLOR*power*gloss*(.034+metal*.74)*mix(vec3(1.),ALBEDO*2.4,.53*metal);
 DIFFUSE_LIGHT+=ALBEDO*shift*LIGHT_COLOR*power*band*.31831;
}
