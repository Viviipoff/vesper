from pathlib import Path
from PIL import Image,ImageDraw
from math import *
base=Path('../outputs/VesperGodot')
s=Path('v30.gd').read_text('utf8').replace('Foundry 3.0','Foundry 3.1')
def cut(a,b,c):
 global s
 i=s.index(a);s=s[:i]+c+s[s.index(b,i):]
I=Image.new("RGBA",(2560,256))
d=ImageDraw.Draw(I)
for i in range(10):
 def pt(x,y):return (i*256+128+x*4,128+y*4)
 def poly(*p,c='white'):d.polygon([pt(*v) for v in p],fill=c)
 def ring(x,y,r,w=2,start=0,end=360):d.arc((pt(x-r,y-r),pt(x+r,y+r)),start,end,'white',4*w)
 def spark(x,y,r,k=.43):poly((x,y-r),(x+k*r*.26,y-r*.21),(x+k*r,y),(x+k*r*.26,y+.21*r),(x,y+r),(x-k*r*.26,y+.21*r),(x-k*r,y),(x-k*r*.26,y-.21*r))
 if i==0:
  for x in (-7,6):poly((x-11,-21),(x+13,0),(x-11,21),(x+2,0))
  poly((-27,-3),(-11,-3),(-8,0),(-11,3),(-23,3))
 elif i==1:
  for r in (12,19,26):ring(-4,8,r,4,216,328)
  spark(0,7,15,.7)
 elif i==2:
  path=[(-19,-15),(0,-22),(19,-15),(15,9),(0,23),(-15,9)]
  poly(*path);poly(*[(x*.77,y*.77) for x,y in path],c=0);spark(0,-1,14,.62)
 elif i==3:
  for n in range(12):
   a=n*pi/6
   poly(*[(cos(a+b)*r,sin(a+b)*r) for b,r in [(-.15,12),(0,27 if n%2==0 else 20),(.15,12)]])
  ring(0,0,10,7)
 elif i==4:
  poly((3,-23),(16,-23),(1,-4),(14,-4),(-13,24),(-3,4),(-15,4))
  for x in [-18,18]:spark(x,-11 if x<0 else 11,10)
 elif i==5:
  for x in [-1,1]:poly((x*22,-17),(x*19,6),(0,24),(x*12,4))
  spark(0,-5,18,.62)
 elif i==6:
  for x in [-1,1]:
   for k in range(3):poly((x*5,k*9-6),(x*(25-4*k),k*8-20),(x*(21-4*k),k*9-10),(x*5,k*9))
  spark(0,0,24,.25)
 elif i==7:
  ring(0,0,18,3)
  for n in range(4):spark(0,0,25,.2);poly(*[(cos(n*pi/2)*r,sin(n*pi/2)*r) for r in (9,25)]);ring(cos(n*pi/2)*21,sin(n*pi/2)*21,4,4)
  spark(0,0,12,1)
 elif i==8:
  ring(0,0,22,2,20,160);ring(0,0,22,2,200,340)
  poly((-5,-15),(5,-15),(5,15),(-5,15));poly((-15,-5),(15,-5),(15,5),(-15,5))
 else:
  for x in [-14,0,14]:spark(x,-7,19 if not x else 13,.36)
  poly((-22,6),(0,16),(22,6),(0,23))
I.resize((1280,128),Image.Resampling.LANCZOS).save(base/'sigils.png')
s=s.replace('roster=acquire','glyphs=acquire("sigils")\n\troster=acquire')
s=s.replace('func draw_hud():','''var glyphs
func plate(x,y,w,h,tint,edge=8.):
	var pts=PackedVector2Array([Vector2(x+edge,y),Vector2(x+w-edge,y),Vector2(x+w,y+edge),Vector2(x+w,y+h-edge),Vector2(x+w-edge,y+h),Vector2(x+edge,y+h),Vector2(x,y+h-edge),Vector2(x,y+edge)])
	hud.draw_colored_polygon(pts,tint)
	pts.append(pts[0])
	hud.draw_polyline(pts,Color("d9b17c81"),1.,true)

func draw_hud():''')
cut('\trect(28,608','\tif dead>0:', '''	plate(26,614,316,72,INK)
	portrait(hero,Rect2(32,620,60,60),true)
	plate(26,20,181,42,INK)
	label("◆  %d"%money,40,47,19,GOLD)
	label("B   SHOP",131,46,15,BLUE)
	if tokens>0:label("%d SKILL PTS"%tokens,31,96,14,GOLD)
	if banner>0:label("+%d CROWNS"%banked,30,123,15,GOLD)
	for i in bag.size():icon(bag[i],30+43*i,562,38)
	label(kit[0]+"   /   "+str(rank),106,646,17,CREAM)
	label(ceili(hp),246,647,26,BLUE,90)
	rect(106,657,220,12,Color("524359"))
	rect(106,657,220*hp/maximum,12,BLUE)
	for i in range(50,int(maximum),50):rect(106+220*i/maximum,657,2,12,INK)
	for i in 4:
		var x=482+104*i
		var amount=clampf([1.-cooldown[0]/2.8,1.-cooldown[1]/7,1.-cooldown[2]/12,charge/100][i],0.,1.)
		var key=["SHIFT","Q","E","F"][i]
		var active=i==3 and spell_mode!=""
		if active:amount=1.
		var col=GOLD if i==3 else BLUE
		var center=Vector2(x,646)
		var radius=37. if i==3 else 32.
		hud.draw_circle(center,radius+4,Color("100e21f5"),true,-1,true)
		hud.draw_arc(center,radius,0,TAU,64,Color("51485c"),3,true)
		hud.draw_arc(center,radius,-PI/2,-PI/2+TAU*amount,64,col,3,true)
		var sym=0 if not i else hero*3+i
		hud.draw_texture_rect_region(glyphs,Rect2(x-26,620,52,52),Rect2(128*sym,0,128,128),col if amount>=1 and not active else Color("ffffff3b"))
		if amount<1 or active:
			var txt="%d%%"%charge if i==3 else "%.1f"%cooldown[i]
			if active:txt="%d%%"%mini(100,int(stored/3.9)) if spell_mode=="nova" else "×%d"%echoes
			label(txt,x-34,652,18,CREAM,68)
		plate(x-24,673,48,21,Color("100e21"),4.)
		label(key,x-24,689,13,CREAM,48)
	plate(1054,617,197,69,INK)
	label(kit[1],1067,640,14,GOLD)
	label("%02d"%ammo,1067,674,32,RED if ammo<4 else CREAM)
	label("/  %02d"%capacity(),1118,673,16,CREAM)
	for i in 10:rect(1174+i*6,651,4,22,BLUE if ammo*10>capacity()*i else Color("51485c"))
''')
s=s.replace('rect(417,16,446,52,INK)','plate(417,16,446,52,INK,16.)').replace('rect(1048,20,206,62,INK)','plate(1048,20,206,62,INK)').replace('rect(115+58*i,680,54,3','rect(106+55*i,675,51,3').replace('rect(115,680,231,3','rect(106,675,220,3')

s=s.replace('env.ssao_enabled=true','''env.ssr_enabled=true
	env.ssr_max_steps=72
	env.ssr_depth_tolerance=.38
	env.ssao_enabled=true''')
art=Path('art30.gd').read_text('utf8').replace('.51,.64)', '.27,.29)').replace('.74,.4)', '.39,.35)').replace('8588a8','6b7198')
(base/'art.gd').write_text(art,'utf8')
s=s.replace('a.weight=0.', '''a.weight=0.
		a.stride=Vector2.ZERO
		a.flinch=0.
		a.previous=node.position''').replace('if own:total_damage','if a.kind<2:a.flinch=1. if crit else .62\n\tif own:total_damage')
s=s.replace('			pose_guard(a,moving,dt)\n','').replace('a.node.rotation.y=lerp_angle(a.node.rotation.y,angle,1-exp(-12*dt))','''a.node.rotation.y=lerp_angle(a.node.rotation.y,angle,1-exp(-12*dt))
			pose_guard(a,moving,dt)''').replace('				a.phase+=dt*9.7','')
cut('	a.weight=move_toward(a.weight','	var w=a.weight','''	var local=a.node.basis.inverse()*(a.node.position-a.previous)/maxf(dt,.001)
	a.previous=a.node.position
	a.stride=a.stride.lerp(Vector2(local.x,local.z).limit_length(5.),1.-exp(-dt*17.))
	a.weight=move_toward(a.weight,minf(1.,a.stride.length()/2.9),dt*8.)
	a.phase+=dt*clampf(a.stride.length()*3.32,2.,15.)
	var gait=a.stride.normalized()
	a.flinch*=exp(-dt*9.)
''')
s=s.replace('w*.475*cos(phase)','w*.52*gait.y*cos(phase)').replace('Quaternion(Vector3.RIGHT,upper))','Quaternion(Vector3.BACK,.5*gait.x*w*cos(phase)+(.081 if i else -.081))*Quaternion(Vector3.RIGHT,upper))').replace('Quaternion(Vector3.RIGHT,.095*w))','Quaternion(Vector3.BACK,-.106*a.stride.x/3.+.04*w*cos(t))*Quaternion(Vector3.RIGHT,.16*w-.34*a.flinch))').replace('rig.position.y=.011*breath+.021*w*absf(sin(t))','rig.position.y=.011*breath+.049*w*absf(sin(t))-.055*a.flinch')
s=s.replace('func reset():','''var bolts=[]
func launch_bolt(origin,goal,amount,fast):
	var dir=(goal-origin).normalized()
	var node=detail(self,origin,Vector3(.09,.09,.68),Color("ff3936"),0,2,true)
	node.look_at(goal)
	detail(node,Vector3(0,0,-.26),Vector3(.67,.67,.68),Color("fff0a6"),0,2,true)
	bolts.append([node,dir*(27. if fast else 19.),amount,1.55])

func advance_bolts(dt):
	for i in range(bolts.size()-1,-1,-1):
		var b=bolts[i]
		var start=b[0].position
		var end=start+b[1]*dt
		b[3]-=dt
		var remove=b[3]<=0 or not clear_path(start,end)
		if not remove and dead<=0:
			var top=cam.position+Vector3.UP*.13
			var foot=motor.position+Vector3.UP*.24
			var line=Geometry3D.get_closest_points_between_segments(start,end,foot,top)
			if line[0].distance_squared_to(line[1])<.19:
				damage(player,b[2])
				remove=true
		if remove:
			b[0].queue_free()
			bolts.remove_at(i)
		else:
			b[0].position=end

func reset():
	for b in bolts:b[0].queue_free()
	bolts.clear()''').replace('if mode=="play":brains(dt)','if mode=="play":\n\t\t\tbrains(dt)\n\t\t\tadvance_bolts(dt)')
cut('			if victim.node==cam:end','			if mode!="play":return','''			var origin=a.node.to_global(Vector3(0,1.235,.89)) if a.kind<2 else pos(a)
			var amount=[17,16,24,21][a.kind] if a.kind else [17,20,23,26][a.role]
			if victim.node==cam:
				launch_bolt(origin,end-Vector3.UP*.31,amount,a.kind==1 or a.role==2)
			else:
				beam(origin,end,BLUE if a.side>0 else RED,.036)
				damage(victim,amount)
''')
(base/'main.gd').write_text(s,'utf8')

s=s.replace('a.kind==1 or a.role==2','a.kind!=0 or a.role==2').replace('Vector3(.09,.09,.68)','Vector3(.048,.048,.42)').replace('Vector3(0,0,-.26)','Vector3(0,0,-.19)').replace('b[0].position=end','''b[0].position=end
			b[0].scale=Vector3(.048,.048,.42)*smoothstep(.2,1.77,cam.position.distance_to(end))''')
s=s.replace('	sky_shader.code=', '	sky_shader.code=')
s=s.replace('	street_atmosphere()','	street_atmosphere()\n	weathering()')
s+="""
func weathering():
	var dice=RandomNumberGenerator.new()
	dice.seed=55
	var piles=SurfaceTool.new()
	piles.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cluster in 94:
		var sign_x=-1 if cluster%2==0 else 1
		var base=Vector3(dice.randf_range(1.33,5.83)*sign_x,.013,dice.randf_range(-42,42))
		for j in dice.randi_range(5,24):
			var p=base+Vector3(dice.randfn(0,.41),dice.randf_range(.0,.017),dice.randfn(0,.72))
			var ax=Vector3.RIGHT.rotated(Vector3.UP,dice.randf_range(0,TAU))*dice.randf_range(.033,.107)
			var bx=ax.rotated(Vector3.UP,PI/2)*.54
			var tint=[Color("b7662a"),Color("e9ab4e"),Color("843632"),Color("b88a4d")][dice.randi()%4]
			for v in [p-ax,p+bx,p+ax+Vector3.UP*.024,p-ax,p+ax+Vector3.UP*.024,p-bx]:
				piles.set_color(tint)
				piles.add_vertex(v)
	piles.generate_normals()
	var scatter=MeshInstance3D.new()
	scatter.mesh=piles.commit()
	var leaf=StandardMaterial3D.new()
	leaf.vertex_color_use_as_albedo=true
	leaf.cull_mode=BaseMaterial3D.CULL_DISABLED
	scatter.material_override=leaf
	add_child(scatter)
	var paper=acquire("broadsheet")
	var news=StandardMaterial3D.new()
	news.albedo_texture=paper
	news.albedo_color=Color("dfd0ab")
	for i in 35:
		var page=MeshInstance3D.new()
		page.mesh=PlaneMesh.new()
		page.mesh.size=Vector2(.33,.46)
		page.position=Vector3(dice.randf_range(-5.4,5.4),.011+.0004*i,dice.randf_range(-39.,39.))
		page.rotation.y=dice.randf_range(-PI,PI)
		page.material_override=news
		add_child(page)
	var mist=Image.create(96,96,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var r=Vector2(x-48,y-48).length()/48.
			mist.set_pixel(x,y,Color(.87,.75,.73,.11*(1.-smoothstep(.0,.97,r))))
	var cloud=ImageTexture.create_from_image(mist)
	for p in [Vector3(-3.74,.01,9.3),Vector3(4.4,.01,-5.7),Vector3(-4.3,.01,-18.7),Vector3(3.82,.01,21.)]:
		detail(self,p,Vector3(.82,.015,1.04),Color("181423"))
		for j in range(-5,6):detail(self,p+Vector3(0,.013,j*.089),Vector3(.81,.021,.039),Color("654744"))
		var steam=GPUParticles3D.new()
		var behavior=ParticleProcessMaterial.new()
		behavior.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		behavior.emission_box_extents=Vector3(.17,.04,.28)
		behavior.gravity=Vector3(.28,.11,0.)
		behavior.direction=Vector3.UP
		behavior.spread=22.
		behavior.initial_velocity_min=.51
		behavior.initial_velocity_max=.93
		var ramp=Gradient.new()
		ramp.colors=PackedColorArray([Color.WHITE,Color("ffffff00")])
		behavior.color_ramp=GradientTexture1D.new()
		behavior.color_ramp.gradient=ramp
		steam.position=p
		steam.process_material=behavior
		steam.lifetime=2.2
		steam.preprocess=2.2
		steam.amount=28
		steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var quad=QuadMesh.new()
		quad.size=Vector2(1.18,1.28)
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.vertex_color_use_as_albedo=true
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		m.albedo_texture=cloud
		quad.material=m
		steam.draw_pass_1=quad
		add_child(steam)
"""
from PIL import ImageFont
page=Image.new("RGB",(256,356),"#eedcb7")
d=ImageDraw.Draw(page)
d.text((12,4),"NIGHT POST",font=ImageFont.truetype("georgiab.ttf",32),fill="#392534")
d.rectangle((12,46,245,50),fill="#392534")
d.text((13,55),"BELL GOES SILENT",font=ImageFont.truetype("georgiab.ttf",21),fill="#392534")
d.rectangle((12,85,157,200),fill="#654b48")
d.ellipse((35,92,139,195),fill="#e1c298")
for col in range(3):
 for y in range(86 if col==2 else 208,343,6):
  d.rectangle((12+col*79,y,80+col*79,y+2),fill="#5d4945")
page.save(base/'broadsheet.png')
(base/'main.gd').write_text(s,'utf8')

s=s.replace('a.weight=0.', '''a.rhythm=randf_range(.85,1.15)
		a.brace=randf_range(-.12,.12)
		a.draw_time=.08+(.165 if x>0 else (.32 if x<-2. else .03))
		a.weight=0.''').replace('if a.kind<2:a.flinch=1. if crit else .62','if a.kind<2:a.flinch=(.69 if crit else .32)*a.rhythm').replace('a.action*=exp(-dt*13.)','a.action*=exp(-dt*14.*a.rhythm)').replace('-.2-.08*w','-.2-.08*w').replace('-a.action*.2','-a.action*.18*a.rhythm').replace('+.17*(1-w)','+(.17+a.brace)*(1-w)').replace('-.17*(1-w)','-(.17+a.brace)*(1-w)').replace('(.16 if i else -.16)*(1-w)','(.16+a.brace if i else -.16-a.brace)*(1-w)').replace('if a.kind<2:a.action=1.','''if a.kind<2:
				if a.draw_time>0:
					a.draw_time-=dt
					continue
				a.action=1.
				a.draw_time=randf_range(.015,.097)''')
s=s.replace('leaf.vertex_color_use_as_albedo=true','leaf.vertex_color_use_as_albedo=true\n	leaf.vertex_color_is_srgb=true\n	leaf.roughness=.91')
s=s.replace('var d=Vector3(cos(i*TAU/7),.58,sin(i*TAU/7))','var angle=i*TAU/7.+p.x\n		var d=Vector3(cos(angle),sin(angle*3.)*.8,sin(angle))').replace('beam(p+d*.1,p+d*.78,COLORS[h],.035)','beam(p+d*.11,p+d*randf_range(.24,.57),Color("fff1ff") if h==1 else COLORS[h],.012)')
cut("func shock(a,b,c):","func bell_tick(dt):",'''var plasma_mat
func shock(a,b,c):
	if practice:return
	if not plasma_mat:
		plasma_mat=ShaderMaterial.new()
		plasma_mat.shader=load("res://plasma.gdshader")
	var ribbon=SurfaceTool.new()
	ribbon.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous=a
	var n=clampi(int(a.distance_to(b)*4.),6,24)
	for i in n:
		var next=a.lerp(b,(i+1.)/n)
		if i<n-1:next+=Vector3(randf_range(-.094,.094),randf_range(-.128,.128),randf_range(-.067,.067))
		stroke(ribbon,previous,next,.104)
		if i%6==3:
			var tip=next+Vector3(randf_range(-.36,.36),randf_range(-.27,.27),.14)
			stroke(ribbon,next,tip,.044)
			stroke(ribbon,tip,tip+(next-previous)*.85,.024)
		previous=next
	var arc=MeshInstance3D.new()
	arc.mesh=ribbon.commit()
	arc.material_override=plasma_mat
	arc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(arc)
	var tween=arc.create_tween()
	tween.tween_method(func(t):arc.set_instance_shader_parameter("strength",t),1.,0.,.26)
	tween.tween_callback(arc.queue_free)

func stroke(mesh,a,b,r):
	var span=(a-b).cross(cam.position-b).normalized()*r
	for v in [a-span,a+span,b+span,b+span,b-span,a-span]:
		mesh.set_uv(Vector2(.5+(.5 if (v-a).dot(span)>0 else -.5),0.))
		mesh.add_vertex(v)

''')
(base/'plasma.gdshader').write_text("""shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
instance uniform float strength=1.;
void fragment(){
 float t=abs(2.*UV.x-1.);
 ALBEDO=vec3(.39,.09,.96)*exp(-4.3*t)+vec3(.95,.85,1.)*(1.-smoothstep(.032,.15,t));
 ALPHA=strength*(1.-smoothstep(.74,1.,t));
}
""")
(base/'main.gd').write_text(s,'utf8')
