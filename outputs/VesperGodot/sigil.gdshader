shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform vec3 tint:source_color;
uniform float charge=0.;
uniform float age=0.;
uniform float variant=0.;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec2 uv=local.xz;
 float r=length(uv);
 float a=atan(uv.y,uv.x+.00001);
 float frequency=variant<.5?12.:8.;
 float spin=a+TIME*.38;
 float corona=pow(max(0.,cos(spin*frequency)),10.);
 float marker=pow(max(0.,cos((a-TIME*.22)*frequency*4.)),12.);
 float runes=abs(r-.81-.066*sin(spin*frequency));
 float trace=.77*exp(-abs(r-.956)*153.)+.26*exp(-abs(r-.895)*77.)+.4*exp(-runes*103.);
 float pattern=corona*smoothstep(.57,.84,r)+marker*smoothstep(.78,.93,r);
 float field=(.04+.08*charge+.23*exp(-abs(r-fract(TIME*.54))*16.))*(1.-r);
 float edge=pow(clamp(r,0.,1.),8.);
 float light=(field+trace+pattern*.72+edge*.18)*(1.-smoothstep(.962,.998,r));
 ALBEDO=tint*(1.55+charge)+vec3(.16,.095,.03);
 ALPHA=clamp(light,0.,1.)*(1.-age);
}
