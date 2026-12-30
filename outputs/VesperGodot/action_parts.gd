extends RefCounted

var wheel
var lever
var spring
var angle=0.
var previous=0
var finish=[]
var solids=[]
func piece(parent,p,size,index,round_part=false):
	var part=MeshInstance3D.new()
	part.mesh=solids[int(round_part)]
	part.material_override=finish[index]
	parent.add_child(part)
	part.position=p
	part.scale=size
	return part

func build(g):
	var cylinder=CylinderMesh.new()
	cylinder.height=1.
	cylinder.radial_segments=24
	cylinder.top_radius=.5
	cylinder.bottom_radius=.5
	solids=[BoxMesh.new(),cylinder]
	for color in ["212329","82898a","c18b49","55352b"]:
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(color)
		m.metallic=.54
		m.emission_enabled=true
		m.emission=Color(color)
		m.emission_energy_multiplier=.095
		m.roughness=.32 if finish.size() else .54
		m.normal_enabled=true
		m.normal_texture=g.art.maps("brown_leather")[1]
		m.normal_scale=.18
		finish.append(m)
	var mount=Vector3(-.092,.039,-.05)
	piece(g.gun,mount,Vector3(.034,.033,.223),0)
	for y in [-1,1]:
		piece(g.gun,mount+Vector3(-.018,y*.015,0),Vector3(.005,.005,.224),1)
		for j in 3:
			var p=mount+Vector3(-.022,y*.012,j*.091-.09)
			piece(g.gun,p,Vector3(.01,.004,.01),2,true).rotation.z=PI*.5
			piece(g.gun,p-Vector3.RIGHT*.0023,Vector3(.001,.002,.008),0).rotation.x=.67*j
	wheel=Node3D.new()
	g.gun.add_child(wheel)
	wheel.position=mount+Vector3(-.022,.004,.069)
	piece(wheel,Vector3.ZERO,Vector3(.048,.019,.048),2,true).rotation.z=PI*.5
	piece(wheel,Vector3.LEFT*.011,Vector3(.034,.005,.034),0,true).rotation.z=PI*.5
	for i in 16:
		var a=i*TAU/16
		var point=Vector3(0,cos(a),sin(a))
		piece(wheel,point*.024,Vector3(.018,.004,.005),1).rotation.x=a
		if i%2==0:piece(wheel,Vector3.LEFT*.014+point*.012,Vector3(.002,.006,.002),2).rotation.x=a
	lever=Node3D.new()
	g.rotor.add_child(lever)
	lever.position=Vector3(-.105,.019,0)
	piece(lever,Vector3.LEFT*.014,Vector3(.039,.011,.014),1)
	for i in 7:
		piece(lever,Vector3(-.034,.001,i*.005-.015),Vector3(.018,.018,.005),2 if i%3==0 else 0,true).rotation.x=PI*.5
	spring=Node3D.new()
	g.gun.add_child(spring)
	spring.position=mount+Vector3(-.013,.028,-.118)
	piece(spring,Vector3.BACK*.064,Vector3(.009,.128,.009),0,true).rotation.x=PI*.5
	for i in 16:
		piece(spring,Vector3.BACK*(.004+i*.008),Vector3(.016,.003,.016),1,true).rotation.x=1.48
	for i in 5:
		piece(g.clip,Vector3(-.039,-.035+i*.016,0),Vector3(.006,.005,.062),2 if i==4 else 0)
	previous=g.fired

func tick(g,dt,kick,pull,tilt):
	if g.fired!=previous:
		angle+=PI*.25
		previous=g.fired
	wheel.rotation.x=lerpf(wheel.rotation.x,angle+pull*PI*.5,1.-exp(-22.*dt))
	lever.rotation.z=-.66*tilt-.25*kick
	spring.scale.z=clampf(1.+.38*kick-.48*pull,.43,1.52)
