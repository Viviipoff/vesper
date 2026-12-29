shader_type spatial;
uniform sampler2D canal:filter_linear,repeat_disable;
uniform sampler2D rock:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D grain:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D road:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D tar:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform bool live;
float hash(vec2 p){vec3 a=fract(p.xyx*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float field(vec2 p){
 vec2 i=floor(p),u=fract(p);u=u*u*(3.-2.*u);
 return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
uniform int season;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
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
 if(season>0)wet=max(wet,smoothstep(.57,.68,noise+t.r*.26));
 if(season==2)wet=max(wet,smoothstep(.0,8.,-p.x)*smoothstep(.0,10.,p.y));
 if(season==4)base=mix(base,vec3(.82,.89,.98),.82);
 if(season==3)base*=vec3(1.5,.77,.45);
 if(season==5)base*=vec3(.72,.59,1.3);
 vec3 reflected=live?texture(canal,st+drift).rgb:vec3(.28,.48,.54);
 float fresnel=pow(1.-abs(dot(NORMAL,VIEW)),3.);
 ALBEDO=mix(base,mix(vec3(.013,.072,.062),vec3(.004,.054,.062),lake),wet);
 EMISSION=wet*min(reflected,vec3(3.))*(.19+.68*fresnel);
 vec3 relief=mix(texture(grain,p*.19).rgb,texture(grain,q*.124+.43).rgb,fade);
 NORMAL_MAP=mix(mix(relief,texture(tar,p*.13).rgb,asphalt),vec3(.5+wave*.24,1.),wet);
 NORMAL_MAP_DEPTH=.62;
 ROUGHNESS=mix(.52+.31*patchiness,.16,wet);
}