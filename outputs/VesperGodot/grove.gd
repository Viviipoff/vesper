extends RefCounted
var rng=RandomNumberGenerator.new()
var world
var batches={}
var surfaces={}
var ground
var gates=[]
var gate_cd=0.
var seedling
var relic
var sanctuary
var attuned=0.
var next_pulse=0.
const SPRING=Vector3(-42,0,27)

func restart():
	attuned=0.
	next_pulse=0.
	relic.visible=not world.village
	sanctuary.visible=not world.village

func lake_trial(dt):
	if attuned>=7.:return
	if world.dead>0:
		attuned=0.
		next_pulse=0.
		return
	relic.rotation.y=world.elapsed*1.6
	relic.position.y=1.75+.28*sin(world.elapsed*2.)
	if world.cam.position.distance_to(SPRING)>7.:
		attuned=0.
		next_pulse=0.
		return
	attuned+=dt
	if attuned>=next_pulse:
		next_pulse+=1.3
		for i in 3:
			var a=attuned+i*TAU/3.
			var p=SPRING+Vector3(cos(a)*8.,2.2,sin(a)*8.)
			world.launch_bolt(p,world.cam.position-Vector3.UP*.43,25,false)
			world.pulse(p,.9,world.GOLD)
	if attuned>=7.:
		relic.hide()
		sanctuary.hide()
		world.maximum+=85
		world.hp=world.maximum
		world.player.hp=world.hp
		world.charge=100.
		world.message("LAKE BLESSING    /    +85 LIFE    + FULL ULT")
		world.sfx(824,.45)
		world.pulse(SPRING+Vector3.UP*.2,18.,world.BLUE,.77)

func ivy(p,width,length):
	for j in 6:
		var root=p+Vector3(rand(-width,width),0,rand(-.08,.08))
		var span=length*rand(.25,1.15)
		for k in range(ceili(span*4)):
			var t=k*.25
			var x=.13*sin(k*.65+j)+.09*(k%2)
			box(root+Vector3(x,-t,.03*k),Vector3(rand(.18,.47),rand(.29,.64),.12),8,rand(-.6,.6),rand(-.65,.65))
func rand(a,b):return rng.randf_range(a,b)
func shader(file):
	var material=ShaderMaterial.new()
	material.shader=load("res://"+file+".gdshader")
	return material
func box(p,s,id=0,yaw=0.,tilt=0.):
	if not batches.has(id):batches[id]=[]
	batches[id].append(Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,tilt)*Basis.from_scale(s),p))

var tuft
func meadow():
	if tuft:return tuft
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var distant=PackedInt32Array()
	for k in 32:
		var angle=k*2.39996
		var ray=Vector3(cos(angle),0,sin(angle))
		var across=ray.cross(Vector3.UP)
		var base=ray*sqrt(k/32.)*.48-Vector3.UP*.51
		var h=.72+.23*cos(k*4.1)+.12*sin(k*.74)
		var bow=.26+.19*sin(k*1.72)
		var lean=ray*.68+Vector3.RIGHT*.32
		for j in 7:
			var t=j/6.
			var p=base+Vector3.UP*h*(t-bow*1.13*t*t*t)+lean*h*(.08*t+bow*t*t)
			p+=across*.045*sin(t*PI)*sin(k*2.7)
			for side in [-1,1]:
				st.set_uv(Vector2(.5+.5*side,1.-t))
				st.set_normal((Vector3.UP*.75-ray*.36+across*side*.17).normalized())
				st.add_vertex(p+across*side*(.009+.004*cos(k))*(1.-pow(t,3.)))
			if j:
				var n=k*14+j*2
				for idx in [n-2,n-1,n,n,n-1,n+1]:st.add_index(idx)
		if k%2==0:
			for ring in [0,4,8]:
				var start=k*14+ring
				for idx in [0,1,4,4,1,5]:distant.append(start+idx)
	tuft=ArrayMesh.new()
	tuft.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,st.commit_to_arrays(),[],{.065:distant})
	return tuft

func flush():
	for id in batches:
		var mesh=BoxMesh.new()
		if (world.campaign and id in [0,1,2,3,6]) or (world.village and id in [0,1,6]):
			mesh.subdivide_width=2
			mesh.subdivide_height=2
			mesh.subdivide_depth=2
		if id==4:mesh=meadow()
		if id in [5,8,9,10]:
			mesh=QuadMesh.new()
		var transforms=batches[id]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh
		mm.instance_count=transforms.size()
		for i in transforms.size():mm.set_instance_transform(i,transforms[i])
		var layer=MultiMeshInstance3D.new()
		layer.multimesh=mm
		if id in [4,5]:
			layer.visibility_range_end=56
			layer.visibility_range_end_margin=7
		if id in [9,10]:layer.layers=2
		layer.material_override=surfaces[id]
		if id>=4 and id!=6:layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(layer)
	batches.clear()

func ruin(p,n,w):
	# A broken concrete frame, with shear walls and trailing vegetation.
	var h=3.55
	for x in [-1,1]:
		for z in [-1,1]:
			var foot=p+Vector3(x*(w-.38),0,z*(w-.38))
			var tall=h*(n-rng.randi_range(0,2))
			box(foot+Vector3.UP*tall*.5,Vector3(.79,tall,.79))
			if abs(p.x)<96 and abs(p.z)<90:world.barrier(foot+Vector3.UP*tall*.5,Vector3(.79,tall,.79))
	for j in n:
		var y=h*(j+1)
		var offset=rand(0.,w*.89) if j>=n-2 else 0.
		var mid=p+Vector3(-offset*.5,y,0)
		var dims=Vector3(w*2.-offset,.43,w*2.)
		box(mid,dims)
		if abs(p.x)<96 and abs(p.z)<90:world.barrier(mid,dims)
		for side in [-1,1]:
			for i in range(-int(w)+1,int(w),2):
				var corner=p+Vector3(i,y-h*.5,side*w)
				if world.campaign and j>0 and rand(0,1)<.53:
					box(corner,Vector3(1.94,3.15,.09),11)
					box(corner+Vector3.RIGHT*.98,Vector3(.1,3.55,.19),2)
				elif rand(0,1)<.23 and j>0:
					box(corner,Vector3(2.,h,.38),1)
				elif rand(0,1)<.77:
					box(corner,Vector3(.14,h,.18),2)
					box(corner+Vector3(0,-1.,0),Vector3(2.,.09,.18),2)
				if rand(0,1)<.49:
					var d=rand(.4,3.8)
					ivy(corner+Vector3(0,h*.5,side*.35),.52,d) if abs(p.z)<85 else box(corner+Vector3(0,h*.5-d*.5,side*.18),Vector3(rand(.18,1.3),d,.24),3)
		for i in 4:
			box(mid+Vector3(rand(-w,w),.3,rand(-w,w)),Vector3(rand(.35,2.4),rand(.18,.97),1.2),3,rand(0,3))
	for i in 16:
		box(p+Vector3(rand(-w-2,w+2),.15,rand(-w-2,w+2)),Vector3(rand(.3,1.9),rand(.3,1.1),rand(.4,1.8)),0,rand(0,5),rand(-.65,.65))

func tree(p,s):
	var oak=seedling.duplicate()
	world.add_child(oak)
	oak.position=p
	oak.scale=Vector3.ONE*s
	oak.rotation.y=rand(0,TAU)
	if world.campaign or abs(p.x)<95 and abs(p.z)<90:
		world.barrier(p+Vector3.UP*5.,Vector3(4.5*s,10,4.5*s))

func build(game):
	world=game
	rng.seed=417+game.story.chapter*71 if game.campaign else 417
	var maps=world.art.maps("cobblestone_floor_03")
	for id in 11:
		var m=shader("wild")
		m.set_shader_parameter("kind",id)
		m.set_shader_parameter("rock",maps[0])
		m.set_shader_parameter("detail_tex",world.art.maps("brown_leather")[0])
		if id in [0,1,2,3,6]:
			var finish=["rough_plaster_03","brick_wall_001","metal_plate_02","cobblestone_floor_03","","","wood_table_001"][id]
			var layers=world.art.maps(finish)
			m.set_shader_parameter("surface_color",layers[0])
			m.set_shader_parameter("surface_normal",layers[1])
			m.set_shader_parameter("surface_rough",layers[2])
			m.set_shader_parameter("bevel",world.campaign)
		surfaces[id]=m
	ground=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(1600,1600) if game.campaign else Vector2(490,490)

	ground.material_override=shader("flood")
	ground.material_override.set_shader_parameter("village",game.village)
	ground.material_override.set_shader_parameter("rock",maps[0])
	ground.material_override.set_shader_parameter("grain",maps[1])
	var district=game.story.chapter if game.campaign else 0
	var ground_name=["loam","brine","slag","rime","petals"][district]
	var ground_detail=Image.load_from_file("res://surfaces/%s.png"%ground_name)
	ground_detail.generate_mipmaps()
	ground.material_override.set_shader_parameter("ground_detail",ImageTexture.create_from_image(ground_detail))
	var road=world.art.maps("worn_asphalt")
	ground.material_override.set_shader_parameter("road",road[0])
	ground.material_override.set_shader_parameter("tar",road[1])
	ground.layers=2
	world.add_child(ground)
	var gltf=GLTFDocument.new()
	var state=GLTFState.new()
	gltf.append_from_file("res://models/Elder.glb",state)
	seedling=gltf.generate_scene(state)
	var bark=surfaces[6].duplicate()
	bark.set_shader_parameter("bevel",false)
	for piece in seedling.find_children("*","MeshInstance3D",true,false):
		for i in piece.mesh.get_surface_count():
			var m=piece.mesh.surface_get_material(i)
			piece.set_surface_override_material(i,surfaces[7] if m.resource_name=="Foliage" else bark)
	if world.expedition:
		ground.hide()
		world.ridge.build(world,self)
		seedling.free()
		return
	if world.campaign:
		world.story.build(world,self)
		seedling.free()
		return
	for loc in [[-15,-9,1.55],[17,-24,1.85],[12,21,1.35],[-20,38,1.8],[-46,-48,2.3],[43,-9,1.37],[72,-20,1.7],[-70,16,1.7],[-34,-16,.86],[22,-59,1.55]]:
		if not game.village or abs(loc[0])>24:tree(Vector3(loc[0],0,loc[1]),loc[2])
	for i in 42:
		var a=i*2.4
		tree(Vector3(cos(a),0,sin(a))*rand(94,147),rand(.61,1.79))
	if game.village:
		for i in 47:
			var a=i*TAU/47.
			tree(Vector3(74*cos(a),0,78*sin(a)),1.54+.82*sin(i*8.))
	seedling.free()
	for side in ([] if game.village else [-1,1]):
		for z in [-65,-36,3,33,61]:
			var x=rand(28,53)*side
			if z==3 or (z==33 and side<0):x=side*84
			ruin(Vector3(x,0,z),rng.randi_range(4,11),rand(4.,8.))
		for i in 11:
			ruin(Vector3(rand(-135,135),0,side*rand(98,155)),rng.randi_range(7,22),rand(5,11))
		if game.village:continue
		for z in [-15,12]:
			ruin(Vector3(14*side,0,z+side*6),rng.randi_range(4,7),4.)
		for z in [-29,-13,0,13,29]:
			var b=Vector3(side*(5 if z else 6),1,z)
			world.cover.append(b)
			box(b,Vector3(2.78,2.,3.8),0)
			box(b+Vector3.UP*1.03,Vector3(2.86,.13,3.86),3)
			for i in 9:box(b+Vector3(rand(-1.3,1.3),1.09,rand(-1.8,1.8)),Vector3(.064,rand(.3,1.4),.065),2,0,rand(-.49,.49))
			for j in 7:
				ivy(b+Vector3(rand(-1.,1.),1.16,1.94),.32,rand(.4,1.9))
				ivy(b+Vector3(-side*1.46,1.16,rand(-1.8,1.8)),.13,rand(.4,1.6))
			for j in 34:
				box(b+Vector3(rand(-1.3,1.3),1.32,rand(-1.8,1.8)),Vector3(.64,.62,1),4,rand(0,PI))
		for x in [9.,57.]:
			var gate=Vector3(side*x,1.5,5)
			gates.append(gate)
			for n in 3:
				var loop=world.hoop(gate,world.BLUE if n==1 else world.GOLD)
				loop.rotation.z=PI*.5
				loop.scale=Vector3.ONE*(1.55+n*.12)
				loop.position.x+=n*.22
	# Fractured skybridge high above the flooded boulevard.
	for side in ([] if game.village else [-1,1]):
		var pier=Vector3(side*8.,4.75,-6)
		box(pier,Vector3(1.34,9.5,1.9))
		world.barrier(pier,Vector3(1.34,9.5,1.9))
		for y in [1.,7.,8.5,9.3]:
			box(Vector3(side*8.,y,-6),Vector3(1.95,.36,2.4),1)
		for j in 5:
			box(Vector3(side*(7.6-j*.66),7.4+j*.44,-6),Vector3(1.4,.51,1.82),0,0,-side*.61)
	if not game.village:box(Vector3(0,9.8,-6),Vector3(24,.81,2.4))
	if not game.village:world.barrier(Vector3(0,9.8,-6),Vector3(24,.81,2.4))
	for j in ([] if game.village else range(-11,12)):
		if abs(j)>3:box(Vector3(j,10.75,-5),Vector3(.084,1.16,.085),2,0,rand(-.15,.15))
		ivy(Vector3(j,10.22,-4.7),.68,rand(.65,5.1))
		for n in 9:box(Vector3(j+rand(-.52,.52),10.57,rand(-7,-5)),Vector3(.87,.86,1),4,rand(0,3))
	relic=world.from_blender("Chalice",world)
	relic.position=SPRING+Vector3.UP*2.
	relic.scale=Vector3.ONE*2.35
	sanctuary=world.hoop(SPRING+Vector3.UP*.058,world.GOLD)
	sanctuary.scale=Vector3.ONE*6.9
	for i in 92:
		var a=rand(0,TAU)
		var root=SPRING+Vector3(cos(a),0,sin(a))*rand(9.,19.5)
		for k in 13:
			var center=root+Vector3(rand(-1.,1.),rand(.022,.048),rand(-1.,1.))
			var r=rand(.16,.59)
			box(center,Vector3(r,r,1),9,rand(0,TAU))
			if k%7==0:
				for j in 7:box(center+Vector3.UP*.093,Vector3(.15,.16,1),10,j*TAU/7.,.38)
	for i in 620:
		var a=rand(0,TAU)
		var p=SPRING+Vector3(cos(a),0,sin(a))*rand(19.6,21.5)
		for j in 3:box(p+Vector3.UP*.51,Vector3(.89,rand(.75,1.7),1),4,j*PI/3.)
	# Tufts are batched by patch for distance culling.
	flush()
	for gx in range(-5,5):
		for gz in range(-5,5):
			for i in 410:
				var x=gx*20+rand(0,20)
				var z=gz*20+rand(0,20)
				if game.village and abs(x)<21 and z> -60 and z<49:continue
				if Vector2(x+42,z-27).length()<20 or abs(x)<3.7:continue
				var h=rand(.2,.8)*(.74+.44*sin(z*.65+x*.31))
				var angle=rand(0,PI)
				for k in 2:box(Vector3(x,h*.48,z),Vector3(h*1.65,h,1),4,angle+PI*.5*k)
				if rand(0,1)<.12:box(Vector3(x,h,z),Vector3(.19,.21,1),5,angle)
			flush()
func travel(dt):
	lake_trial(dt)
	gate_cd=maxf(0.,gate_cd-dt)
	if gate_cd>0 or world.dead>0:return
	for i in gates.size():
		if world.cam.position.distance_to(gates[i])<1.6:
			world.cam.position=gates[i^1]+Vector3(0,.15,-2.)
			world.warp_camera()
			world.sfx(824,.34)
			world.message("ROOTWAY    /    "+(world.names[i/2] if i%2==0 else "CENTRAL LAKE"))
			gate_cd=1.5
			break

func daylight(env):
	env.sky.sky_material=shader("heaven")
	env.ambient_light_color=Color("bdd9de")
	env.ambient_light_energy=.49
	env.fog_light_color=Color("93bcca")
	env.fog_light_energy=1.04
	env.fog_density=.0046
	env.volumetric_fog_enabled=world.detail_mode
	env.volumetric_fog_density=.0042
	env.volumetric_fog_length=65.
	env.volumetric_fog_albedo=Color("ccdaca")
	env.volumetric_fog_anisotropy=.53
	env.fog_sky_affect=.07
	env.tonemap_exposure=.92
	env.glow_intensity=.45
	for light in world.get_children():
		if light is DirectionalLight3D:
			light.light_energy=2.64 if light.shadow_enabled else .32
			if light.shadow_enabled:
				light.rotation_degrees=Vector3(-39,-149,0)
				light.light_color=Color("ffdd9e")
				light.directional_shadow_max_distance=96
