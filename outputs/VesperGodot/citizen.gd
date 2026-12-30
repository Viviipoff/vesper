extends Node3D
var head
var torso
var eyes=[]
var limbs=[]
var id
var gait=0.
var stride=0.
var mats={}
var shapes=[]
var gold=Color("df9d42")
var ink=Color("201729")
var leather=Color("733e29")
var ivory=Color("ffdda5")

func joint(parent,x,y,z):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=Vector3(x,y,z)
	return n

func part(parent,x,y,z,w,h,d,c,angle=0.,shape=0,cloth=""):
	var n=MeshInstance3D.new()
	parent.add_child(n)
	n.mesh=shapes[shape]
	n.position=Vector3(x,y,z)
	n.rotation.z=angle
	n.scale=Vector3(w,h,d)
	var key=[c,cloth]
	if not mats.has(key):
		var m=StandardMaterial3D.new()
		m.albedo_color=c
		m.roughness=.76
		if c==gold:
			m.metallic=.55
			m.roughness=.31
		if c==ink:m.roughness=.19
		if cloth!="":
			var maps=get_parent().art.maps(cloth)
			m.normal_enabled=true
			m.normal_texture=maps[1]
			m.normal_scale=.82
			m.roughness_texture=maps[2]
			m.uv1_scale=Vector3(2,1,1)
			m.albedo_texture=maps[0]
			m.albedo_color=c*(1.72 if cloth=="fabric_pattern_07" else 2.6)
			m.albedo_color.a=1.
		mats[key]=m
	n.material_override=mats[key]
	n.visibility_range_end=14. if maxf(w,h)<.1 else 48.
	return n

func tailor(i,dye):
	id=i
	var orb=SphereMesh.new()
	orb.radial_segments=18
	orb.rings=10
	var coat=CylinderMesh.new()
	coat.top_radius=.35
	coat.bottom_radius=.5
	coat.height=1.
	coat.radial_segments=24
	shapes=[orb,coat,BoxMesh.new()]
	var fabric="fabric_pattern_07"
	var hide="brown_leather"
	if i in [10,11,12]:dye=Color(["257664","af4e32","4266a1"][i-10])
	var feather=Color(["754536","424263","ad5e31","574044","35616a","947258"][i%6])
	var bib=Color(["ffda94","e6d7cd","ffefbd"][i%3])
	var trim=Color(["dc743e","63c1ae","e6b153","87a8db"][i%4])
	var width=.92+.055*(i%5)
	torso=joint(self,0,.8,0)
	torso.scale.x=width
	part(torso,0,.18,0,.72,.72,.55,dye,0,1,fabric)
	part(torso,0,-.16,0,.73,.038,.56,gold,0,1)
	part(torso,0,.11,0,.65,.107,.52,leather,0,1,hide)
	part(torso,0,.11,.265,.118,.089,.034,gold,0,2)
	part(torso,0,.11,.285,.077,.049,.015,leather,0,2)
	part(torso,0,.46,0,.88,.25,.63,dye.lightened(.11),0,1,fabric)
	part(torso,0,.345,0,.89,.036,.64,gold,0,1)
	part(torso,0,.55,0,.72,.19,.61,trim,.06)
	part(torso,0,.44,.319,.117,.117,.045,gold)
	part(torso,0,.44,.343,.073,.073,.026,dye)
	head=joint(torso,0,.83,0)
	part(head,0,0,0,.77,.66,.64,feather)
	for s in [-1,1]:
		var leg=joint(self,s*.155,.69,0)
		var knee=joint(leg,0,-.31,0)
		var arm=joint(torso,s*.33,.42,0)
		limbs.append([leg,knee,arm,s])
		part(leg,0,-.15,0,.214,.43,.22,ink)
		part(knee,0,-.118,0,.19,.315,.21,leather,0,1,hide)
		part(knee,0,-.017,0,.23,.055,.25,trim,0,1)
		part(knee,0,-.285,.056,.23,.185,.365,leather,0,0,hide)
		part(knee,0,-.355,.056,.24,.055,.37,ink,0,1)
		part(arm,s*.055,-.215,.024,.237,.56,.27,dye,s*.22,0,fabric)
		part(arm,s*.085,-.37,.095,.205,.076,.24,gold,s*.14,1)
		part(arm,s*.078,-.455,.14,.18,.238,.195,leather)
		for j in 3:
			part(head,s*(.26-.052*j),.212,-.044,.125,.43-.064*j,.159,feather.lightened(j*.08),-s*(.55-.08*j))
			part(head,s*(.29-.025*j),-.095-.044*j,.096,.134,.275,.16,bib.darkened(.13*j),s*.62)
		part(head,s*.149,-.021,.239,.39,.45,.17,bib,-s*.2)
		part(head,s*.149,.014,.31,.248,.251,.075,feather)
		var eye=joint(head,s*.149,.014,.346)
		eyes.append(eye)
		part(eye,0,0,0,.194,.207,.045,gold if i%2==0 else Color("75e1ce"))
		part(eye,0,0,.019,.136,.167,.04,ink)
		part(eye,-.026,.041,.039,.043,.043,.011,Color.WHITE)
		part(head,s*.163,.144,.309,.317,.085,.098,feather.lightened(.16),s*.19)
		for j in 3:part(head,s*(.114+.046*j),-.148+.015*j,.316,.024,.041,.017,feather,s*.34)
	part(head,0,-.09,.355,.101,.166,.14,gold)
	part(head,0,-.148,.369,.072,.118,.084,Color("c67826"),PI,1)
	if i in [1,10,4,8,12,23]:
		part(head,0,.24,0,1.04,.077,.88,leather)
		part(head,0,.324,0,.6,.203,.53,dye,0,1,fabric)
		part(head,0,.299,0,.608,.053,.54,trim,0,1)
		for j in 3:part(head,.265+j*.035,.389,.15,.066,.31-j*.05,.074,trim.lightened(.14*j),-.47-j*.18)
	elif i in [2,5,9,13,22,25]:
		part(head,0,.278,0,.762,.234,.627,dye,.17,0,fabric)
		part(head,.08,.401,0,.101,.074,.114,gold)
		for s in [-1,1]:
			var ring=MeshInstance3D.new()
			head.add_child(ring)
			var mesh=TorusMesh.new()
			mesh.inner_radius=.108
			mesh.outer_radius=.122
			mesh.rings=28
			mesh.ring_segments=8
			ring.mesh=mesh
			ring.rotation.x=PI*.5
			ring.position=Vector3(s*.149,.014,.39)
			ring.material_override=mats[[gold,""]]
		part(head,0,.021,.39,.084,.019,.019,gold,0,2)
	else:
		part(head,0,.222,0,.765,.092,.628,dye,0,1,fabric)
		part(head,0,.231,.315,.104,.104,.032,gold,PI/4,2)
	for s in [-1,1]:
		for j in 4:
			part(torso,s*(.064+j*.065),.366,.318-j*j*.009,.046,.048,.014,trim,PI/4,2)
	for j in 3:
		part(torso,0,.01-j*.064,.278,.029,.029,.02,gold)
	var hand=limbs[1][2]
	if i in [6,11] or (i>=15 and i<22):
		part(hand,.076,-.36,.231,.046,.53,.046,leather,0,1)
		part(hand,.076,-.137,.231,.315,.129,.135,Color("596072"),0,2)
		part(hand,.076,-.137,.231,.067,.143,.15,gold,0,2)
	elif i in [1,4,10]:
		part(hand,.076,-.36,.246,.197,.231,.186,Color("319d88"))
		part(hand,.076,-.238,.246,.092,.108,.092,gold,0,1)
		for s in [-1,1]:part(hand,.076+s*.048,-.131,.246,.059,.19,.053,Color("84c355"),-s*.6)
	else:
		part(hand,.05,-.36,.235,.223,.306,.075,ivory,0,2)
		for z in [.19,.28]:
			part(hand,.05,-.36,z,.25,.33,.02,leather,0,2,hide)
		part(hand,.05,-.36,.299,.082,.082,.014,gold,PI/4,2)

func animate(t,dt,player):
	var v=to_local(player)
	if v.length_squared()>1600:return
	var phase=t*1.95+id
	var focus=v.length()<4. and v.z>0.
	var blend=1.-exp(-dt*6.)
	head.rotation.y=lerp_angle(head.rotation.y,clampf(atan2(v.x,v.z),-.73,.73) if focus else .23*sin(phase*.52),blend)
	head.rotation.z=.063*sin(phase*.78)+(.11 if focus else 0.)
	head.rotation.x=.047*cos(phase)
	torso.position.y=.8+.009*sin(phase)
	var blink=clampf(absf(fmod(t+id*.93,3.8)-1.9)*13.,.04,1.)
	for eye in eyes:eye.scale.y=blink
	for limb in limbs:
		var s=limb[3]
		var step=cos(stride)*s*gait
		var bend=maxf(0.,sin(stride)*s)*gait*.64
		limb[0].rotation.x=-step*.51+.4*bend
		limb[1].rotation.x=-bend
		var greet=.67 if focus and s>0 else 0.
		limb[2].rotation.x=lerpf(limb[2].rotation.x,-.14-greet+.09*s*sin(phase)+.42*step,blend)
