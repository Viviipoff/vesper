shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float span;
uniform float radius;
uniform float progress;
uniform vec3 hue:source_color;
void fragment(){
 vec2 p=(UV-.5)*vec2(2.*radius+.4,span+2.*radius+.4);
 float d=length(vec2(p.x,max(0.,abs(p.y)-span*.5)));
 float aa=max(.018,fwidth(d));
 float inside=1.-smoothstep(radius-aa,radius+aa,d);
 float edge=1.-smoothstep(.06,.06+aa,abs(d-radius));
 float band=span>.01?abs(p.y+span*(.5-progress)):abs(d-radius*progress);
 float wave=(1.-smoothstep(.06,.14+aa,band))*inside;
 float motif=span>.01?abs(fract((p.y+.6*abs(p.x))*.39-TIME*1.6)-.5):abs(fract(atan(p.y,p.x+.0001)*3.8197)-.5);
 float tick=(1.-smoothstep(.045,.09,motif))*inside*smoothstep(radius*.67,radius,d);
 vec3 c=mix(hue,vec3(1.,.045,.012),smoothstep(.12,.83,progress));
 ALBEDO=mix(c,vec3(1.,.81,.42),max(wave,tick)*.83)*1.6;
 ALPHA=clamp(inside*(.055+.09*progress)+edge*.91+wave*.68+tick*.76,0.,1.);
}