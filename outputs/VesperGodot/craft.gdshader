shader_type spatial;
uniform sampler2D pigment:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D detail:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D elevation:repeat_enable,filter_linear_mipmap;
uniform int finish;
varying vec3 rounded;
varying float wear;
uniform vec3 tint:source_color=vec3(1.);
varying vec3 position;
varying vec3 axis;
varying float seed;
void vertex(){
 vec3 scale3=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
 vec3 mask=step(vec3(.4),abs(VERTEX));
 vec3 joint=normalize(sign(VERTEX)*mask);
 float width=min(finish==5?.012:.036,min(scale3.x,min(scale3.y,scale3.z))*.21);
 VERTEX=sign(VERTEX)*(.5-width/scale3)+joint*width/scale3;
 rounded=normalize(mat3(MODEL_MATRIX)*(joint/scale3));
 wear=clamp(dot(mask,vec3(1.))-1.,0.,1.);
 position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 axis=normalize(mat3(MODEL_MATRIX)*NORMAL);
 seed=fract(dot(MODEL_MATRIX[3].xyz,vec3(.17,.39,.61)));
}
void fragment(){
 vec3 n=normalize(axis);
 vec3 m=abs(n);
 vec3 t=m.x>max(m.y,m.z)?vec3(0.,0.,-sign(n.x)):vec3(1.,0.,0.);
 vec3 b=normalize(cross(n,t));
 t=normalize(cross(b,n));
 vec2 uv=vec2(dot(t,position),dot(b,position));
 uv*=finish==3?.27:finish==4?.71:finish==1?.24:.48;
 if(finish==0)uv+=vec2(seed,.17*seed);
 vec3 view=normalize(CAMERA_POSITION_WORLD-position);
 float near_factor=1.-smoothstep(4.,15.,distance(position,CAMERA_POSITION_WORLD));
 float depth=finish==2?.019:finish==3?.024:finish==1?.005:.007;
 vec2 dx=dFdx(uv),dy=dFdy(uv);
 float cavity=1.;
 if(finish!=4 && finish!=6 && near_factor>.0){
  vec2 slope=vec2(dot(t,view),dot(b,view))/max(.32,dot(view,n));
  vec2 shift=slope*depth*near_factor/10.;
  float layer=0.;
  float surface=1.-textureGrad(elevation,uv,dx,dy).r;
  float previous=surface;
  for(int j=0;j<10;j++){
   if(layer>=surface)break;
   previous=surface-layer;
   layer+=.1;
   uv-=shift;
   surface=1.-textureGrad(elevation,uv,dx,dy).r;
  }
  uv+=shift*clamp((layer-surface)/max(.001,previous+layer-surface),0.,1.);
  cavity=1.-surface*.4*near_factor;
 }
 vec3 tex=textureGrad(pigment,uv,dx,dy).rgb;
 float luma=dot(tex,vec3(.26,.64,.1));
 float rough=textureGrad(grain,uv,dx,dy).r;
 vec3 bump=textureGrad(detail,uv,dx,dy).xyz*2.-1.;
 float focus=1.-smoothstep(.001,.019,length(dx)+length(dy));
 vec2 pores=textureGrad(detail,uv*4.23,dx*4.23,dy*4.23).xy-.5;
 bump.xy+=pores*focus*(finish==4?.37:.25);
 float grain_fine=textureGrad(grain,uv*3.71,dx*3.71,dy*3.71).r;
 rough+=.21*(grain_fine-.5)*focus;
 vec3 c=tint*COLOR.rgb;
 if(finish==0)c*=mix(vec3(.51),tex*3.65,.58);
 if(finish==1)c*=.38+luma*1.35;
 if(finish==2)c*=.52+luma*1.47;
 if(finish==3)c*=.39+luma*2.7;
 if(finish==4)c=mix(c*(.32+luma*1.9),tex,.42);
 if(finish==5)c*=.55+luma*2.;
 if(finish==6)c*=.87+luma*1.8;
 ALBEDO=c*cavity*(1.+wear*.31)*mix(.57,1.,smoothstep(.0,.68,position.y));
 NORMAL=normalize(mat3(VIEW_MATRIX)*(normalize(rounded)+(t*bump.x+b*bump.y)*(1.-.69*wear)*(finish==1?.94:1.55)));
 ROUGHNESS=clamp(.19+rough*.76,.24,.92);
 METALLIC=finish==5?.7:0.;
}