from pathlib import Path
import json
base=Path('../outputs/VesperGodot')
s=Path('stable31.gd').read_text('utf8').replace('Foundry 3.1','Crossroads 4.0')
def cut(a,b,c):
 global s
 i=s.index(a);s=s[:i]+c+s[s.index(b,i):]
def rep(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
rep('func _ready():','''var sens=1.
var wide=74.
var camera_rise=0.
var arm_offset=Vector2.ZERO
var dash_queue=0.
var stride_time=0.
var camera_roll=true
var quiet_frames=0
var eye_lift=0.
var detail_mode=false
func _ready():
	Input.use_accumulated_input=false''')
rep('progress.load("user://records.cfg")','''progress.load("user://records.cfg")
	sens=progress.get_value("handling","sens",1.)
	wide=progress.get_value("handling","wide",74.)
	camera_roll=progress.get_value("handling","roll",true)
	detail_mode=progress.get_value("handling","detail",false)''')
rep('var k=.00166*(1-.42*zoom)','var k=.00166*sens*(1.-(.61 if hero==2 else .32)*zoom)')
rep('if e.keycode==KEY_ENTER:play()','''if mode=="pause" and e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_F6,KEY_F7]:
				if e.keycode in [KEY_LEFT,KEY_RIGHT]:sens=clampf(sens+(.1 if e.keycode==KEY_RIGHT else -.1),.2,3.)
				if e.keycode in [KEY_UP,KEY_DOWN]:wide=clampf(wide+(2 if e.keycode==KEY_UP else -2),60,90)
				if e.keycode==KEY_F6:camera_roll=not camera_roll
				if e.keycode==KEY_F7:
					detail_mode=not detail_mode
					tune()
				for q in ["sens","wide","camera_roll","detail_mode"]:progress.set_value("handling",q,get(q))
				progress.save("user://records.cfg")
				return
			if e.keycode==KEY_ENTER:play()''')
rep('"handling","roll"','"handling","camera_roll"')
rep('"handling","detail"','"handling","detail_mode"')
rep('		rect(68,494,397,62,BLUE','''			plate(702,228,448,254,INK)
			label("HANDLING",733,266,21,GOLD)
			label("←  →     Mouse sensitivity       %.1f ×"%sens,733,307,18)
			label("↑   ↓      Vertical field of view    %d°"%int(wide),733,348,18)
			label("F6         Camera movement     "+("ON" if camera_roll else "OFF"),733,389,18)
			label("F7         Render preset              "+("DETAIL" if detail_mode else "SPEED"),733,430,18)
		rect(68,494,397,62,BLUE''')
rep('	dusk(env)','	dusk(env)\n	tune()')
s+="""
func tune():
	cam.environment.ssr_enabled=detail_mode
	cam.environment.ssao_enabled=detail_mode
	get_viewport().msaa_3d=Viewport.MSAA_2X if detail_mode else Viewport.MSAA_DISABLED
	get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED if detail_mode else Viewport.SCREEN_SPACE_AA_FXAA
	for light in get_children():
		if light is DirectionalLight3D and light.shadow_enabled:
			light.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			light.directional_shadow_max_distance=36 if detail_mode else 23
"""
rep('cam.fov=70','cam.fov=wide')
rep('70.-(40. if hero==2 else 22.)*zoom+dash*39+rush_fx*(1.-zoom)','wide-(wide-30. if hero==2 else 22.)*zoom+(.37*rush_fx+dash*13.)*(1.-zoom)*float(camera_roll)')
rep('var bob=visual_step*(1.-zoom*.84)','''var bob=visual_step*(1.-zoom*.84)
	var lateral=locomotion.dot(cam.basis.x)
	var weight=Vector2(clampf(-lateral*.0017,-.02,.02),clampf(-vy*.0028,-.028,.025))
	arm_offset=arm_offset.lerp(weight*(1.-zoom*.94),1.-exp(-dt*12.))''')
rep('.006*sin(walk)*bob+sway.x','.01*sin(walk)*bob+sway.x+arm_offset.x')
rep('.004*cos(walk*2)*bob+sway.y','.007*cos(walk*2)*bob+sway.y+arm_offset.y')
rep('-.04*dir.x','+arm_offset.x*2.7')
rep('func reset_motion():','''func reset_motion():
	dash_queue=0.
	arm_offset=Vector2.ZERO
	camera_rise=0.
	stride_time=0.''')
cut('			KEY_SHIFT:\n','			KEY_R:reload()','''			KEY_SHIFT:dash_queue=.16
''')
rep('var crouched=Input.is_physical_key_pressed(KEY_C)','''if dash_queue>0:
		dash_queue=maxf(0.,dash_queue-dt)
		if cooldown[0]<=.015 and (air_dash or grounded):
			dash_queue=0.
			air_dash=grounded
			dash=.18
			slide=0.
			dash_dir=wish if wish.length()>.1 else Vector3.FORWARD.rotated(Vector3.UP,cam.rotation.y)
			cooldown[0]=1.36 if 6 in bag else 2.15
			sfx(240,.23)
	var crouched=Input.is_physical_key_pressed(KEY_C)''')
rep('cooldown[0]/2.8','cooldown[0]/2.15')
rep('var speed=(9. if hero==1 else 7.65)','var speed=(9.4 if hero==1 else 8.25)')
rep('slide_wait<=0 and locomotion.length()>4.2','slide_wait<=0 and dash<=0 and locomotion.length()>3.25')
rep('slide=.69','slide=.68')
cut('		slide_velocity=slide_velocity.move_toward','	if jump_buffer>0:', '''		var slide_speed=move_toward(slide_velocity.length(),speed*.78,dt*11.)
		if wish.dot(slide_velocity)<-2.:
			slide=0.
			slide_velocity*=.28
		elif wish.length_squared()>.1:
			slide_velocity=slide_velocity.normalized().lerp(wish,1.-exp(-dt*5.7)).normalized()
		locomotion=slide_velocity.normalized()*slide_speed if slide>0 else slide_velocity
		slide_velocity=locomotion
	elif grounded:
		var accel=113. if wish.length_squared()>.01 else 102.
		if locomotion.dot(wish)<0:accel=167.
		var speed_left=locomotion.length()-speed
		if speed_left>0 and wish.dot(locomotion)>speed*.8:
			accel=21.
		locomotion=locomotion.move_toward(wish*speed,accel*dt)
	elif wish.length_squared()>.1:
		var retained=maxf(speed,locomotion.length()-dt*1.95)
		var force=55. if wish.dot(locomotion)>0 else 69.
		locomotion=locomotion.move_toward(wish*retained,dt*force)
	else:
		locomotion=locomotion.move_toward(Vector3.ZERO,dt*12.)
''')
rep('move=dash_dir*(14.+32.*ratio)','''if wish.length()>.1 and wish.dot(dash_dir)>.0:dash_dir=dash_dir.lerp(wish,1.-exp(-dt*7.)).normalized()
		move=dash_dir*(12.+25.*sin(PI*(.1+.77*ratio)))''')
rep('cam.rotation.z=bank_angle*(1.-zoom)','cam.rotation.z=bank_angle*(1.-zoom)*.54 if camera_roll else 0.')
rep('.015*sin(2*walk)*visual_step*(1.-zoom)', '.008*sin(2*walk)*visual_step*(1.-zoom)*float(camera_roll)')
rep('cam.position=foot+Vector3.UP*','''camera_rise=lerpf(camera_rise,clampf(vy*.008,-.09,.07),1.-exp(-dt*15.))
	cam.position=foot+Vector3.UP*''')
rep('1.55-landing-low*.65','1.55-landing*.69-low*.54-camera_rise')
rep('rush_fx=lerpf','rush_fx=lerpf')
rep('if want_vault<.215 and','if want_vault<.25 and')
rep('var p=vault_from.lerp(vault_to,smoothstep(.47,1.,t))','var p=vault_from.lerp(vault_to,smoothstep(.32,1.,t))')
rep('if abs(ledge.x)>10.16','if abs(ledge.x)>34.5')
rep('if angle','if angle') if False else None
(base/'main.gd').write_text(s,'utf8')


d=json.loads(Path("street31.json").read_text())
street=[]
for mesh,mat,m in d["models"]["street"]:
 x,y,z=m[12:15]
 if mat=='11':
  m[0]=74
  street.append([mesh,mat,m])
  continue
 if abs(x)>=9.7 and abs(x)<20:
  k=1 if x>0 else -1
  if abs(z)<=44:
   alt=m[:]
   alt[12]+=24*k
   street.append([mesh,mat,alt])
  if min(abs(z-j) for j in [-24,0,24])<3.965:continue
  if abs(x)<12 and abs(z)<=44:
   mirror=m[:]
   mirror[12]=30*k-x
   mirror[14]=-z
   for i in [0,2,4,6,8,10]:mirror[i]=-m[i]
   street.append([mesh,mat,mirror])
 if abs(x)>19.1 and y<12:continue
 street.append([mesh,mat,m])
d["models"]["street"]=street
(base/'art.json').write_text(json.dumps(d,separators=(',',':')))
rep('solid(Vector3(0,-.5,0),Vector3(26,1,100))','solid(Vector3(0,-.5,0),Vector3(74,1,100))\n	crossroads()')
rep('solid(Vector3(k*11,5,0),Vector3(.88,11,100))','solid(Vector3(k*35,5,0),Vector3(.88,11,100))')
rep('Vector3(0,5,k*43),Vector3(26,11,1.4)','Vector3(0,5,k*43),Vector3(74,11,1.4)')
rep('for b in cover:\n		var building','''for k in [-1,1]:
		for z in [-16,16,-32,32]:cover.append(Vector3(k*(23 if z>0 else 31),1,z))
	for b in cover:
		var building''')
rep('func clear_path(a,b):','''func clear_path(a,b):
	if maxf(absf(a.x),absf(b.x))>10.4:
		for wall in blocks:
			if wall.intersects_segment(a,b)!=null:return false''')
rep('	var length=65.','''	var length=65.
	for wall in blocks:
		var cut_hit=wall.intersects_segment(o,o+dir*length)
		if cut_hit!=null:length=o.distance_to(cut_hit)''')
rep('if abs(p.x)>7.32 else 0.', 'if abs(p.x)>7.32 and abs(p.x)<10.55 else 0.')
rep('func spawn(side,kind,x,z):','func spawn(side,kind,x,z,ward=0):')
rep('from_blender("Hex" if kind else "Watch",self)','from_blender(("Oracle" if ward<0 else "Kiln") if ward else ("Hex" if kind else ("Lancer" if absf(x)>2 and x*side>0 else "Watch")),self)')
rep('var a={"brand":0.', 'var a={"ward":ward,"brand":0.')
rep('	if kind<2:\n		var sk','''	if ward:
		a.hp=420 if ward<0 else 625
		a.max=a.hp
		a.y=1.38
	if kind<2:
		var sk''')
rep('	spawn(-1,1,1,-14)','''	spawn(-1,1,1,-14)
	for i in 2:
		control[i]=0.
		holds[i]=0.
		guards[i]=spawn(-1,1,27*signs[i],-4,signs[i])''')
rep('if a.kind==1:a.back=elapsed+7','if a.kind==1:a.back=elapsed+(7 if not a.ward else 99999)')
rep('if a.kind==1 and elapsed<a.back:continue','if a.ward:continue\n			if a.kind==1 and elapsed<a.back:continue')
rep('		if a.kind<2:\n			var moving','''		if a.ward:
			var center=27.*a.ward
			var desired=Vector3(center+sin(elapsed*1.12)*2.65,0,-3.3+cos(elapsed*.92)*2.2)
			if victim:
				var aim=pos(victim)-pos(a)
				a.node.rotation.y=lerp_angle(a.node.rotation.y,atan2(aim.x,aim.z),1.-exp(-dt*9.))
				if nearest>10:desired.z=clampf(victim.node.position.z,-11.,11.)
			else:a.node.rotation.y=lerp_angle(a.node.rotation.y,0.,1.-exp(-dt*2.))
			if spell_mode!="nova" or a.node.position.distance_to(spell_spot)>7:a.node.position=a.node.position.move_toward(desired,dt*(4.7 if a.ward<0 else 2.85))
			pose_guard(a,true,dt)
		elif a.kind<2:
			var moving''')
rep('launch_bolt(origin,end-Vector3.UP*.31,amount,a.kind!=0 or a.role==2)','''launch_bolt(origin,end-Vector3.UP*.31,amount,a.kind!=0 or a.role==2)
				if a.ward==1:
					a.cd=1.29
					for j in [-1,1]:launch_bolt(origin,end+Vector3(j*1.35,-.62,0),21,false)
				elif a.ward==-1:a.cd=.61''')
rep('func lane_tick(dt):','func lane_tick(dt):\n	ward_tick(dt)')
rep('func lane_ui():','func lane_ui():\n	city_map()')
rep('if kind:label("HEX" if kind==1 else', 'if kind:label(("HEX" if not a.ward else ("ORACLE" if a.ward<0 else "KILN")) if kind==1 else')
rep('if not assisted:', 'if not assisted and holds[1]<=0:')
rep('var ally=escort(objective)','var ally=escort(objective)!=null or holds[1]>0')
rep('if a.kind!=1 or a.side>0','if a.ward or a.kind!=1 or a.side>0')
rep('if abs(p.x)<3.42','if abs(p.x-a.ward*27.)<3.42')
rep('if 7 in bag:hp=min(maximum,hp+dt*7)','if 7 in bag:hp=min(maximum,hp+dt*7)\n	if holds[0]>0:hp=min(maximum,hp+dt*12)')
rep('if elapsed<3 and notice','if elapsed<3 and notice')
rep('if wave>=[12,9,6]', '''if holds[1]>0:
		var automaton=spawn(1,0,1.3,25)
		automaton.hp=395
		automaton.max=395
		automaton.y=1.32
		automaton.node.scale=Vector3.ONE*1.32
	if wave>=[12,9,6]''')
rep('func tune():','func tune():')
rep("	var grounded=motor.is_on_floor()", """	var grounded=motor.is_on_floor()
	if grounded and spring_time<=0:
		for pad in lifts:
			if motor.position.distance_to(pad)<1.36:
				vy=15.85
				spring_time=.82
				slide=0.
				grounded=false
				jumps=1
				sfx(303,.14)
				break""")
s+=Path("cross.gd").read_text("utf8")
(base/'main.gd').write_text(s,'utf8')

for mesh,mat,m in street:
 if abs(abs(m[12])-6.86)<.28 and m[14] in (-24,0,24) and m[13]<5.1 and mat not in ("12","11") and abs(m[10])<8:m[14]+=2.97
(base/'art.json').write_text(json.dumps(d,separators=(',',':')))
rep('Vector3(k*6.86,1.87,z)','Vector3(k*6.86,1.87,z+(2.97 if z in [-24,0,24] else 0))')
for y in ["3.7","4.11"]:rep('Vector3(side*6.86,'+y+',i*8)','Vector3(side*6.86,'+y+',i*8+(2.97 if i in [-3,0,3] else 0))')
rep('p.x=clamp(p.x,-10.,10.)','p.x=clamp(p.x,-34.,34.)')
rep('a.node.position.x=clamp(a.node.position.x,-3.22,3.22)','a.node.position.x=clamp(a.node.position.x,a.ward*27.-3.22,a.ward*27.+3.22)')
rep('if kind>=2 and target(-1)!=a:continue','if kind>=2 and (target(-1)!=a or abs(cam.position.x)>10.4):continue')
rep('if a.kind==1:\n				a.node.position=Vector3(0,0,-10)','if a.kind==1 and not a.ward:\n				a.node.position=Vector3(0,0,-10)')
rep('plate(440,145,400,34,INK)\n			label(names[i]+"   /   "+txt,440,168,16,c,400)','''plate(26,281,168,55,INK)
			label(names[i],26,301,15,c,168)
			label(txt,26,323,13,CREAM,168)''')
rep('contact(node,1.35,1.06,.049)','contact(node,1.9 if ward else 1.35,1.65 if ward else 1.06,.049)')
rep('	var circle=hoop(Vector3(center', '''	decorate(center,k,col)
		var circle=hoop(Vector3(center''')
rep('Vector3(3.82,.01,21.)','Vector3(3.82,.01,21.),Vector3(30.7,.01,7.8),Vector3(23.,.01,-8.),Vector3(24.,.01,18.)')
rep('for cluster in 94:', 'for cluster in 158:')
rep('		for j in dice.randi_range(5,24):','		if cluster>=94:base.x+=sign_x*26.\n		for j in dice.randi_range(5,24):')
rep('if elapsed<3 and notice','if abs(cam.position.x)<10. and elapsed<3 and notice')
rep('	var mid=Vector2(94,187)','''	var mid=Vector2(94,187)''')
rep('func ward_tick(dt):','''var jump_lights=[]
func ward_tick(dt):
	for i in jump_lights.size():
		var lamp=jump_lights[i]
		var phase=fmod(elapsed*1.14+i*.5,1.)
		lamp.position.y=.065+phase*.75
		lamp.scale=Vector3.ONE*(1.15-phase*.6)
		lamp.visible=phase<.94 and lamp.position.distance_squared_to(cam.position)<360.''')
rep('lifts.append(at)','''lifts.append(at)
				for m in 2:jump_lights.append(hoop(at,col))''')
rep('var eye_lift=0.', 'var glide=0.\nvar glide_side=0.')
rep('func reset_motion():','func reset_motion():\n	glide=0.\n	glide_side=0.\n	spring_time=0.')
rep('		air_dash=true\n		grace=.112','		air_dash=true\n		glide=.77\n		grace=.112')
rep('	var move=locomotion','''	var skate=0.
	if not grounded and glide>0. and spring<=0 and motor.is_on_wall() and Input.is_physical_key_pressed(KEY_SPACE) and dash<=0:
		var normal=motor.get_wall_normal()
		var tangent=wish.slide(normal)
		if abs(normal.y)<.13 and tangent.length()>.47 and wish.dot(normal)<-.06 and vy<4.2:
			glide-=dt
			skate=normal.dot(cam.basis.x)
			vy=maxf(vy,-1.05)
			locomotion=locomotion.lerp(tangent.normalized()*11.-normal*1.7,1.-exp(-dt*15.))
	glide_side=lerpf(glide_side,skate,1.-exp(-dt*9.))
	var move=locomotion''')
rep('cam.rotation.z=bank_angle*(1.-zoom)*.54','cam.rotation.z=(bank_angle*.54+glide_side*.072)*(1.-zoom)')
rep('				spring=.36','				spring=.36\n				glide=0.')
rep('if want_vault<.25 and','if want_vault<.25 and (not motor.is_on_wall() or wish.dot(motor.get_wall_normal())<-.26) and')
rep('var quiet_frames=0','var last_gait=0.')
rep('var stride_time=0.','var stride_time=0.')
rep('if a.ward:continue','if a.ward:continue')
s+="""
func decorate(center,k,col):
	var stage=SurfaceTool.new()
	stage.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in [-29,-10,10,29]:
		var apex=Vector3(center,6.6,z)
		for j in range(-9,10):
			var u=float(j)/9.
			var p=apex+Vector3(u*7.65,1.85*u*u,u*1.24)
			var next=u+.111
			var q=apex+Vector3(next*7.65,1.85*next*next,next*1.24)
			if j<9:
				for v in [p,q,q+Vector3.UP*.035,q+Vector3.UP*.035,p+Vector3.UP*.035,p]:
					stage.set_color(Color("322438"))
					stage.add_vertex(v)
			if j%2==0:continue
			var l=p-Vector3(.34,0,.06)
			var r=p+Vector3(.34,0,.06)
			var end=p+Vector3(0,-1.17 if j%3 else -.77,.14)
			for v in [l,r,end]:
				stage.set_color(col if j%3 else GOLD)
				stage.add_vertex(v)
			for v in [l.lerp(end,.16),r.lerp(end,.16),end.lerp(p,.37)]:
				stage.set_color(Color("291b38") if k<0 else Color("632530"))
				stage.add_vertex(v+Vector3(0,0,.012))
	for j in [-1,1]:
		for z in range(-34,35,3):
			var p=Vector3(center+3.55*j,.016,z)
			for v in [Vector3(-.045,0,-.8),Vector3(.045,0,-.8),Vector3(.045,0,.8),Vector3(.045,0,.8),Vector3(-.045,0,.8),Vector3(-.045,0,-.8)]:
				stage.set_color(col.darkened(.35))
				stage.add_vertex(v+p)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo=true
	m.vertex_color_is_srgb=true
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	var deco=MeshInstance3D.new()
	deco.mesh=stage.commit()
	deco.material_override=m
	add_child(deco)
	for r in [2.4,2.52,4.24]:
		var band=hoop(Vector3(center,.04,0),col.darkened(.35))
		band.scale=Vector3.ONE*r
	for j in 12:
		var ang=TAU*j/12.
		var dir=Vector3(sin(ang),0,cos(ang))
		var rune=detail(self,Vector3(center,.042,0)+dir*3.35,Vector3(.11,.014,1. if j%3==0 else .39),col,0,0,true)
		rune.rotation.y=ang
	for j in range(-3,4):
		var spot=Vector3(center+5.73*k,5.6+j*.125,12*k+j*1.21)
		if k>0:
			detail(self,spot,Vector3(.62,2.+j*.22,.62),Color("553532"),0,1)
			detail(self,spot+Vector3.UP*(.88+j*.11),Vector3(.61,.116,.61),col,0,1,true)
		else:
			var wheel=hoop(spot,col)
			wheel.rotation.x=PI/2
			wheel.rotation.y=PI/2
			wheel.scale=Vector3.ONE*(.64+.13*cos(j))
			detail(self,spot,Vector3(.26,.26,.26),GOLD,0,2,true)
"""
(base/'main.gd').write_text(s,'utf8')
