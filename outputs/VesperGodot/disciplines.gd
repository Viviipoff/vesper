extends RefCounted

var g
var zones=[]
var history=[]
var sample=0.
var airborne=false
var wait_air=0.
var tint
var ultimate=0.
var duration=0.
var trail=0.
var trail_next=0.
var missiles=[]

func reset(game):
	g=game
	for shot in missiles:shot.node.queue_free()
	missiles.clear()
	for z in zones:
		if is_instance_valid(z.node):z.node.queue_free()
	zones.clear()
	history.clear()
	airborne=false
	sample=0.
	ultimate=0.
	trail=0.
	tint=g.COLORS[g.hero]

func floor_pos():
	return g.motor.position+Vector3.UP*.1

func burst(p,c,n=32,power=5.,lift=.34):
	if g.practice:return
	var fx=GPUParticles3D.new()
	fx.amount=n
	fx.one_shot=true
	fx.explosiveness=.98
	fx.lifetime=.79
	fx.visibility_aabb=AABB(Vector3(-12,-12,-12),Vector3.ONE*24)
	var pm=ParticleProcessMaterial.new()
	pm.direction=Vector3.UP
	pm.spread=78.
	pm.initial_velocity_min=power*.36
	pm.initial_velocity_max=power
	pm.gravity=Vector3(0,-12.*lift,0)
	pm.scale_min=.42
	pm.scale_max=1.5
	pm.particle_flag_align_y=true
	var gradient=Gradient.new()
	gradient.colors=PackedColorArray([Color(1.,.98,.83),c,Color(c.r,c.g,c.b,0.)])
	gradient.offsets=PackedFloat32Array([0.,.25,1.])
	var ramp=GradientTexture1D.new()
	ramp.gradient=gradient
	pm.color_ramp=ramp
	var mesh=QuadMesh.new()
	mesh.size=Vector2(.052,.24)
	var m=ShaderMaterial.new()
	m.shader=preload("res://mote.gdshader")
	mesh.material=m
	fx.draw_pass_1=mesh
	fx.process_material=pm
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(fx)
	fx.position=p
	fx.finished.connect(fx.queue_free)
	fx.emitting=true

func dome(node,r,h,style):
	var orb=MeshInstance3D.new()
	orb.mesh=SphereMesh.new()
	orb.mesh.radial_segments=40
	orb.mesh.rings=18
	orb.scale=Vector3(r*2,h,r*2)
	orb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m=ShaderMaterial.new()
	m.shader=preload("res://aura.gdshader")
	m.set_shader_parameter("tint",tint)
	m.set_shader_parameter("style",float(style))
	orb.material_override=m
	node.add_child(orb)
	return orb

func zone(kind,p,r,life):
	var node=Node3D.new()
	g.add_child(node)
	node.position=p
	var z={"node":node,"type":kind,"r":r,"life":life,"age":0.,"next":0.,"pieces":[],"to":p,"from":p,"dir":-g.cam.basis.z}
	z.dir.y=0.
	z.dir=z.dir.normalized()
	zones.append(z)
	if kind not in ["orbital","bomb","orbit","echo","march"]:
		var seal=g.seal(p,tint,1.)
		seal.reparent(node)
		seal.scale=Vector3.ONE*r
		node.scale=Vector3.ONE*.15
		node.create_tween().tween_property(node,"scale",Vector3.ONE,.31).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	match kind:
		"turret","battery":
			var count=3 if kind=="battery" else 1
			for i in count:
				var pivot=Node3D.new()
				node.add_child(pivot)
				z.pieces.append(pivot)
				var gun=g.from_blender("Field3",pivot)
				for piece in gun.get_children():
					if piece.name.begins_with("Grip") or piece.name.begins_with("Bracer"):piece.hide()
				gun.scale=Vector3.ONE*1.56
				g.detail(pivot,Vector3.ZERO,Vector3(.52,.46,.58),Color("383b3c"),0.,2)
				g.detail(pivot,Vector3(0,.14,-.27),Vector3(.22,.067,.095),tint,0.,0,true)
			if count==1:
				g.detail(node,Vector3.UP*.57,Vector3(.23,1.14,.23),Color("434548"),0.,1)
				for i in 3:
					var v=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/3)
					var leg=g.detail(node,v*.27+Vector3.UP*.25,Vector3(.085,.72,.084),Color("716359"))
					leg.rotation=Vector3(0,i*TAU/3,.88)
			else:dome(node,2.4,1.7,2)
		"mine":
			g.detail(node,Vector3.UP*.26,Vector3(.77,.54,.77),Color("383537"),0.,1)
			dome(node,.71,1.,2)
		"echo":
			var ghost=g.from_blender("Runner",node)
			ghost.rotation.y=g.cam.rotation.y+PI
			for child in ghost.find_children("*","MeshInstance3D",true,false):
				var coat=StandardMaterial3D.new()
				coat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				coat.albedo_color=Color(tint,.56)
				coat.emission_enabled=true
				coat.emission=tint*.42
				child.material_override=coat
			dome(node,1.,2.2,0)
		"still":dome(node,r,r,2)
		"grove","roots","frost","wall":
			var ice=kind in ["frost","wall"]
			var count=13 if kind=="wall" else 28
			for i in count:
				var ang=i*TAU/count
				var offset=Vector3(cos(ang),0,sin(ang))*r*(.8+.17*sin(i*7.))
				var h=1.+.73*sin(i*3.4)
				if kind=="wall":
					offset=z.dir.cross(Vector3.UP)*(i-6)*.58
					h=2.8+.48*sin(i*3.4)
				var rock=g.detail(node,offset+Vector3.UP*h*.48,Vector3(.76 if kind=="wall" else .19,h,.46 if ice else .17),tint.darkened(.29),sin(ang*3.)*.28,1)
				rock.mesh.top_radius=.023
				rock.mesh.radial_segments=5
				rock.material_override.roughness=.24
				if ice:
					var frozen=ShaderMaterial.new()
					frozen.shader=preload("res://quartz.gdshader")
					rock.material_override=frozen
					rock.rotation.y=ang
					rock.rotation.x=sin(i*1.381)*.17
					rock.mesh.top_radius=.13
					rock.mesh.bottom_radius=.41
				else:
					for k in [-1,1]:
						g.detail(node,offset+Vector3(k*.16,h*.73,0),Vector3(.16,.58,.13),tint,k*-.83,2)
			if kind in ["grove","frost"]:dome(node,r,3.8,0)
		"ember","blaze":
			dome(node,r,2.45,1)
			for j in 12:
				var pylon=MeshInstance3D.new()
				var flame=QuadMesh.new()
				flame.size=Vector2(1.47,1.1+.65*sin(17.*j))
				pylon.mesh=flame
				pylon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				pylon.position=Vector3(cos(j*2.4)*r*.77,flame.size.y*.48,sin(j*2.4)*r*.77)
				var fire=ShaderMaterial.new()
				fire.shader=preload("res://flame.gdshader")
				pylon.material_override=fire
				node.add_child(pylon)
		"bomb":
			g.detail(node,Vector3.ZERO,Vector3.ONE*.34,tint,0.,2,true)
			dome(node,.35,.47,1)
		"orbit","orbital":
			for i in 3:
				var moon=g.detail(node,Vector3.ZERO,Vector3.ONE*(.53 if kind=="orbital" else .28),Color("584637"),0.,2)
				g.detail(moon,Vector3.ZERO,Vector3(1.13,.14,1.13),tint,PI*.24,1,true)
				z.pieces.append(moon)
		"flag","march":
			g.detail(node,Vector3.UP*1.7,Vector3(.072,3.5,.072),Color("66513a"),0.,1)
			for i in 10:
				var cloth=g.detail(node,Vector3(.08+i*.13,2.77,0),Vector3(.142,.96-.02*i,.037),tint.darkened(.13))
				z.pieces.append(cloth)
			g.detail(node,Vector3.UP*3.5,Vector3(.17,.33,.17),g.GOLD,0.,2,true)
	burst(p,tint,24,4.)
	return z

func cast(i):
	if i<3 and g.cooldown[i]>0:return
	if i==3:
		if ultimate>0:return
		if g.charge<100:
			g.message("DEAL DAMAGE TO CHARGE YOUR ULTIMATE")
			return
		g.charge=32. if g.variant[2] else 0.
		duration=[9.,5.,9.,5.,6.,8.,12.,9.][g.hero-3]*(1.4 if g.skills[2] else 1.)
		ultimate=duration
		g.message(g.kit[8].to_upper())
	else:
		g.cooldown[i]=(7. if i==1 else 12.)*(.7 if g.skills[i-1] else 1.)*(.75 if 9 in g.bag else 1.)
		if i==2 and g.variant[1]:g.cooldown[0]=0.
	var p=g.destination(24. if g.variant[0] and i==1 else 18.)
	var here=floor_pos()
	var forward=-g.cam.basis.z
	forward.y=0.
	forward=forward.normalized()
	g.sfx([0,533,642,99][i],.32)
	match g.hero:
		3:
			if i==1:zone("turret",p,1.45,10.)
			elif i==2:zone("mine",p,5.,9.)
			else:zone("battery",p,3.,duration)
		4:
			if i==1:zone("echo",p,12.,5.)
			elif i==2:
				if history.is_empty():
					g.cooldown[2]=0.
					return
				var frame=history.front()
				g.shock(g.cam.position,frame[0],tint)
				burst(here,tint)
				g.cam.position=frame[0]
				g.warp_camera()
				g.hp=maxf(g.hp,frame[1])
				g.ammo=maxi(g.ammo,frame[2])
				history.clear()
			else:zone("still",p,9.,duration)
		5:
			if i==1:zone("roots",p,4.7,3.2)
			elif i==2:
				var gained=32.
				for a in g.units.duplicate():
					if g.can_hit(a) and a.kind<2 and a.brand>0 and g.pos(a).distance_to(g.cam.position)<26:
						g.shock(g.pos(a),g.cam.position,tint)
						g.damage(a,93*g.amp(),true)
						gained+=44.
				g.hp=minf(g.maximum,g.hp+gained)
				burst(here,tint,36)
			else:zone("grove",p,8.,duration)
		6:
			if i==1:
				var bomb=zone("bomb",g.cam.position+forward*.42,4.3,.74)
				bomb.to=p
			elif i==2:
				g.vy=13.
				g.locomotion=forward*15.
				airborne=true
				wait_air=.26
				burst(here,tint,60,8.)
			else:zone("blaze",here,4.8,duration)
		7:
			if i==1:zone("wall",here+forward*(8. if g.variant[0] else 4.),4.,5.)
			elif i==2:
				g.dash_dir=forward
				g.dash=.18
				trail=1.6
				trail_next=0.
				g.shield=1.2
			else:zone("frost",p,8.5,duration)
		8:
			if i==1:zone("orbit",here,3.2,10. if g.variant[0] else 6.)
			elif i==2:
				g.cooldown[0]=0.
				g.boost=3.6
				g.ammo=g.capacity()
				g.reload_time=0.
			else:zone("orbital",here,5.,duration)
		10:
			if i==1:
				for a in g.units:
					if g.can_hit(a) and g.pos(a).distance_to(g.cam.position)<(42 if g.variant[0] else 36) and g.clear_path(g.cam.position,g.pos(a)):
						a.brand=6.
				g.pulse(here,19.,tint,.65)
			elif i==2:
				g.jets=g.jet_max
				g.fuel_clock=0.
				g.reload_time=0.
				g.ammo=g.capacity()
			else:
				g.boost=duration
		9:
			if i==1:reinforce(2 if g.variant[0] else 1)
			elif i==2:zone("flag",here+forward*2.5,7.,9.)
			else:
				reinforce(4)
				zone("march",here,8.,duration)
				g.shield=2.
	if i==3:
		burst(p,tint,72,8.)
		g.pulse(here,8.,tint,.56)

func reinforce(count):
	for i in count:
		var x=[-1.6,1.6,-2.8,2.8][i]
		var a=g.spawn(1,0,x,clampf(g.cam.position.z+2.+i,-29.,32.))
		if g.campaign or g.expedition:a.node.position=g.motor.position+Vector3(x,0,1)
		a.hp=270 if count<=2 else 405
		a.max=a.hp
		a.cd=.06
		if count>2:
			a.node.scale=Vector3.ONE*1.27
			a.y=1.32
		burst(a.node.position,tint)

func stopped(p):
	for z in zones:
		if z.type=="still" and p.distance_squared_to(z.node.position)<z.r*z.r:return true
	return false

func intercept(start,end):
	for z in zones:
		if z.type!="wall":continue
		var p=z.node.position
		var delta=end-p
		if abs(delta.dot(z.dir))<.55 and abs(delta.dot(z.dir.cross(Vector3.UP)))<4. and abs(delta.y-1.4)<1.65:
			burst(end,tint,6,2.)
			return true
	return false

func distract(a,dt):
	if a.side>0 or a.kind>=2:return false
	for z in zones:
		if z.type!="echo" or a.node.position.distance_to(z.node.position)>z.r:continue
		var point=z.node.position+Vector3.UP*1.3
		if not g.clear_path(g.pos(a),point):continue
		a.node.rotation.y=atan2(point.x-a.node.position.x,point.z-a.node.position.z)
		a.cd-=dt
		if a.cd<=0:
			g.beam(g.pos(a),point,g.RED,.025)
			a.cd=.67
			a.action=1.
		return true
	return false

func on_hit(a):
	if g.hero==7 and a.brand>0 and a.kind<2:
		a.brand=0.
		burst(g.pos(a),tint,28,6.)
		g.damage(a,79.*g.amp(),true)
		g.pulse(a.node.position+Vector3.UP*.1,2.5,tint)

func nearest(p,r):
	var found=null
	for a in g.units:
		if not g.can_hit(a):continue
		var d=g.pos(a).distance_to(p)
		if d<r and g.clear_path(p,g.pos(a)):
			found=a
			r=d
	return found

func blast(p,r,damage,stun):
	burst(p,tint,65,8.)
	g.pulse(p,r,tint,.44)
	for a in g.units.duplicate():
		if not g.can_hit(a) or a.node.position.distance_to(p)>r:continue
		if a.kind<2:a.stun=maxf(a.stun,stun)
		g.damage(a,damage*g.amp(),true)

func tick(dt):
	if g.hero<3:return
	move_missiles(dt)
	if g.dead>0:
		airborne=false
		history.clear()
		trail=0.
	ultimate=maxf(0.,ultimate-dt)
	if g.hero==4 and g.dead<=0:
		sample-=dt
		if sample<=0:
			history.append([g.cam.position,g.hp,g.ammo])
			if history.size()>31:history.pop_front()
			sample=.1
	if airborne:
		wait_air-=dt
		if wait_air<=0 and g.motor.is_on_floor():
			airborne=false
			blast(floor_pos(),6.,145.,1.4)
	if trail>0.:
		trail-=dt
		trail_next-=dt
		if trail_next<=0:
			trail_next=.19
			zone("ice",floor_pos(),1.9,2.6)
	for z in zones.duplicate():
		z.age+=dt
		z.life-=dt
		z.next-=dt
		var p=z.node.position
		if z.type=="bomb":
			var t=clampf(z.age/.74,0.,1.)
			z.node.position=z.from.lerp(z.to,t)+Vector3.UP*4.*sin(PI*t)
			if z.life<=0:
				blast(z.to,4.3,96.,.4)
				zone("ember",z.to,4.3,4.)
		if z.type=="blaze":
			z.node.position=z.from+z.dir*minf(31.,z.age*7.)
			if z.next<=0 and z.age<4.4:zone("ember",z.node.position,3.6,1.1)
		if z.type in ["orbit","orbital","march"]:
			z.node.position=floor_pos()
			if z.type=="march":z.node.position+=g.cam.basis.z*1.35
		if z.type in ["turret","battery","orbit","orbital"]:
			for j in z.pieces.size():
				var part=z.pieces[j]
				var a=z.age*(2.45 if z.type=="orbit" else 1.48)+j*TAU/3.
				part.position=Vector3(0,1.1,0) if z.type=="turret" else Vector3(cos(a)*z.r,1.6+.38*sin(2.*a),sin(a)*z.r)
				var target=nearest(part.global_position,2.1 if z.type=="orbit" else 18.)
				if target:
					var hit=g.pos(target)
					if part.global_position.distance_to(hit)>.02:part.look_at(hit,Vector3.RIGHT if abs(part.global_position.direction_to(hit).y)>.98 else Vector3.UP)
					if z.next<=0:
						if z.type=="orbital":
							g.pillar(hit,tint,.28)
							burst(hit,tint,12)
						elif z.type=="orbit":burst(hit,tint,9)
						else:g.beam(part.global_position,hit,tint,.035)
						g.damage(target,([26.,18.,39.,41.][["turret","battery","orbit","orbital"].find(z.type)])*g.amp(),true)
		if z.type in ["flag","march"]:
			for j in z.pieces.size():z.pieces[j].position.z=.17*sin(z.age*4.-j*.51)*j*.1
		if z.next<=0:
			z.next=.39 if z.type!="orbital" else .68
			affect(z)
		if z.life<=0 or (g.dead>0 and z.type in ["orbit","orbital","march"]):
			z.node.queue_free()
			zones.erase(z)

func affect(z):
	var p=z.node.position
	if z.type in ["grove","flag","march"] and g.dead<=0 and p.distance_to(g.cam.position)<z.r:
		g.hp=minf(g.maximum,g.hp+11.)
	if z.type in ["grove","blaze","ember","frost"]:burst(p,tint,16,6.)
	if z.type=="mine" and z.age>.5 and nearest(p,5.):
		for a in g.units:
			if g.can_hit(a) and a.kind<2 and g.pos(a).distance_to(p)<5. and g.clear_path(g.pos(a),p):
				a.node.position=a.node.position.lerp(Vector3(p.x,0,p.z),.66)
		blast(p,5.,115.,1.2)
		z.life=0.
	if z.type not in ["roots","grove","frost","ice","flag","march","ember","blaze","still"]:return
	for a in g.units.duplicate():
		if a.hp<=0 or a.node.position.distance_to(p)>z.r:continue
		if a.side>0:
			if a.kind<2 and z.type in ["grove","flag","march"]:
				a.hp=minf(a.max,a.hp+21.)
				a.cd-=.14
			continue
		if not g.can_hit(a):continue
		if a.kind<2 and z.type in ["roots","grove","frost","ice","still"]:
			a.stun=maxf(a.stun,.49)
			if z.type!="still":a.brand=1.5
		if z.type in ["flag","march","still"]:continue
		g.damage(a,{"roots":12.,"grove":21.,"frost":15.,"ice":8.,"ember":14.,"blaze":32.}[z.type]*g.amp(),true)

func launch(origin,dir,powered):
	var bow=g.hero==5
	var node=Node3D.new()
	g.add_child(node)
	node.position=origin
	node.look_at(origin+dir,Vector3.RIGHT if abs(dir.y)>.99 else Vector3.UP)
	g.detail(node,Vector3.ZERO,Vector3(.028,.028,.79) if bow else Vector3(.21,.21,.38),tint,0.,0 if bow else 2,true)
	if bow:
		for i in 3:
			g.detail(node,Vector3(0,0,.26),Vector3(.015,.13,.21),Color("c4d397"),i*PI/3.)
	else:
		dome(node,.18,.26,1)
		var fire=OmniLight3D.new()
		fire.omni_range=3.6
		fire.light_color=tint
		fire.light_energy=2.2
		node.add_child(fire)
	var speed=74. if bow else 39.
	missiles.append({"node":node,"v":dir*speed,"life":65./speed,"hot":powered,"damage":g.kit[4]*(1.7 if powered else 1.)*(1.23 if 0 in g.bag else 1.)*(1.4 if g.boost>0 else 1.)})

func move_missiles(dt):
	for shot in missiles.duplicate():
		var a=shot.node.position
		shot.v.y-=(2. if g.hero==5 else 6.8)*dt
		var b=a+shot.v*dt
		shot.life-=dt
		var blocked=not g.clear_path(a,b)
		var victim=null
		var critical=false
		for enemy in g.units:
			if not g.can_hit(enemy):continue
			var h=[1.78,2.77,6.1,6.6][enemy.kind]
			var w=[.42,.64,1.65,1.87][enemy.kind]
			var p=enemy.node.position
			var hit=g.monster_hit(enemy,a,b) if enemy.has('parts') else AABB(p-Vector3(w,0,w),Vector3(w*2,h,w*2)).intersects_segment(a,b)
			if hit!=null and g.clear_path(a,hit):
				b=hit
				victim=enemy
				critical=enemy.get("gem_hit",false) or (enemy.kind<2 and hit.y-p.y>h*.775)
		shot.node.position=b
		if victim or blocked or b.y<.03 or shot.life<=0:
			if victim:
				g.connects+=1
				g.shots+=1
				var old=victim.hp
				g.damage(victim,shot.damage*(1.65 if critical else 1.),true,critical)
				if victim.has("regalia"):g.trophies.hit(g,victim,old-victim.hp,b)
				if 5 in g.bag and g.dead<=0:g.hp=minf(g.maximum,g.hp+(old-victim.hp)*.11)
				if shot.hot:g.charged_hit(victim,b,shot.v.normalized())
				if 10 in g.bag and g.shots%5==0:
					for other in g.units:
						if other!=victim and g.can_hit(other) and g.pos(other).distance_to(b)<11:
							g.shock(b,g.pos(other),tint)
							g.damage(other,55.,true)
							break
			if g.hero==6:
				g.pulse(b,2.7,tint,.24)
				for enemy in g.units.duplicate():
					if enemy!=victim and g.can_hit(enemy) and g.pos(enemy).distance_to(b)<2.7 and g.clear_path(b,g.pos(enemy)):
						g.damage(enemy,37.,true)
			burst(b,tint,14 if g.hero==5 else 32,5.)
			shot.node.queue_free()
			missiles.erase(shot)

func draw_ui():
	if ultimate<=0:return
	g.plate(494,490,292,40,g.INK)
	g.label(g.kit[8].to_upper()+"   /   %.1f s"%ultimate,494,513,15,tint,292)
	g.rect(505,520,270*ultimate/duration,3,tint)
