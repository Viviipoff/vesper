extends RefCounted
var mat=ShaderMaterial.new()
var joints=[]
var id
var root
var lamp
const PALETTE=["ff9b24","87ffd1","ff5284","4dfdff","ff7138","759aff","ff401c","ffe68c","ff9942","a7fbff","8d88ff","d3edff","ffcf62","b475ff","ff2368"]
func blade(parent,base,end,bend,width,depth,tempo=0.):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 17:
		var t=i/16.
		var p=end*t+bend*4.*t*(1.-t)
		var axis=(end+bend*4.*(1.-2.*t)).normalized()
		var u=axis.cross(Vector3.BACK).normalized()
		var v=u.cross(axis)
		var radius=.012+pow(sin(PI*(.09+.91*t)) if t<1 else 0.,.72)*(1.-.39*t)
		for j in 13:
			var a=j*TAU/12
			var normal=(u*cos(a)+v*sin(a)).normalized()
			st.set_normal(normal)
			st.set_uv(Vector2(j/12.,t))
			st.add_vertex(p+radius*(u*width*cos(a)+v*depth*sin(a)))
			if i*j>0:
				var k=i*13+j
				for n in [k-14,k-1,k,k-14,k,k-13]:st.add_index(n)
	var mesh=MeshInstance3D.new()
	mesh.mesh=st.commit()
	mesh.material_override=mat
	parent.add_child(mesh)
	mesh.position=base
	if tempo!=0:joints.append([mesh,tempo,base.y+end.x*.3])
	return mesh
var game
var skin
var bone
var fire
var moving=[]
func mass(p,size,c,angle=0.,shape=2):
	var m=game.detail(root,p,size,c,angle,shape)
	var surface=m.material_override
	surface.metallic=.38
	surface.roughness=.38
	if c==fire:
		surface.emission_enabled=true
		surface.emission=c
		surface.emission_energy_multiplier=3.
	else:
		surface.normal_enabled=true
		surface.normal_texture=game.art.maps("brown_leather")[1]
		surface.uv1_scale=Vector3(3,3,3)
	return m
func arc(p,e,b,w,speed=0.):
	return blade(root,p,e,b,w,w*.69,speed)
func head(p,r):
	mass(p,Vector3(1,.82,1.14)*r,skin)
	for s in [-1,1]:
		mass(p+Vector3(.23*s,.08,.51)*r,Vector3(.25,.095,.1)*r,fire,s*.29)
		arc(p+Vector3(.31*s,.25,0)*r,Vector3(.29*s,.59,-.34)*r,Vector3(.14*s,0,0),.14*r)
		for j in 3:arc(p+Vector3(s*(.12+j*.09),-.17,.46)*r,Vector3(.02,-.26,.05)*r,Vector3(0,0,.04),.064*r)
func build(g,a,number):
	game=g
	id=number
	root=a.body
	root.position.y=1.
	fire=Color(PALETTE[id])
	skin=Color(["63412a","164136","701835","147076","532724","292350","482528","554639","563227","568490","39285a","374455","503e2d","492549","47152d"][id])
	bone=skin.lightened(.42)
	mat.shader=load("res://reliquary.gdshader")
	mat.set_shader_parameter("species",id)
	mat.set_shader_parameter("fire",fire)
	mat.set_shader_parameter("enamel",skin)
	lamp=OmniLight3D.new()
	root.add_child(lamp)
	lamp.position=Vector3(0,.35,1.1)
	lamp.light_color=fire
	lamp.omni_range=9.
	match id:
		0: # mantis
			mass(Vector3.ZERO,Vector3(.65,1.64,.73),skin)
			mass(Vector3(0,.93,.2),Vector3(.99,.52,.56),skin)
			for k in [-1,1]:
				mass(Vector3(.41*k,.99,.31),Vector3(.37,.45,.4),fire,k*.62)
				arc(Vector3(.21*k,1.1,.2),Vector3(.77*k,.95,.1),Vector3(-.25*k,.19,0),.021,k*3.)
				arc(Vector3(.12*k,.84,.5),Vector3(-.13*k,-.33,.16),Vector3(.11*k,0,0),.09)
			for s in [-1,1]:
				arc(Vector3(.21*s,.32,0),Vector3(s,1.,.4),Vector3(0,.48,0),.16)
				arc(Vector3(1.21*s,1.32,.4),Vector3(-.48*s,-1.66,.35),Vector3(.38*s,-.2,0),.26,s*2.)
				for j in 3:arc(Vector3(0,-.24,-j*.21),Vector3(s*(.8+j*.36),-.8,-j*.32),Vector3(.38*s,.75,.1),.093)
		1: # spider
			mass(Vector3(0,-.18,-.34),Vector3(1.94,1.41,2.1),skin)
			for s in [-1,1]:
				for j in 4:
					arc(Vector3(.4*s,-.1,0),Vector3(s*(1.1+j*.29),-.92,j*.71-1.),Vector3(.28*s,1.48-j*.18,0),.15,s*2.)
					mass(Vector3(s*(.13+j*.16),.14-j*.079,.69),Vector3.ONE*.14,fire)
			for k in [-1,1]:
				arc(Vector3(k*.24,-.21,.69),Vector3(-.13*k,-.55,.54),Vector3(k*.18,0,.24),.18,k*2.)
			for j in 8:mass(Vector3(.33*cos(j),.25+.16*sin(j),.46),Vector3.ONE*.083,fire)
		2: # giant carnivorous bloom
			arc(Vector3.DOWN,Vector3(.01,1.65,0),Vector3(.47,0,0),.37)
			for i in 21:
				var ray=Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/21)
				arc(Vector3.UP*.48,ray*(1.34+.42*(i%2)),Vector3(0,0,-.63),.36,1.4)
				arc(Vector3.UP*.48+ray*.68,-ray*.49+Vector3.BACK*.51,Vector3(0,0,.17),.125)
			mass(Vector3(0,.48,0),Vector3.ONE*1.24,Color("1c0918"))
		3: # jellyfish
			mass(Vector3.UP*.68,Vector3(2.48,1.33,2.48),skin)
			for i in 23:
				var ray=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/23)
				mass(ray*.98+Vector3.UP*.38,Vector3.ONE*.21,fire)
				arc(ray*.95+Vector3.UP*.36,Vector3(.35*sin(i),-1.42,.18),ray*.26,.08,1.5+sin(i))
		4: # crab
			mass(Vector3.DOWN*.36,Vector3(2.33,1.17,1.64),skin)
			for s in [-1,1]:
				for j in 4:arc(Vector3(.66*s,-.44,0),Vector3(s*(.71+.21*j),-.59,j*.49-.71),Vector3(.21*s,.44,0),.13)
				mass(Vector3(1.39*s,.27,.54),Vector3(.93,1.03,.82),skin)
				for k in [-1,1]:arc(Vector3(1.39*s,.49,.54),Vector3(.21*k,.89,.19),Vector3(.34*k,0,0),.22,k*2.)
				mass(Vector3(.44*s,.12,.44),Vector3.ONE*.22,fire)
		5,13: # leviathan / hydra
			for i in (1 if id==5 else 5):
				var x=0. if id==5 else (i-2)*.79
				var neck=Vector3(x,1.46-abs(x)*.57,.14)
				arc(Vector3(0,-1.,-.6),neck+Vector3(0,1.,.74),Vector3(.68*cos(i*3),0,0),.58 if id==5 else .28)
				if id==13:
					head(neck,.7)
				else:
					mass(neck,Vector3(1.43,.68,1.9),skin)
					mass(neck+Vector3(0,-.33,.32),Vector3(1.24,.35,1.68),bone)
					for k in [-1,1]:
						mass(neck+Vector3(.65*k,.04,.32),Vector3.ONE*.17,fire)
						for j in 9:arc(neck+Vector3(.54*k,-.08,j*.13-.21),Vector3(-.08*k,-.43,.04),Vector3(.04*k,0,0),.069)
						arc(neck+Vector3(.52*k,-.19,.55),Vector3(1.55*k,-1.45,.76),Vector3(0,-.32,.19),.043,k*2.)
			if id==5:
				for s in [-1,1]:
					for i in 8:arc(Vector3(.51,0,0),Vector3(s*(1.82-.14*i),.51-.18*i,-.37),Vector3(0,.49,0),.15,s*2.)
		6: # volcano
			for i in 6:
				var w=2.3-i*.22
				mass(Vector3(0,-.75+i*.38,0),Vector3(w,.4,w),skin,.04*sin(i),0 if id==11 else 1)
				mass(Vector3(0,-.56+i*.38,0),Vector3(w*.94,.061,w*.94),fire,0,0 if id==11 else 1)
			for i in 12:
				var ray=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)
				if id==6:arc(Vector3.UP*.87,ray*1.38+Vector3.UP*(1.+sin(i)),Vector3(0,.6,0),.19,1.7)
				else:mass(ray*.68+Vector3.UP*1.3,Vector3(.24,.74,.27),bone,0,0)
			if id==11:
				for s in [-1,1]:mass(Vector3(1.38*s,.24,0),Vector3(.81,1.76,.81),skin,s*.24,0)
		11: # glacier giant
			mass(Vector3(0,1.07,.15),Vector3(.68,.75,.66),skin,0,0)
			mass(Vector3(0,1.09,.49),Vector3(.63,.064,.045),fire,0,0)
			for k in range(-2,3):arc(Vector3(.15*k,1.33,.18),Vector3(.08*k,.76-.17*abs(k),-.14),Vector3.ZERO,.13)
			mass(Vector3(0,.29,0),Vector3(1.48,1.4,.89),skin)
			for s in [-1,1]:
				mass(Vector3(s*.41,-.56,0),Vector3(.58,1.01,.71),skin,s*.11,1)
				mass(Vector3(s*.93,.53,0),Vector3(.91,.83,1.),bone)
				arc(Vector3(s*.95,.5,0),Vector3(s*.38,-1.23,.43),Vector3(s*.36,0,0),.48,s*1.6)
				mass(Vector3(s*1.36,-.65,.45),Vector3(.72,.76,.83),skin)
				for k in 6:
					arc(Vector3(.63*s,.59,k*.14-.35),Vector3(s*(.55+k*.16),1.48-.2*k,-.23),Vector3.ZERO,.21)
					arc(Vector3(.07*s,.76-.13*k,.43),Vector3(.71*s,.09,-.22),Vector3(0,-.16,.14),.098)
		7: # clockwork orrery
			for i in 6:
				var ring=g.hoop(Vector3.ZERO,fire)
				ring.reparent(root,false)
				ring.scale=Vector3.ONE*(1.+i*.14)
				ring.rotation.x=i*.56
				joints.append([ring,0.,0.])
				for j in 5:
					var gear=mass(Vector3.ZERO,Vector3.ONE*.23,bone,0,0)
					gear.reparent(ring,false)
					gear.position=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/5)
			mass(Vector3.ZERO,Vector3.ONE*.87,fire)
		8: # stag
			mass(Vector3(0,.04,-.48),Vector3(1.26,1.21,2.48),skin)
			mass(Vector3(0,.72,.56),Vector3(.55,.93,.59),bone).rotation.x=-.45
			mass(Vector3(0,.39,.82),Vector3(.38,.23,.26),Color("201b19"))
			for k in [-1,1]:
				mass(Vector3(.24*k,.81,.68),Vector3(.09,.17,.11),fire,-k*.43)
				mass(Vector3(.36*k,.94,.46),Vector3(.19,.52,.17),skin,-k*1.14)
			for s in [-1,1]:
				for k in [-1,1]:mass(Vector3(.43*s,-.53,.61*k-.35),Vector3(.27,1.14,.28),skin,0,1)
				arc(Vector3(0,.87,.24),Vector3(1.91*s,1.36,-.43),Vector3(.44*s,-.36,0),.16)
				for j in 6:arc(Vector3(s*(.44+j*.25),1.+j*.14,.12-j*.05),Vector3(.2*s,.91+.33*sin(j),0),Vector3(-.12*s,0,0),.096)
		9: # ice ray
			mass(Vector3.ZERO,Vector3(1.92,.41,2.1),bone)
			for k in [-1,1]:
				arc(Vector3(.58*k,0,.51),Vector3(.46*k,.25,1.27),Vector3(-.17*k,0,.21),.14,k*1.5)
				for j in 6:mass(Vector3(k*(.43+.13*j),.18,.44-j*.11),Vector3.ONE*.07,fire)
			arc(Vector3.ZERO,Vector3(.05,1.,-3.1),Vector3(.33,-.46,0),.096,2.)
			for s in [-1,1]:
				for j in 12:arc(Vector3(0,0,-j*.09),Vector3((2.8-j*.17)*s,.42-j*.09,-1.),Vector3(0,.43,.14),.21,2.*s)
		10: # ghost
			mass(Vector3.UP*1.22,Vector3(.78,1.1,.75),skin)
			mass(Vector3(0,1.19,.23),Vector3(.63,.86,.43),Color("080614"))
			for k in range(-1,2):mass(Vector3(.115*k,1.18,.45),Vector3(.033,.41-abs(k)*.17,.029),fire)
			for j in 3:
				var veil=game.hoop(Vector3.ZERO,fire)
				veil.reparent(root,false)
				veil.position=Vector3(0,1.37,-.43)
				veil.rotation.x=PI*.5
				veil.scale=Vector3.ONE*(.67+j*.17)
			for i in 19:
				var ray=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/19)
				arc(Vector3.UP*.91,ray*(.8+.28*sin(i))-Vector3.UP*1.87,ray*.22,.19,1.4)
			for s in [-1,1]:arc(Vector3.UP*.66,Vector3(1.4*s,0,.23),Vector3(0,-.41,0),.18,s*2.)
		12: # sandworm
			for i in 10:
				var ring=g.hoop(Vector3.ZERO,fire)
				ring.reparent(root,false)
				ring.position=Vector3(.35*sin(i*.58),.54-.13*i,.6-i*.27)
				ring.rotation.x=PI*.5
				ring.scale=Vector3.ONE*(.93-i*.036)
				for j in 12:
					var ray=Vector3.RIGHT.rotated(Vector3.BACK,j*TAU/12)
					arc(ring.position+ray*.94,-ray*(.64 if i==0 else .19)+Vector3.BACK*.48,ray*.15,.18)
		14: # cathedral tree
			for i in 15:
				var ray=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/15)
				arc(Vector3.UP*.35,ray*2.7-Vector3.UP*1.38,ray*.48,.23)
				var crown=ray*(1.3+.72*sin(i))+Vector3.UP*(1.88+.67*cos(i))
				arc(Vector3.DOWN,crown+Vector3.UP,ray*.35,.37)
				for j in 4:arc(crown,ray*.53+Vector3(.39*sin(j*2.),.83,.41*cos(j*2.)),Vector3(0,.21,0),.13)
				mass(crown,Vector3.ONE*.29,fire)
			for k in range(-3,4):
				arc(Vector3(k*.21,-.81,1.15),Vector3(k*.11,2.2,-.54),Vector3(-.22*k,0,.47),.26)
			for i in 42:
				var branch=Vector3(cos(i*2.4),0,sin(i*2.4))*(.62+1.65*abs(sin(i*.87)))
				branch.y=2.38+.53*cos(i)-.23*branch.length()
				mass(branch,Vector3(1.32,.72,1.13),Color("8e1e44").lightened(.31*abs(sin(i*1.7))))
				arc(branch,Vector3(.02,-.75-.77*abs(sin(i)),0),Vector3(.12,0,0),.023,1.)
func animate(a,t):
	var rage=1.-a.hp/float(a.max)
	var phase=t*(1.+rage*.47)
	var breath=sin(phase*2.)
	match id:
		0:root.rotation.x=.22*pow(maxf(0.,cos(phase*3.)),5.)
		1:root.rotation.y=.17*sin(phase*3.1)
		2:root.rotation.z=phase*.42
		3:root.scale=Vector3(1.-breath*.15,1.+breath*.19,1.-breath*.15)
		4:root.rotation.y=.28*sin(phase*1.7)
		5:root.rotation.z=.21*sin(phase)
		6:root.scale.y=1.+.14*abs(breath)
		8:root.rotation.x=.11*sin(phase*2.6)
		9:root.rotation.z=.33*sin(phase*1.42)
		10:root.position.x=.31*sin(phase)
		11:root.rotation.z=.076*sin(phase*2.)
		12:root.rotation.z=-phase*.85
		13:root.rotation.y=.33*sin(phase*1.31)
		14:root.rotation.y=.1*sin(phase*.71)
	mat.set_shader_parameter("rage",rage)
	lamp.light_energy=1.6+rage*2.+.45*sin(t*5)
	for j in joints:
		if j[1]==0:j[0].rotation.z=t*(.39+rage)
		else:j[0].rotation.y=.22*sin(t*j[1]+j[2])