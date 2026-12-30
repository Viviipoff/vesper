extends RefCounted
var mat=ShaderMaterial.new()
var joints=[]
var tendons=[]
var shells={}
var finishes={}
func pigment_map(coating):
	coating.set_shader_parameter("hide_map",game.art.beast_hide(id))
	coating.set_shader_parameter("undertone",Color(["184c47","864b66","ff7648","8e54bc","cb7743","1badbc","ff6222","4f9f93","2f8279","54c1cc","784db5","384d87","ba643c","35988f","b98049"][id]))

func finish_shell(c):
	if not finishes.has(c):
		var coating=ShaderMaterial.new()
		coating.shader=preload("res://shell.gdshader")
		coating.set_shader_parameter("species",id)
		coating.set_shader_parameter("pigment",c)
		coating.set_shader_parameter("ember",fire)
		coating.set_shader_parameter("hide_tex",game.art.maps("brown_leather")[0])
		coating.set_shader_parameter("relief",game.art.maps("brown_leather")[1])
		pigment_map(coating)
		finishes[c]=coating
	return finishes[c]
func carapace():
	if shells.has(id):return shells[id]
	var sphere=SphereMesh.new()
	sphere.radial_segments=64
	sphere.rings=40
	var arrays=sphere.get_mesh_arrays()
	var points=arrays[Mesh.ARRAY_VERTEX]
	var normals=arrays[Mesh.ARRAY_NORMAL]
	var family=int(id/3.)
	for i in points.size():
		var n=normals[i]
		var angle=atan2(n.z,n.x)
		var ridges=[8,12,7,6,9][family]
		var lobes=pow(maxf(0.,1.-n.y*n.y),2.)*cos(angle*ridges+.7*n.y)
		var fluting=sin((n.y+.035*lobes)*PI*(4+id%5))*(1.-n.y*n.y)
		var scale_factor=1.+lobes*[.055,.084,.093,.091,.11][family]+fluting*[.037,.028,.022,.015,.062,.035,.095,.016,.024,.021,.015,.065,.067,.029,.048][id]
		var p=points[i]*scale_factor
		p.x*=1.-n.y*[.19,-.21,.13,.22,-.13][family]
		p.z*=1.-.14*n.y
		p.y+=.036*(1.-n.y*n.y)*cos(n.z*5.)
		points[i]=p
		normals[i]=(n+Vector3(-n.z,0,n.x)*.31*sin(angle*ridges+.7*n.y)*(1.-n.y*n.y)).normalized()
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=normals
	var shell=ArrayMesh.new()
	shell.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	shells[id]=shell
	return shell
var id
var root
var lamp
const PALETTE=["ff9b24","87ffd1","ff5284","4dfdff","ff7138","759aff","ff401c","ffe68c","ff9942","a7fbff","8d88ff","d3edff","ffcf62","b475ff","ff2368"]
func blade(parent,base,end,bend,width,depth,tempo=0.,soft=false):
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
			var tangent=(v*cos(a)-u*sin(a)).normalized()
			st.set_tangent(Plane(tangent,1.))
			st.set_uv(Vector2(j/12.,t))
			if soft:
				var joint=mini(2,int(t*3.))
				var blend=t*3.-joint
				st.set_bones(PackedInt32Array([joint,joint+1,0,0]))
				st.set_weights(PackedFloat32Array([1.-blend,blend,0.,0.]))
			var flute=1.+[.09,.05,.14,.035,.15,.06,.22,.07,.17,.13,.06,.21,.17,.09,.16][id]*cos(a*(3+id%3)+t*3.)
			st.add_vertex(p+radius*flute*(u*width*cos(a)+v*depth*sin(a)))
			if i*j>0:
				var k=i*13+j
				for n in [k-14,k-1,k,k-14,k,k-13]:st.add_index(n)
	var mesh=MeshInstance3D.new()
	mesh.mesh=st.commit()
	mesh.material_override=mat
	if soft:
		var rig=Skeleton3D.new()
		parent.add_child(rig)
		rig.position=base
		var previous=Vector3.ZERO
		for k in 4:
			var t=k/3.
			var point=end*t+bend*4.*t*(1.-t)
			rig.add_bone("segment_"+str(k))
			if k:rig.set_bone_parent(k,k-1)
			rig.set_bone_rest(k,Transform3D(Basis.IDENTITY,point-previous))
			previous=point
		rig.reset_bone_poses()
		mesh.skin=rig.create_skin_from_rest_transforms()
		mesh.skeleton=NodePath("..")
		rig.add_child(mesh)
		tendons.append([rig,tendons.size()*.81])
	else:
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
	if shape==2 and c!=fire and size.length()>.62 and c!=Color("463529"):
		m.mesh=carapace()
		m.material_override=finish_shell(c)
		return m
	if shape!=2 and c!=fire and size.length()>.37:
		m.material_override=finish_shell(c)
		return m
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
func eye(p,r,tilt):
	mass(p,Vector3(2.23,2.38,1.76)*r,skin.darkened(.62),tilt)
	var iris=mass(p+Vector3.BACK*r*.38,Vector3(1.95,2.11,1.45)*r,fire,tilt)
	iris.material_override.emission_energy_multiplier=.45
	var pupil=mass(p+Vector3.BACK*r*.973,Vector3(.49,1.66,.42)*r,Color("100e1a"),tilt*.46)
	pupil.material_override.roughness=.12
	mass(p+Vector3(-.2,.36,1.13)*r,Vector3.ONE*r*.24,Color("fff3d4"))
func jewel(sides):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in sides:
		var a=TAU*i/sides
		var b=TAU*(i+1)/sides
		var left=Vector3(cos(a),sin(a),0)*.5
		var right=Vector3(cos(b),sin(b),0)*.5
		var high=left*.59+Vector3.BACK*.32
		var next=right*.59+Vector3.BACK*.32
		for p in [left,high,right,high,next,right,high,Vector3.BACK*.49,next,left,right,Vector3.FORWARD*.44]:
			st.add_vertex(p)
	st.generate_normals()
	return st.commit()

func build(g,a,number):
	game=g
	id=number
	root=a.body
	root.position.y=1.
	fire=Color(PALETTE[id])
	skin=Color(["63412a","164136","701835","147076","532724","292350","482528","554639","563227","568490","39285a","374455","503e2d","492549","47152d"][id])
	bone=skin.lightened(.42)
	mat.shader=load("res://reliquary.gdshader")
	pigment_map(mat)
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
				eye(Vector3(.41*k,.99,.31),.21,k*.62)
				arc(Vector3(.21*k,1.1,.2),Vector3(.77*k,.95,.1),Vector3(-.25*k,.19,0),.021,k*3.)
				arc(Vector3(.12*k,.84,.5),Vector3(-.13*k,-.33,.16),Vector3(.11*k,0,0),.09)
			for s in [-1,1]:
				arc(Vector3(.21*s,.32,0),Vector3(s,1.,.4),Vector3(0,.48,0),.16)
				arc(Vector3(1.21*s,1.32,.4),Vector3(-.48*s,-1.66,.35),Vector3(.38*s,-.2,0),.26,s*2.)
				for j in 3:stride_leg(s,j,Vector3(.18*s,-.24,-j*.21),Vector3(s*(.8+j*.36),-1.,-j*.52),.096)
		1: # spider
			mass(Vector3(0,-.18,-.34),Vector3(1.94,1.41,2.1),skin)
			for s in [-1,1]:
				for j in 4:
					stride_leg(s,j,Vector3(.4*s,-.1,0),Vector3(s*(1.5+j*.29),-1.,j*.71-1.),.16)
					mass(Vector3(s*(.13+j*.16),.14-j*.079,.69),Vector3.ONE*.14,fire)
			for k in [-1,1]:
				arc(Vector3(k*.24,-.21,.69),Vector3(-.13*k,-.55,.54),Vector3(k*.18,0,.24),.18,k*2.)
			for j in 8:mass(Vector3(.33*cos(j),.25+.16*sin(j),.46),Vector3.ONE*.083,fire)
		2: # giant carnivorous bloom
			arc(Vector3.DOWN,Vector3(.01,1.65,0),Vector3(.47,0,0),.37)
			for i in 21:
				var first=root.get_child_count()
				var ray=Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/21)
				arc(Vector3.UP*.48,ray*(1.34+.42*(i%2)),Vector3(0,0,-.63),.36,1.4)
				arc(Vector3.UP*.48+ray*.68,-ray*.49+Vector3.BACK*.51,Vector3(0,0,.17),.125)
				articulate(first,Vector3.UP*.48,i*TAU/21)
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
				for j in 4:stride_leg(s,j,Vector3(.66*s,-.44,0),Vector3(s*(1.37+.21*j),-1.,j*.49-.71),.14)
				mass(Vector3(1.39*s,.27,.54),Vector3(.93,1.03,.82),skin)
				for k in [-1,1]:arc(Vector3(1.39*s,.49,.54),Vector3(.21*k,.89,.19),Vector3(.34*k,0,0),.22,k*2.)
				eye(Vector3(.44*s,.12,.44),.13,-s*.2)
		5,13: # leviathan / hydra
			for i in (1 if id==5 else 5):
				var first=root.get_child_count()
				var x=0. if id==5 else (i-2)*.79
				var neck=Vector3(x,1.46-abs(x)*.57,.14)
				arc(Vector3(0,-1.,-.6),neck+Vector3(0,1.,.74),Vector3(.68*cos(i*3),0,0),.58 if id==5 else .28)
				if id==13:
					head(neck,.7)
				else:
					mass(neck,Vector3(1.43,.68,1.9),skin)
					mass(neck+Vector3(0,-.33,.32),Vector3(1.24,.35,1.68),bone)
					for k in [-1,1]:
						eye(neck+Vector3(.61*k,.04,.39),.104,k*.27)
						for j in 9:arc(neck+Vector3(.54*k,-.08,j*.13-.21),Vector3(-.08*k,-.43,.04),Vector3(.04*k,0,0),.069)
						arc(neck+Vector3(.52*k,-.19,.55),Vector3(1.55*k,-1.45,.76),Vector3(0,-.32,.19),.043,k*2.)
				articulate(first,Vector3(0,-1.,-.6),float(i))
			if id==5:
				for s in [-1,1]:
					for i in 8:arc(Vector3(.51,0,0),Vector3(s*(1.82-.14*i),.51-.18*i,-.37),Vector3(0,.49,0),.15,s*2.)
		6: # volcano
			for i in 6:
				var w=2.3-i*.22
				mass(Vector3(0,-.75+i*.38,0),Vector3(w,.59,w),skin,.04*sin(i))
				mass(Vector3(0,-.56+i*.38,0),Vector3(w*.94,.061,w*.94),fire,0,0 if id==11 else 1)
			for i in 12:
				var ray=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)
				if id==6:arc(Vector3.UP*.87,ray*1.38+Vector3.UP*(1.+sin(i)),Vector3(0,.6,0),.19,1.7)
				else:mass(ray*.68+Vector3.UP*1.3,Vector3(.24,.74,.27),bone,0,0)
			if id==11:
				for s in [-1,1]:mass(Vector3(1.38*s,.24,0),Vector3(.81,1.76,.81),skin,s*.24,0)
		11: # glacier giant
			mass(Vector3(0,1.07,.15),Vector3(.75,.85,.67),skin)
			mass(Vector3(0,1.09,.49),Vector3(.63,.064,.045),fire,0,0)
			for k in range(-2,3):arc(Vector3(.15*k,1.33,.18),Vector3(.08*k,.76-.17*abs(k),-.14),Vector3.ZERO,.13)
			mass(Vector3(0,.29,0),Vector3(1.48,1.4,.89),skin)
			for s in [-1,1]:
				mass(Vector3(s*.41,-.56,0),Vector3(.58,1.01,.71),skin,s*.11,1)
				mass(Vector3(s*.93,.53,0),Vector3(.91,.83,1.),bone)
				gauntlet(s)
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
					var gear=mass(Vector3.ZERO,Vector3(.16,.27,.15),bone,0,2)
					gear.reparent(ring,false)
					gear.position=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/5)
			for i in 12:
				var radial=Vector3.RIGHT.rotated(Vector3.BACK,i*PI/6)
				mass(radial*1.35,Vector3(.84,.24,.31),skin,i*PI/6,0)
				mass(radial*1.67,Vector3(.12,.21,.33),fire,i*PI/6,0)
			mass(Vector3.ZERO,Vector3.ONE*1.36,skin)
			mass(Vector3(0,0,.5),Vector3.ONE*.66,fire)
		8: # stag
			mass(Vector3(0,.04,-.48),Vector3(1.26,1.21,2.48),skin)
			mass(Vector3(0,.72,.56),Vector3(.55,.93,.59),bone).rotation.x=-.45
			mass(Vector3(0,.39,.82),Vector3(.38,.23,.26),Color("201b19"))
			for k in [-1,1]:
				eye(Vector3(.226*k,.81,.68),.077,-k*.43)
				mass(Vector3(.36*k,.94,.46),Vector3(.19,.52,.17),skin,-k*1.14)
			for s in [-1,1]:
				for k in [-1,1]:stride_leg(s,int(k>0),Vector3(.43*s,-.1,.61*k-.35),Vector3(.46*s,-1.03,.69*k-.35),.17)
				arc(Vector3(0,.87,.24),Vector3(1.91*s,1.36,-.43),Vector3(.44*s,-.36,0),.16)
				for j in 6:arc(Vector3(s*(.44+j*.25),1.+j*.14,.12-j*.05),Vector3(.2*s,.91+.33*sin(j),0),Vector3(-.12*s,0,0),.096)
		9: # ice ray
			for side in [-1,1]:
				for i in 9:
					var f=i/8.
					var p=Vector3(side*(.3+1.93*f),.22+.42*f,.32-.47*f)
					var fin=mass(p,Vector3(.32,1.3-.94*f,.37),Color("143568"),-side*(.4+f*.79),1)
					fin.mesh.top_radius=.025
					mass(p+Vector3(0,0,.2),Vector3(.1,.37-.17*f,.09),fire,side*.6)
				arc(Vector3(.45*side,.06,.47),Vector3(1.65*side,-.92,-.16),Vector3(.09*side,.29,.2),.24,side*3.)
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
				mass(branch,Vector3(.84,.51,.76),Color("8e1e44").lightened(.31*abs(sin(i*1.7))))
				arc(branch,Vector3(.02,-.75-.77*abs(sin(i)),0),Vector3(.12,0,0),.023,1.)
	build_signature()
	crest()
	preload("res://scutes.gd").new().build(self)
	# Place the exposed gem on the front of each moving body.
	var sockets=[Vector3(0,.64,.54),Vector3(0,.04,.84),Vector3(0,.48,.67),
		Vector3(0,.7,1.22),Vector3(0,-.17,.92),Vector3(0,1.45,1.13),
		Vector3(0,.18,.96),Vector3(0,0,.89),Vector3(0,.31,.92),
		Vector3(0,.14,1.08),Vector3(0,.74,1.35),Vector3(0,.36,.52),
		Vector3(0,.54,.88),Vector3(0,1.45,.65),Vector3(0,.48,1.98)]
	var seat=sockets[id]
	var facets=[5,8,6,9,4,7,5,12,6,4,7,8,9,5,12][id]
	var frame=mass(seat,Vector3(.53,.53,.27),Color("463529"),0,2)
	frame.material_override.metallic=.83
	for j in facets:
		var phi=j*TAU/facets
		var claw=Vector3(cos(phi),sin(phi),0)
		mass(seat+claw*.246+Vector3.BACK*.057,Vector3(.126,.043,.074),bone,phi,2)
	a.gem=mass(seat+Vector3.BACK*.13,Vector3(.33,.33,.2),Color("6dffea"),PI*.25,0)
	a.gem.mesh=jewel(facets)
	a.gem.scale=Vector3(.37,.45 if id%2==0 else .35,.34)
	a.gem.material_override=ShaderMaterial.new()
	a.gem.material_override.shader=preload("res://prism.gdshader")
	a.gem.material_override.set_shader_parameter("tint",fire)



# Bone-space pivots keep the added silhouettes attached through windup and recoil.
var pivots=[]
var coatings=[]
var fringe=[]
var impulse=0.
var previous_time=-1.
func plumage(pivot,limb,width,index):
	var axis=limb.normalized()
	var fan=axis.cross(Vector3.BACK).normalized()
	if fan.y>0:fan=-fan
	var family=int(id/3.)
	var count=[7,4,5,6,4][family]
	for j in count:
		var t=.18+.69*j/count
		var hinge=Node3D.new()
		pivot.add_child(hinge)
		hinge.position=limb*t+Vector3(0,.23,-.24)*4.*t*(1.-t)
		var span=sin(t*PI)*(.44+width)
		var end=axis*.34+fan*span
		var curve=Vector3.BACK*.14
		var radius=width*.39
		match family:
			0:
				end+=axis*t*.59
				curve+=fan*.18
			1:
				end=Vector3.DOWN*(.53+.66*t)+axis*.27+fan*.26
				curve=Vector3(.19*cos(index+j),0,.23)
				radius=.037
			2:
				end=axis*.38-fan*span*.83
				curve=axis*.13
				radius*=1.38
			3:
				end=axis*.51+fan*span*(1.55 if j%2 else .81)
				curve=Vector3.ZERO
			4:
				end=axis*.44+fan*span*1.23
				curve=Vector3.BACK*.38
		blade(hinge,Vector3.ZERO,end,curve,radius,radius*.37,0.,j%2==1 and id!=7)
		if j%2==0:
			game.detail(hinge,end*.73+curve*.7884,Vector3.ONE*(.044+radius*.26),fire,0,2,true)
		fringe.append([hinge,index*.64-t*2.7,t])

func sail(pivot,limb,i):
	# Span the trailing edge with a cambered, scalloped membrane.
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var axis=limb.normalized()
	var fan=axis.cross(Vector3.BACK).normalized()
	if fan.y>0:fan=-fan
	var span={0:1.04,2:.37,3:.26,5:1.25,9:1.48,10:.39,14:.35}[id]
	if id==9:fan=Vector3(0,-.35,-1.).normalized()
	if id==3 or id==14:fan=Vector3(-limb.z,0,limb.x).normalized()
	for row in 33:
		var t=row/32.
		var spine=limb*t+Vector3(0,.23,-.24)*4.*t*(1.-t)
		var chord=span*pow(maxf(.001,sin(t*PI)),.68)*(1.13-.36*t)
		chord*=.86+.14*absf(cos(t*PI*(8 if id==0 else 6)))
		for col in 10:
			var u=col/9.
			var pos=spine+fan*chord*u+axis*(u*t*.25)
			pos.z+=chord*(.16*sin(u*PI)+.05*u*sin(t*PI*12.))
			st.set_uv(Vector2(t,u))
			st.add_vertex(pos)
			if row and col:
				var k=row*10+col
				for n in [k-11,k-1,k,k-11,k,k-10]:st.add_index(n)
	st.generate_normals()
	st.generate_tangents()
	var sheet=MeshInstance3D.new()
	sheet.mesh=st.commit()
	var material=ShaderMaterial.new()
	material.shader=preload("res://membrane.gdshader")
	material.set_shader_parameter("tissue",game.art.beast_hide(id))
	material.set_shader_parameter("base",skin)
	material.set_shader_parameter("glow",fire)
	material.set_shader_parameter("species",id)
	material.set_shader_parameter("seed",float(i))
	sheet.material_override=material
	pivot.add_child(sheet)

func build_signature():
	for i in [2,8,12,9,2,2,7,3,2,2,6,2,10,5,9][id]:
		var pivot=Node3D.new()
		root.add_child(pivot)
		var side=1 if i%2 else -1
		var a=i*TAU/[2,8,12,9,2,2,7,3,2,2,6,2,10,5,9][id]
		var radial=Vector3(cos(a),sin(a),0)
		var limb=Vector3(side,0,0)
		var width=.14
		match id:
			0:
				pivot.position=Vector3(.34*side,.44,-.24)
				limb=Vector3(side*1.76,.86,-1.16)
				width=.37
			1:
				pivot.position=Vector3(.37*side,.3,-.74)
				limb=Vector3(side*(.7+i*.1),1.2-i*.12,-.9)
			2:
				pivot.position=Vector3.UP*.48
				limb=radial*1.94+Vector3.BACK*.73
				width=.29
			3:
				pivot.position=Vector3(cos(a),.7,sin(a))
				limb=Vector3(.68*cos(a),-1.6,.68*sin(a))
				width=.066
			4:
				pivot.position=Vector3(side*1.35,.24,.68)
				limb=Vector3(.8*side,.13,1.04)
				width=.31
			5:
				pivot.position=Vector3(0,.82,-.4)
				limb=Vector3(side*2.35,.96,-.64)
				width=.44
			6:
				pivot.position=Vector3(.49*cos(a),1.18,.49*sin(a))
				limb=Vector3(.59*cos(a),1.24,.59*sin(a))
				width=.26
			7:
				pivot.position=Vector3.BACK*.86
				limb=Vector3.UP*(1.9-i*.39)
				width=.085
			8:
				pivot.position=Vector3(side*.31,1.,.51)
				limb=Vector3(side*1.14,1.5,-.35)
				for k in 4:blade(pivot,limb*k*.22,Vector3(.44*side,.68,.03),Vector3(.16*side,0,0),.09,.06)
			9:
				pivot.position=Vector3(.51*side,0,0)
				limb=Vector3(side*2.4,.15,-1.24)
				width=.47
			10:
				pivot.position=Vector3.UP*1.31
				limb=radial*1.38+Vector3.FORWARD*.73
			11:
				pivot.position=Vector3(side*.95,.58,.04)
				limb=Vector3(.79*side,.91,-.77)
				width=.36
			12:
				pivot.position=radial*.87+Vector3(0,.54,.6)
				limb=radial*.67+Vector3.BACK*.86
			13:
				pivot.position=Vector3((i-2)*.79,1.46-abs(i-2)*.45,.14)
				limb=Vector3((i-2)*.24,.76,-.28)
			14:
				pivot.position=Vector3(1.43*cos(a),2.,1.43*sin(a))
				limb=Vector3(.84*cos(a),-1.65,.84*sin(a))
		blade(pivot,Vector3.ZERO,limb,Vector3(0,.23,-.24),width,width*.52)
		var tip=game.detail(pivot,limb,Vector3(width*.32,width*.32,width*.99),fire,0,2)
		tip.quaternion=Quaternion(Vector3.BACK,limb.normalized())
		tip.material_override.emission_enabled=true
		tip.material_override.emission=fire*.6
		if id in [0,2,3,5,9,10,14]:sail(pivot,limb,i)
		plumage(pivot,limb,width,i)
		var coating=mat.duplicate()
		coatings.append(coating)
		for piece in pivot.find_children("*","MeshInstance3D",true,false):
			piece.set_meta("breakable",i)
			if piece.material_override==mat:piece.material_override=coating
		pivots.append(pivot)

func crest():
	for side in [-1,1]:
		match id:
			0,1,4:
				var jaw=Vector3(side*.31,.07,.61)
				for k in 5:
					var f=k*.17
					arc(jaw+Vector3(side*f,.14*f,0),Vector3(side*(.3+f),-.51+f,.62),Vector3(side*.22,.19,-.08),.135-.012*k,2.4+f)
			2,10,14:
				for k in 9:
					var h=.6+.19*k
					var p=Vector3(side*(.5+.13*k),h,-.34)
					arc(Vector3(0,.15,0),p,Vector3(side*.42,0,-.18),.096)
					arc(p,Vector3(side*.31,-.48-.12*k,.21),Vector3(.1*side,.22,0),.055,1.8+k*.09)
					mass(p,Vector3(.13,.25,.13),fire)
			3,5,13:
				for k in 10:
					var u=k/9.
					var p=Vector3(side*(.47+.56*sin(u*PI)),.71+u*.44,.48-u*1.17)
					arc(p,Vector3(side*(1.12-.67*u),.86*sin(PI*u)+.25,-.74),Vector3(0,.33,.13),.128,1.2+u)
			7:
				for k in 7:
					var angle=k*.38-1.08
					var ray=Vector3(side*cos(angle),sin(angle),0)
					var p=ray*1.46+Vector3.UP*.54
					arc(p,-ray*.83,Vector3(0,0,-.31),.15)
					mass(p,Vector3(.21,.41,.18),bone,angle*side,2)
					mass(p+Vector3.BACK*.13,Vector3.ONE*.097,fire)
			8,9,11:
				for k in 5:
					var p=Vector3(side*(.35+k*.14),.73,-.28)
					var length=1.44-.17*k
					arc(p,Vector3(side*(.27+.21*k),length,-.65),Vector3(side*.19,-.18,.08),.116)
					arc(p,Vector3(side*.24,length*.75,-.39),Vector3.ZERO,.058)

var limbs=[]
var vertebrae=[]
func stride_leg(side,index,hip,toe,r):
	var knee=hip.lerp(toe,.55)
	if id==8:knee.z+=.21 if index else -.21
	else:knee.y+=1.17 if id==1 else .61
	var thigh=Node3D.new()
	root.add_child(thigh)
	thigh.position=hip
	var shin=Node3D.new()
	thigh.add_child(shin)
	shin.position=knee-hip
	blade(thigh,Vector3.ZERO,knee-hip,Vector3(.07*side,.06,0),r,r*.83)
	blade(shin,Vector3.ZERO,toe-knee,Vector3(.11*side,0,.07),r*.76,r*.65)
	game.detail(shin,Vector3.ZERO,Vector3.ONE*r*1.73,bone,0,2)
	game.detail(shin,toe-knee,Vector3(1.,.76,1.48)*r,skin,0,2)
	for j in 3:
		blade(shin,(toe-knee)*(.16+.13*j),Vector3(.14*side,.12,.02),Vector3.ZERO,.042,.034)
	limbs.append([thigh,shin,side,PI*index+(PI if side<0 else 0.)])

func articulate(first,pivot,offset):
	var joint=Node3D.new()
	root.add_child(joint)
	joint.position=pivot
	for k in range(first,root.get_child_count()-1):
		var part=root.get_child(first)
		part.reparent(joint,false)
		part.position-=pivot
	vertebrae.append([joint,offset])

var fists=[]
func gauntlet(side):
	var shoulder=Node3D.new()
	root.add_child(shoulder)
	shoulder.position=Vector3(side*.93,.53,0)
	var elbow=Vector3(side*.48,-.64,-.18)
	blade(shoulder,Vector3.ZERO,elbow,Vector3(side*.19,0,0),.43,.34)
	var arm=Node3D.new()
	shoulder.add_child(arm)
	arm.position=elbow
	var wrist=Vector3(-side*.16,-.54,.72)
	blade(arm,Vector3.ZERO,wrist,Vector3(0,-.17,0),.49,.42)
	var hand=Node3D.new()
	arm.add_child(hand)
	hand.position=wrist
	game.detail(hand,Vector3.ZERO,Vector3(.94,.74,.66),skin,0,2)
	game.detail(hand,Vector3(-side*.39,-.08,.24),Vector3(.34,.58,.41),bone,-side*.54,2)
	for band in 3:
		game.detail(hand,Vector3(0,.29,-.23-band*.095),Vector3(.86-band*.08,.42,.09),bone,0,2)
	for j in 4:
		var knuckle=Vector3((j-1.5)*.257,-.06,.34+.06*sin(j))
		var finger=game.detail(hand,knuckle,Vector3(.25,.65,.49),bone,0,2)
		finger.mesh=carapace()
		finger.material_override=finish_shell(bone)
		for joint in [-1,1]:
			var plate=game.detail(hand,knuckle+Vector3(0,joint*.154,.116),Vector3(.246,.149,.256),skin,0,2)
			plate.material_override=finish_shell(skin)
		game.detail(hand,knuckle+Vector3(0,.09,.24),Vector3(.11,.19,.05),fire,0,2,true)
		blade(hand,knuckle,Vector3(.08*side,.59,-.34),Vector3.ZERO,.121,.092)
	fists.append([shoulder,arm,side,hand])

func animate(a,t):
	var rage=1.-a.hp/float(a.max)
	var phase=t*(1.+id*.023)
	var breath=sin(phase*2.)
	match id:
		0:root.rotation.y=.08*sin(phase*2.)
		1:root.rotation.y=.17*sin(phase*3.1)
		2:root.rotation.z=phase*.42
		3:root.scale=Vector3(1.-breath*.15,1.+breath*.19,1.-breath*.15)
		4:root.rotation.y=.28*sin(phase*1.7)
		5:root.rotation.z=.21*sin(phase)
		6:root.scale.y=1.+.14*abs(breath)
		8:root.rotation.z=.11*sin(phase*2.6)
		9:root.rotation.z=.33*sin(phase*1.42)
		10:root.position.x=.31*sin(phase)
		11:root.rotation.z=.076*sin(phase*2.)
		12:root.rotation.z=-phase*.85
		13:root.rotation.y=.33*sin(phase*1.31)
		14:root.rotation.y=.1*sin(phase*.71)
	a.gem.rotation.z=PI*.25+.17*sin(t*3.)
	a.gem.material_override.set_shader_parameter("power",smoothstep(.0,.85,.85-a.cd))
	var wind=smoothstep(0.,.86,.86-a.cd)
	var snap=maxf(0.,1.-(t-a.last_cast)*4.)
	var action_t=clampf(a.clock/maxf(.001,a.duration),0.,1.)
	var draw=smoothstep(0.,1.,action_t) if a.action=="coil" else 0.
	var swing=0.
	if a.action in ["dive","rush"]:
		swing=smoothstep(.37,.96,action_t) if a.jump else smoothstep(0.,.42,action_t)
		draw=1.-swing
	if a.action=="rest":swing=1.-smoothstep(0.,.82,action_t)
	for leg in limbs:
		var step=a.gait*.38+leg[3]
		var lift=maxf(0.,sin(step))
		leg[0].rotation.x=.34*cos(step)+.08*sin(phase*2.+leg[3])
		leg[0].rotation.z=leg[2]*(.19*lift-.15*draw+.29*swing)
		leg[1].rotation.x=-.57*lift+.32*draw
		leg[1].rotation.z=leg[2]*(.26*lift+.31*draw)
	for joint in vertebrae:
		var offset=joint[1]
		if id==2:
			var fold=.19*sin(phase*2.+offset*3.)+.66*draw-.31*swing
			joint[0].rotation=Vector3(sin(offset),-cos(offset),0)*fold
		else:
			joint[0].rotation=Vector3(.16*sin(phase*2.+offset)-.32*draw+.4*swing,.22*sin(phase+offset),.14*cos(phase*1.4+offset))
	for fist in fists:
		var side=fist[2]
		var power=1. if side==a.sideway else .23
		fist[0].rotation.x=-.19+.12*sin(phase*2.+side)+power*(-2.32*draw+.31*swing)
		fist[0].rotation.z=side*(.18+.65*draw*power-.49*swing*power)
		fist[1].rotation.x=-.48-.94*draw*power+.91*swing*power
		fist[3].rotation.x=-fist[0].rotation.x-fist[1].rotation.x+.21*draw-.27*swing
	var flex=wind-snap+.95*draw-.82*swing
	var dt=clampf(t-previous_time,0.,.08)
	previous_time=t
	impulse=lerpf(impulse,1. if a.action in ["rush","dive"] else 0.,1.-exp(-dt*9.))
	root.rotation.x=.29*swing-.16*draw+.075*breath+.34*impulse-.17*wind+.24*snap+(.22*pow(maxf(0.,cos(phase*3.)),5.) if id==0 else 0.)
	for chain in tendons:
		for k in range(1,4):
			var wave=phase*3.7+chain[1]-k*.88
			var curl=(.14+.09*rage)*sin(wave)+.12*flex-.13*impulse
			chain[0].set_bone_pose_rotation(k,Quaternion(Vector3.RIGHT,curl)*Quaternion(Vector3.UP,.11*cos(wave)))
	for f in fringe:
		var cycle=phase*3.2+f[1]
		f[0].rotation.x=(.21*sin(cycle)+.085*sin(cycle*1.63)+.56*impulse-.37*flex)*f[2]
		f[0].rotation.y=.19*cos(cycle*.88)+.31*snap*f[2]
	for i in pivots.size():
		var pivot=pivots[i]
		var side=1 if i%2 else -1
		var beat=sin(t*3.4+i*.82)
		match id:
			0:pivot.rotation.z=side*(.42*sin(t*9.)+.8*flex)
			1:pivot.rotation.x=.44*beat+.75*flex
			2:pivot.rotation.z=.19*beat+flex*.79
			3:pivot.rotation.x=.38*beat-.61*wind
			4:pivot.rotation.y=side*(.33*beat-.94*flex)
			5:pivot.rotation.z=side*(.32*breath-.58*flex)
			6:pivot.position.y=1.18+.15*beat+.7*wind
			7:pivot.rotation.z=-t*(i+1)*.52-flex*1.9
			8:pivot.rotation.x=.17*breath+.74*flex
			9:pivot.rotation.z=side*(.5*breath+.69*flex)
			10:pivot.rotation.z=-phase*.75+flex
			11:pivot.rotation.x=-.17*beat-1.08*flex
			12:pivot.rotation.z=.48*beat+flex
			13:pivot.rotation.x=.33*beat+(.9*flex if i==a.volley%5 else 0.)
			14:pivot.rotation.x=.31*beat+cos(i)*flex
	mat.set_shader_parameter("rage",rage)
	for coating in coatings:coating.set_shader_parameter("rage",rage)
	lamp.light_energy=draw*9.+wind*5.+1.6+rage*2.+.45*sin(t*5)
	for j in joints:
		if j[1]==0:j[0].rotation.z=t*(.39+rage)
		else:j[0].rotation.y=.22*sin(t*j[1]+j[2])