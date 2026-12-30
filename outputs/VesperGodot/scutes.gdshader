shader_type spatial;
render_mode cull_disabled;
uniform sampler2D pattern:repeat_enable,filter_linear_mipmap_anisotropic;
uniform float metal;
void fragment(){
 vec4 tex=texture(pattern,UV*vec2(.5,.42));
 float rib=pow(abs(cos(UV.x*12.566)),12.);
 ALBEDO=pow(COLOR.rgb,vec3(1.65))*(.49+.71*tex.b+.16*rib);
 NORMAL_MAP=vec3(tex.rg,1.);
 NORMAL_MAP_DEPTH=.62;
 METALLIC=metal;
 ROUGHNESS=.38+.41*tex.a;
 if(!FRONT_FACING)NORMAL=-NORMAL;
}