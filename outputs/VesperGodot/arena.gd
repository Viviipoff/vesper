extends RefCounted

const HEIGHT=[5.,4.,6.,7.,5.]
var theatre=preload("res://theatre.gd").new()
const FLOOR=[1,2,3,1,6]

func roof(s,n,side,k):
	var id=s.chapter*3+n
	var x=[16,20,17,19,16,15,21,17,18,16,19,21,16,19,18][id]
	var offset=[0,5,-4,6,-3,2,4,0,-6,5,-5,2,-2,6,0][id]
	return s.ROUTES[s.chapter][n]+Vector3(side*x,HEIGHT[s.chapter]+n*.75+(1.5 if side>0 and id%2 else 0.),7.-k*12.+side*offset)

func build(s,b,n):
	theatre.build(s,b,n)
	var material=FLOOR[s.chapter]
	var id=3*s.chapter+n
	for side in [-1,1]:
		for k in 2:
			var top=roof(s,n,side,k)
			var h=top.y
			var base=top-Vector3.UP*h
			var deck=top-Vector3.UP*.34
			for face in [-1,1]:
				var lip=deck+Vector3(3.99*face,0,0)
				b.box(lip,Vector3(.22,.15,9.12),2)
				for z in [-3.6,3.6]:
					var anchor=lip+Vector3(0,-.35,z)
					b.box(anchor,Vector3(.38,.57,.67),2)
					b.box(anchor+Vector3(.19*face,0,0),Vector3(.12,.23,.36),11)
				if s.chapter in [0,4]:
					for z in 6:b.ivy(lip+Vector3(0,.2,z*1.44-3.54),.31,b.rand(.5,2.7))
			b.box(deck,Vector3(8,.68,9),material)
			s.g.barrier(deck,Vector3(8,.68,9))
			if id in [2,5,6,9,11,12,13,14]:
				var core=base+Vector3.UP*h*.48
				s.g.barrier(core,Vector3(6,h*.96,7))
				match id:
					2,14:
						for q in 12:
							var ray=Vector3.RIGHT.rotated(Vector3.UP,q*TAU/12)
							b.box(core+ray*3.1,Vector3(1.7,h,1.9),6,q*TAU/12,.23*sin(q))
							b.ivy(top+ray*4.,1.,h)
					5,12:
						for q in 9:b.box(base+Vector3.UP*h*(q+.5)/9.,Vector3(7+cos(q),h*.12,8),material,.07*q)
					6,13:
						for q in 5:
							b.box(base+Vector3.UP*h*(q+.5)/5.,Vector3(7,h*.18,8),3)
							b.box(base+Vector3.UP*h*q/5.,Vector3(7.5,.16,8.5),2)
					9,11:
						for q in 8:b.box(core+Vector3(0,0,q-4),Vector3(7,h,1.2),1,0,.26*sin(q))
			for x in ([] if id in [2,5,6,9,11,12,13,14] else [-1,1]):
				for z in [-1,1]:
					var col=base+Vector3(x*3.1,h*.5,z*3.6)
					b.box(col,Vector3(.88,h,.88),material)
					s.g.barrier(col,Vector3(.88,h,.88))
					b.box(col+Vector3.UP*(h*.5-.99),Vector3(1.48,.72,1.48),2)
			for j in 9:
				var p=top+Vector3(side*3.9,0,j-4)
				match s.chapter:
					0:b.ivy(p,.72,b.rand(2.,h))
					1:b.box(p+Vector3.UP*.41,Vector3(.3,.82,.83),2)
					2:b.box(p+Vector3.UP*(1+j%3),Vector3(.71,2+j%3*2,.71),2)
					3:b.box(p+Vector3.UP*1.6,Vector3(.52,3+j%3,.64),11,0,side*.26)
					4:b.box(p+Vector3.UP*2.,Vector3(.41,5,.44),6,0,side*.5)
			if k==0:
				if id in [1,3,7,10,13] or side==(-1 if id%2 else 1):
					# Hanging access for grapple users leaves the ground lane open.
					for j in 2:
						var cable=top+Vector3(j*5-2.5,5.,3.8)
						b.box(cable,Vector3(.1,10,.1),2)
					continue
				for j in 10:
					var height=h*(j+1)/10.
					var step=base+Vector3(0,height*.5,14.-j)
					b.box(step,Vector3(5,height,1.),material)
				# Continuous collision ramp follows the visible steps.
				s.g.solid(base+Vector3(0,h*.5-.13,9.5),Vector3(5,.35,sqrt(100.+h*h)),atan2(h,10.))
			else:
				var bridge=deck+Vector3.BACK*6
				b.box(bridge,Vector3(3,.68,3.1),2)
				s.g.barrier(bridge,Vector3(3,.68,3.1))


func init(a,slot):
	a.slot=slot
	a.legs=[]
	a.action="hunt"
	a.clock=0.
	a.duration=1.
	a.delay=1.12 if a.kind else .6+slot*.7
	a.turns=0
	a.sideway=1 if slot%2 else -1
	a.gait=0.
	a.hit_once=false

func begin(a,state,goal,time):
	a.action=state
	a.start=a.node.position
	a.goal=goal
	a.duration=time
	a.clock=0.
	a.hit_once=false

func path_free(g,start,end):
	for wall in g.blocks:
		if wall.grow(.35).intersects_segment(start+Vector3.UP*.85,end+Vector3.UP*.85)!=null:return false
	return true

const MOVES=["FAUX CROISÉES","MORSURE","COROLLE","RESSAC","PINCE","DÉFERLANTE","ÉRUPTION","ORBITALE","RAMURE","PIQUÉ","ÉCLIPSE","POING DE GIVRE","ENFOUISSEMENT","HYDRE","RACINES"]
func burst(g,p,a):
	if g.practice:return
	var hue=a.regalia.fire
	var count=18 if a.jump else 10
	for j in count:
		var ray=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/count)
		var shard=g.detail(g,p+ray*.45+Vector3.UP*.19,Vector3(.083,.58,.083),hue,0,1,true)
		shard.rotation=Vector3(.68,j*TAU/count,.42)
		var peak=p+ray*(1.6+.5*sin(j*4.))+Vector3.UP*(.74+.61*cos(j*2.))
		var tween=shard.create_tween()
		tween.tween_property(shard,"position",peak,.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(shard,"position",p+ray*3.6,.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(shard,"scale",Vector3.ONE*.001,.24)
		tween.tween_callback(shard.queue_free)

func warning(a):
	var zone=MeshInstance3D.new()
	zone.mesh=PlaneMesh.new()
	var length_xz=0. if a.jump else a.start.distance_to(a.goal)
	var radius=4.4 if a.jump else 2.6
	zone.mesh.size=Vector2(2.*radius+.4,length_xz+2.*radius+.4)
	zone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://strike.gdshader")
	mat.set_shader_parameter("radius",radius)
	mat.set_shader_parameter("span",length_xz)
	mat.set_shader_parameter("hue",Color("ff9933"))
	zone.material_override=mat
	a.node.add_child(zone)
	zone.top_level=true
	zone.global_position=(a.goal if a.jump else a.start.lerp(a.goal,.5))+Vector3.UP*.15
	var axis=a.goal-a.start
	zone.rotation.y=atan2(axis.x,axis.z)
	a.zone=zone

func move(s,a,dt,dir,d):
	var g=s.g
	var p=a.node.position
	var center=s.boss.home
	var target=g.cam.position
	target.y=0
	var large=a.kind!=0
	if large and a.has("zone") and is_instance_valid(a.zone):
		if a.action in ["coil","rush","dive"]:
			var progress=clampf(a.clock/a.duration,0.,1.)
			a.zone.material_override.set_shader_parameter("progress",progress*.72 if a.action=="coil" else .72+.28*progress)
		else:
			a.zone.queue_free()
			a.zone=null
	var flying=large and a.regalia.id in [3,7,9,10]
	var clock=g.elapsed
	var speed=0.
	var lean=0.
	var lift=0.
	var busy=false
	if a.action=="hunt":
		a.delay-=dt
		var forward=clampf((d-(9. if large else 2.))*.33,-.55,1.)
		var strafe=sin(clock*1.7+a.phase)*.7
		var pace=8.
		if large:
			var id=a.regalia.id
			pace=[10.,8.,3.,5.,8.,6.,3.,7.,11.,12.,6.,4.,8.,5.,3.][id]
			match id:
				0,8:forward=clampf((d-5.)*.4,-.8,1.)
				1,4,7:strafe=a.sideway*(1. if d<16 else .45)
				3,9,10:
					strafe=sin(clock*1.35)*1.45
					forward=clampf((d-15.)*.25,-1.,1.)
				2,6,14:forward=clampf((d-14.)*.24,-.7,.8)
				5,12:strafe=sin(clock*3.1)
				11:forward=1. if d>4. else -.25
				13:strafe=cos(clock*.85)
		if large and d>25.:pace=maxf(pace,13.)
		if large and a.impaired and a.regalia.id in [0,3,9]:pace*=.7
		var velocity=(dir*forward+dir.cross(Vector3.UP)*strafe).limit_length()*pace
		var next=p+velocity*dt
		if next.distance_to(center)<62. and path_free(g,p,next):
			a.node.position=next
			speed=velocity.length()
		if a.delay<=0 and d<(64 if large else 33) and a.cd>.32 and target.distance_to(center)<(66 if large else 32):
			a.turns+=1
			a.sideway*=-1
			if not large and a.turns%2==1:
				begin(a,"climb",roof(s,s.index,a.sideway,0),.88)
			else:
				var goal=center+(target+dir*1.5-center).limit_length(61. if large else 28.)
				var jump=flying or not path_free(g,p,goal) or (large and a.regalia.id in [2,6,11,12,14])
				if abs(goal.x-center.x)>10. and abs(goal.x-center.x)<21. and abs(goal.z-center.z)<23.:
					goal.x=center.x+sign(goal.x-center.x)*9.
					jump=true
				var prep=[.79,.72,1.08,1.02,.86,.81,1.13,.77,.93,.75,.98,1.12,.84,.92,1.14][a.regalia.id] if large else .56
				if large and a.impaired and a.regalia.id in [2,6,12,14]:prep*=1.38
				begin(a,"coil",goal,prep*(.89 if large and a.awakened else 1.))
				a.jump=jump
				if large:warning(a)
	elif a.action=="rest":
		a.clock+=dt
		lean=.48*(1.-a.clock/a.duration)
		busy=true
		if a.clock>=a.duration:
			a.action="hunt"
			a.delay=(2.1+.36*(a.regalia.id%5)) if large else 2.4
	else:
		busy=true
		a.clock+=dt
		var t=clampf(a.clock/a.duration,0.,1.)
		var facing=a.goal-a.start
		if facing.length_squared()>.01:a.node.rotation.y=atan2(facing.x,facing.z)
		if a.action=="coil":
			lift=-.28*t
			lean=-.42*t
			if not large and a.jump and a.clock<=dt:
				var ring=g.hoop(a.goal+Vector3.UP*.13,g.RED)
				ring.scale=Vector3.ONE*(4.4 if large else 2.5)
				var fade=ring.create_tween()
				fade.tween_interval(a.duration+.82)
				fade.tween_callback(ring.queue_free)
			if not large and int(a.clock*12)!=int((a.clock-dt)*12):
				g.beam(a.goal+Vector3.UP*.12,a.goal+Vector3.UP*(.4+t*2.),g.RED,.08)
				if not a.jump:g.beam(p+Vector3.UP*.14,a.goal+Vector3.UP*.14,g.RED,.045)
			if t>=1.:
				begin(a,"dive" if a.jump else "rush",a.goal,maxf(.82,p.distance_to(a.goal)/43.) if a.jump else clampf(p.distance_to(a.goal)/31.,.23,1.85))
		else:
			var airborne=a.action!="rush"
			var travel=t
			if large:
				match a.regalia.id:
					0,1,4,8:travel=1.-pow(1.-t,1.65)
					3,9,10:travel=smoothstep(0.,1.,t)
					6,11,14:travel=t*t*(1.9-.9*t)
					_:travel=.35*t+.65*smoothstep(0.,1.,t)
			var next=a.start.lerp(a.goal,travel)
			if a.action=="climb":next.y=a.goal.y*(1.-pow(1.-t,4.))+sin(t*PI)*3.2
			if a.action=="dive":
				var arc_height=[6.,5.,4.,8.,5.,6.,5.,10.,6.,12.,7.,6.,3.,5.,4.][a.regalia.id] if large else 9.
				next.y+=sin(t*PI)*arc_height*(1.+.26*t)
				if flying:next+=facing.normalized().cross(Vector3.UP)*a.sideway*4.*sin(PI*t)
			if a.action=="roof" and t>=.46 and not a.hit_once:
				a.hit_once=true
				if g.clear_path(g.pos(a),g.cam.position):g.launch_bolt(g.pos(a),g.cam.position,11,false)
			lean=.52 if not airborne else .23 if a.action=="roof" else -.43*cos(t*PI)
			speed=12.
			if not airborne and not path_free(g,p,next):
				begin(a,"rest",p,.55)
				return true
			a.node.position=next
			if a.action=="rush" and not a.hit_once and g.cam.position.y<3. and p.distance_squared_to(next)>.000001 and Geometry3D.get_closest_point_to_segment(target,p,next).distance_to(target)<(2.6 if large else 1.3):
				a.hit_once=true
				if s.duel.intercept(s,a,33 if large else 14):return true
			if t>=1.:
				match a.action:
					"climb":begin(a,"roof",roof(s,s.index,a.sideway,1),1.2)
					"roof":
						var landing=center+(target-center).limit_length(10.)
						begin(a,"coil",landing,.65)
						a.jump=true
					_:
						var radius=4.4 if large else 2.5
						if large:burst(g,next,a)
						g.pulse(next+Vector3.UP*.1,radius,a.regalia.fire if large else g.GOLD)
						if airborne and target.distance_to(next)<radius and g.cam.position.y<3. and g.clear_path(next+Vector3.UP,g.cam.position):
							a.hit_once=true
							if s.duel.intercept(s,a,38 if large else 16):return true
						if large and not a.hit_once and g.hp>0:s.duel.verdict(g,"ESQUIVE",g.BLUE)
						begin(a,"rest",next,.85 if large else .48)
	a.gait+=dt*speed*1.9
	a.body.position.y+=lift+abs(sin(a.gait))*.09*minf(1.,speed*.2)
	if flying:a.body.position.y+=.36+.19*sin(clock*2.)
	a.body.rotation.x+=lean
	for leg in a.legs:
		var step=sin(a.gait+leg[1])
		leg[0].rotation.x=leg[2]+step*.63
		leg[0].position.y=leg[3]+maxf(step,0.)*.29
	return busy
