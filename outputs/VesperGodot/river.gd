extends RefCounted
const BRIDGES=[26.,16.,1.,-9.,-24.,-35.]
var water
var wheel
var town
var g
var fish=[]
var last_splash=-5.

func banks(game):
	# A 2.45 m bed below the quays, with solid banks on all four sides.
	for side in [-1,1]:
		game.solid(Vector3(51.3*side,-1.5,0),Vector3(97.4,3.,188))
	game.solid(Vector3(0,-1.5,65.),Vector3(5.2,3.,58.))
	game.solid(Vector3(0,-1.5,-71.),Vector3(5.2,3.,46.))
	game.solid(Vector3(0,-2.95,-6.),Vector3(5.2,1.,84.))

func road_y(x,arch):
	return .075+arch*(1.-x*x/12.96)

func bridge(z,index):
	var arch=[.49,.73,.42,.59,.78,.56][index]
	var dye=Color(["24726e","a6412b","285974","754330","276759","86413d"][index])
	var brass=town.brass
	var width=3.12 if index==1 else 2.64
	for j in 24:
		var x=-3.6+j*.3
		var a=Vector3(x,road_y(x,arch),z)
		var b=Vector3(x+.3,road_y(x+.3,arch),z)
		var rot=atan2(b.y-a.y,.3)
		var mid=(a+b)*.5
		var basis=Basis(Vector3.BACK,rot)
		town.trim(mid-Vector3.UP*.075,Vector3(.302,.15,width),Color("c38a59").darkened(.095*(j%3)),basis)
		if j%4==0:
			var end=Vector3(x+1.2,road_y(x+1.2,arch),z)
			var body=g.solid((a+end)*.5-Vector3.UP*.093,Vector3(a.distance_to(end)+.02,.224,width))
			body.rotation.z=atan2(end.y-a.y,1.2)
		for s in [-1,1]:
			var edge=Vector3.BACK*s*(width*.5-.064)
			town.trim(mid+edge-Vector3.UP*.233,Vector3(.31,.36,.25),dye,basis)
			town.trim(mid+edge-Vector3.UP*.39,Vector3(.31,.053,.29),brass,basis)
			town.beam(a+edge+Vector3.UP*.94,b+edge+Vector3.UP*.94,.104,dye)
			town.beam(a+edge+Vector3.UP*.997,b+edge+Vector3.UP*.997,.052,brass)
			town.beam(a+edge+Vector3.UP*.29,b+edge+Vector3.UP*.29,.064,dye)
			var post=a+edge
			if j%4==0 or j==23:
				town.trim(post+Vector3.UP*.49,Vector3(.15,1.18,.15),dye)
				town.trim(post+Vector3.UP*1.08,Vector3(.19,.084,.19),brass)
				if j in [0,23]:town.lantern(post+Vector3.UP*1.31,.24)
			else:
				town.beam(post+Vector3.UP*.3,post+Vector3.UP*.94,.042,brass)
			if j%4==0:
				var barrier=g.solid(mid+edge+Vector3(.45,.43,0),Vector3(1.25,1.02,.12))
				barrier.rotation.z=rot

func build(refuge):
	town=refuge
	g=town.g
	var surface=MeshInstance3D.new()
	surface.mesh=PlaneMesh.new()
	surface.mesh.size=Vector2(5.22,84.)
	surface.mesh.subdivide_width=32
	surface.mesh.subdivide_depth=384
	surface.position=Vector3(0,-.31,-6.)
	surface.layers=2
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var volume=FogVolume.new()
	volume.position=Vector3(0,-1.38,-6.)
	volume.size=Vector3(5.2,2.14,84.)
	volume.material=FogMaterial.new()
	volume.material.density=.19
	volume.material.albedo=Color("50ac9c")
	g.add_child(volume)
	water=ShaderMaterial.new()
	water.shader=preload("res://river.gdshader")
	water.set_shader_parameter("ripple",g.art.maps("cobblestone_floor_03")[1])
	water.set_shader_parameter("canal",g.canal.get_texture())
	g.canal.mirrors.append(water)
	surface.material_override=water
	g.add_child(surface)
	town.trim(Vector3(0,-2.6,-6),Vector3(5.32,.31,84.1),Color("7e9074"),Basis.IDENTITY,4)
	for z in [-48.,36.]:
		town.trim(Vector3(0,-1.2,z),Vector3(5.3,2.5,.22),Color("92816a"),Basis.IDENTITY,4)
		for i in 15:town.trim(Vector3(i*.34-2.38,-.46,z+(.18 if z<0 else -.18)),Vector3(.09,1.12,.09),town.oak)
	for s in [-1,1]:
		for j in 84:
			var z=j-47.5
			for row in 5:
				town.trim(Vector3(s*2.79,-.245-row*.49,z+.24*(row%2)),Vector3(.43,.48,.984),Color("b8a489").darkened(.105*row+.08*sin(j*11.)),Basis.IDENTITY,4)
			town.trim(Vector3(s*2.76,.033,z),Vector3(.43,.112,.993),Color("ceb898"),Basis.IDENTITY,3)
			var clear=true
			for crossing in BRIDGES:
				if abs(z-crossing)<2.2:clear=false
			if not clear:continue
			if j%3==0:
				for k in 8:
					var v=Vector3(s*(2.27+.16*cos(k)),.13,z+.16*k)
					shrub(v-Vector3.UP*.26,.86,j+k)
					if k%3==0:town.trim(v+Vector3.UP*.27,Vector3.ONE*.15,Color("ffb28e"),Basis.IDENTITY,1)
			if j%6==0:
				var p=Vector3(s*2.78,0,z)
				town.trim(p+Vector3.UP*.43,Vector3(.22,.96,.22),town.oak)
				town.lantern(p+Vector3.UP*1.08,.24)
	for j in 230:
		town.trim(Vector3(2.31*sin(j*17.84),-2.37,35.-j*.36),Vector3(.59,.38,.48),Color("86967d").darkened(.21*cos(j)),Basis.IDENTITY,1)
	for i in BRIDGES.size():bridge(BRIDGES[i],i)
	for j in 18:
		var carp=Node3D.new()
		g.add_child(carp)
		var hue=Color("f79f39") if j%3 else Color("fff7dd")
		g.detail(carp,Vector3.ZERO,Vector3(.15,.16,.51),hue,0,2)
		g.detail(carp,Vector3(0,.044,.073),Vector3(.143,.107,.18),Color("dc4b29"),0,2)
		var tail=g.detail(carp,Vector3(0,0,-.26),Vector3(.19,.065,.17),hue,0,2)
		fish.append([carp,tail])
	mill()
	hall(-54.,1)
	hall(42.,-1)
	town=null

func rosette(o,sign_z,dye,greenhouse):
	var z=-sign_z*4.63
	var h=o+Vector3(0,3.37,z)
	var gold=town.brass
	var wood=town.oak
	for j in 48:
		var theta=TAU*j/48.
		var dir=Vector3(cos(theta),sin(theta),0)
		var rot=Basis(Vector3.BACK,theta)
		var pane=Color("f7bf6d") if j%6<3 else Color("81d1bc") if greenhouse else Color("ef7962")
		town.trim(h+dir*.87,Vector3(1.59,.23,.06),pane,rot,9)
		town.trim(h+dir*1.72,Vector3(.19,.236,.21),wood,rot)
		town.trim(h+dir*1.59,Vector3(.08,.219,.24),gold,rot)
		if j%4==0:
			town.trim(h+dir*.91+Vector3.BACK*.105*sign_z,Vector3(1.31,.064,.12),wood,rot)
			town.trim(h+dir*1.32+Vector3.BACK*.164*sign_z,Vector3(.166,.166,.052),gold,rot*Basis(Vector3.BACK,PI/4))
		if j%4==2:
			town.trim(h+dir*.84+Vector3.BACK*.112*sign_z,Vector3(.95,.28,.041),dye,rot,1)
	town.trim(h+Vector3.BACK*.16*sign_z,Vector3(.72,.72,.26),gold,Basis.IDENTITY,1)
	for side in [-1,1]:
		var shelf=o+Vector3(side*4.11,0,z+.41*sign_z)
		for s in [-1,1]:
			town.trim(shelf+Vector3(s*1.66,1.98,0),Vector3(.14,3.96,.68),wood)
		for level in 5:
			var p=shelf+Vector3.UP*(.41+level*.81)
			town.trim(p,Vector3(3.38,.098,.78),wood)
			town.trim(p+Vector3.BACK*.39*sign_z,Vector3(3.43,.04,.062),gold)
			for k in 7:
				var pot=p+Vector3((k-3)*.417,.243,0)
				var tint=Color(["e1be8b","467c77","862f29","457995"][(level+k)%4])
				town.trim(pot,Vector3(.33,.41,.33),tint,Basis.IDENTITY,1)
				town.trim(pot+Vector3.UP*.175,Vector3(.24,.074,.24),gold)
				if greenhouse:shrub(pot+Vector3.UP*.21,.29,k+level)
		g.solid(shelf+Vector3.UP*2.,Vector3(3.4,4.,.76))
		town.lantern(shelf+Vector3.UP*4.26,.33)
	var counter=o+Vector3(0,.61,-sign_z*2.7)
	town.trim(counter,Vector3(4.3,1.22,.96),dye)
	g.solid(counter,Vector3(4.3,1.22,.96))
	for y in [-.54,.48,.62]:
		town.trim(counter+Vector3.UP*y,Vector3(4.47,.077,1.08),gold if y<.6 else wood)
	for j in 13:
		var item=counter+Vector3((j-6)*.312,.79,.19*cos(j))
		if greenhouse:
			town.trim(item,Vector3(.27,.29,.27),Color("eb9741"),Basis.IDENTITY,1)
			town.trim(item+Vector3.UP*.13,Vector3(.08,.14,.08),Color("5a8b39"),Basis(Vector3.BACK,.81),10)
		elif j%2==0:
			town.trim(item-Vector3.UP*.088,Vector3(.36,.03,.35),gold,Basis.IDENTITY,1)
			town.trim(item,Vector3(.245,.211,.242),Color("efe3c1"),Basis.IDENTITY,1)
			town.trim(item+Vector3.UP*.072,Vector3(.205,.023,.205),Color("6d3e24"),Basis.IDENTITY,1)
	for k in range(-4,5):town.trim(counter+Vector3(.45*k,0,.49*sign_z),Vector3(.25,.25,.053),gold,Basis(Vector3.BACK,PI*.25))
	for s in [-1,1]:
		for j in 12:
			var foot=o+Vector3(s*2.02,.067,j*.49-1.42)
			town.trim(foot,Vector3(.26,.018,.26),gold,Basis(Vector3.UP,PI/4))
	town.trim(o+Vector3(0,.064,1.1),Vector3(3.8,.024,6.42),dye,Basis.IDENTITY,6)

func shrub(p,size,k):
	for j in 9:
		var a=j*2.4+k*.71
		var basis=Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,.32+.1*j)
		town.trim(p,Vector3(.27+.1*sin(a),.58+.31*cos(j*2.7),.67)*size,Color("487539").lerp(Color("acc546"),.48+.38*sin(a)),basis,10)

func hall(z,sign_z):
	var o=Vector3(0,0,z)
	var greenhouse=sign_z==1
	var dye=Color("246962") if greenhouse else Color("973f32")
	var gold=town.brass
	var wood=town.oak
	for j in 35:
		town.trim(o+Vector3(j*.4-6.8,.026,0),Vector3(.391,.052,10),Color("b38a64"))
	for s in [-1,1]:
		var rot=Basis(Vector3.BACK,-s*.55)
		var center=o+Vector3(s*3.68,6.6,0)
		var roof=g.solid(center,Vector3(8.7,.24,11.4))
		roof.rotation.z=-s*.55
		for j in 24:
			var p=center+Vector3.BACK*(j*.47-5.39)
			if not greenhouse:town.trim(p,Vector3(8.72,.22,.52),dye.lightened(.18),rot,5)
			if j%3==0:town.trim(p,Vector3(8.82,.31,.146),gold,rot)
		if greenhouse:
			var pane=g.detail(g,center,Vector3(8.69,.062,11.4),Color("87e2cc"),-s*.55)
			pane.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			pane.material_override.albedo_color=Color(.43,.88,.79,.29)
			pane.material_override.roughness=.13
			for i in 7:town.trim(center+rot*Vector3(i*1.32-3.96,0,0),Vector3(.068,.13,11.45),dye,rot)
		for j in 5:
			var p=o+Vector3(s*6.37,0,j*2.39-4.78)
			town.wall(p+Vector3.UP*2.63,Vector3(.32,5.26,.32))
			for y in [.23,.48,4.52,4.87]:town.trim(p+Vector3.UP*y,Vector3(.49,.16,.49),gold)
			town.beam(p+Vector3.UP*3.44,p+Vector3(-s*1.84,5.16,0),.19,dye)
			if j%2==0:town.lantern(p+Vector3(-.43*s,3.54,0),.42)
		town.wall(o+Vector3(s*6.51,.61,0),Vector3(.32,1.22,9.7),1)
		town.wall(o+Vector3(s*4.32,2.51,sign_z*4.86),Vector3(4.62,5.02,.29),0)
		for back in [-1,1]:
			var p=o+Vector3(0,0,back*4.95)
			town.beam(p+Vector3.UP*8.81,p+Vector3(s*7.42,4.3,0),.32,dye)
			town.beam(p+Vector3.UP*5.,p+Vector3(s*6.56,5.,0),.37,wood)
			for k in 8:
				var x=s*(.41+.79*k)
				town.trim(p+Vector3(x,6.84-.3*abs(x),0),Vector3(.098,3.63-.6*abs(x),.12),gold)
		for j in 3:
			var foot=o+Vector3(4.55*s,0,j*2.9-2.9)
			if greenhouse:
				town.trim(foot+Vector3.UP*.43,Vector3(2.26,.84,2.12),wood)
				for k in 21:
					var f=foot+Vector3(.76*cos(k*2.4),.84,.76*sin(k*2.4))
					var end=f+Vector3(.3*cos(k),.92+.57*sin(k*3.7),.33*sin(k))
					town.beam(f,end,.04,Color("3c6a37"))
					shrub(end-Vector3.UP*.23,1.14,k)
					town.trim(end+Vector3.UP*.43,Vector3.ONE*.29,Color("ffa658"),Basis.IDENTITY,1)
			else:
				town.trim(foot+Vector3.UP*.78,Vector3(2.11,.16,1.24),wood)
				for k in [-1,1]:
					town.trim(foot+Vector3(k*.72,.37,0),Vector3(.16,.74,.87),wood)
					town.trim(foot+Vector3(k*.5,.92,0),Vector3(.16,.17,.16),Color("e2d5b4"),Basis.IDENTITY,1)
					town.trim(foot+Vector3(0,.27,k*.94),Vector3(1.82,.53,.44),dye)
				town.trim(foot+Vector3.UP*1.,Vector3(.46,.38,.41),gold,Basis.IDENTITY,1)
			g.solid(foot+Vector3.UP*.41,Vector3(2.13,.82,2.15))
	town.wall(o+Vector3(0,2.49,-sign_z*4.88),Vector3(13.,4.98,.32),1)
	for i in 11:
		var p=o+Vector3(0,0,i-5)
		town.beam(p+Vector3.UP*8.68,p+Vector3.UP*(5.14+.7*cos(i)),.035,gold)
		town.lantern(p+Vector3.UP*(4.82+.7*cos(i)),.44)
	rosette(o,sign_z,dye,greenhouse)
	town.light(o+Vector3.UP*3.4,8.)
	var title=Label3D.new()
	title.text="Orangerie des sources" if greenhouse else "Maison du thé"
	title.font_size=56
	title.pixel_size=.012
	title.position=o+Vector3(0,4.12,sign_z*5.31)
	title.rotation.y=0. if greenhouse else PI
	title.modulate=Color("ffdfa2")
	g.add_child(title)
	town.trim(o+Vector3(0,4.12,sign_z*5.17),Vector3(7.5,1.09,.24),dye)

func mill():
	wheel=Node3D.new()
	g.add_child(wheel)
	wheel.position=Vector3(1.82,.94,-4.24)
	g.solid(wheel.position,Vector3(1.09,3.54,3.35))
	for i in 36:
		var a=i*TAU/36
		var ray=Vector3(0,cos(a),sin(a))
		for s in [-1,1]:
			var p=ray*1.63+Vector3.RIGHT*.45*s
			g.detail(wheel,p,Vector3(.138,.17,.302),town.oak).rotation.x=a
			if i%3==0:
				g.detail(wheel,p*.5+Vector3.RIGHT*.225*s,Vector3(.108,1.65,.105),Color("a15c32")).rotation.x=a
				g.detail(wheel,p,Vector3(.18,.093,.088),town.brass,0,2)
		if i%2==0:g.detail(wheel,ray*1.73,Vector3(1.03,.38,.095),Color("7b3b20")).rotation.x=a+.21
	g.detail(wheel,Vector3(.44,0,0),Vector3(.39,2.19,.39),town.brass,PI*.5,1)

func tick(t):
	wheel.rotation.x=.46*t
	water.set_shader_parameter("swimmer",g.motor.position)
	for j in fish.size():
		var a=t*.22+j*1.47
		var carp=fish[j][0]
		carp.position=Vector3(1.68*sin(a),-.81+.19*cos(a*3.),-6.+j*1.44+3.4*cos(a))
		carp.rotation.y=atan2(1.68*cos(a),-3.4*sin(a))
		fish[j][1].rotation.y=.52*sin(t*7.+j)

func swim(move,dt,rise):
	var p=g.motor.position
	if p.y>-.42 or abs(p.x)>2.61:return move
	if g.vy< -3. and g.elapsed-last_splash>.8:
		last_splash=g.elapsed
		g.sfx(138,.12)
	if rise:g.vy=10.6
	else:g.vy=lerpf(g.vy,clampf((-1.24-p.y)*6.,-2.,4.),1.-exp(-dt*12.))
	return move*.65+Vector3.BACK*.51
