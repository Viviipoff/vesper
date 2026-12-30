extends RefCounted

var batch={}
var rng=RandomNumberGenerator.new()
var g
var lights=0
var anchor
var metal=Color("885631")
var gold=Color("deb467")
var glow=Color("ffb64f")
var dark=Color("172e37")

func add(mesh,p,basis,c,lit=false):
	var key=mesh+("+" if lit else "")
	if not batch.has(key):batch[key]=[]
	batch[key].append([Transform3D(basis,anchor+p),c])

func oval(p,size,c,lit=false,tilt=0.):
	add("orb",p,Basis(Vector3.BACK,tilt)*Basis.from_scale(size),c,lit)

func bar(a,b,r,c,lit=false):
	var d=b-a
	if d.length()<.001:return
	var basis=Basis(Quaternion(Vector3.UP,d.normalized()))
	add("rod",(a+b)*.5,basis*Basis.from_scale(Vector3(r,d.length()+.018,r)),c,lit)

func arc(center,r,lo,hi,width,c,lit=false,depth=0.):
	var prev
	var steps=ceili(abs(hi-lo)*maxf(5.,r*1.7))
	for k in steps+1:
		var t=lerpf(lo,hi,k/float(steps))
		var p=center+Vector3(cos(t)*r,sin(t)*r,depth)
		if k:bar(prev,p,width,c,lit)
		prev=p

func lamp(top,drop,scale,tint):
	var p=top-Vector3.UP*drop
	bar(top,p,.025*scale,dark)
	oval(p,Vector3(.51,.91,.51)*scale,tint*2.7,true)
	if lights<6 and (scale>=1. or lights<2):
		var light=OmniLight3D.new()
		light.light_color=tint
		light.light_energy=3.1
		light.omni_range=7.5
		light.position=anchor+p
		light.distance_fade_enabled=true
		light.distance_fade_begin=30
		light.distance_fade_length=11
		g.add_child(light)
		lights+=1
	for k in [-1,1]:
		oval(p+Vector3.UP*k*.4*scale,Vector3(.55,.14,.55)*scale,metal)
	for k in 6:
		var q=p+Vector3.RIGHT.rotated(Vector3.UP,k*PI/3)*.25*scale
		bar(q-Vector3.UP*.38*scale,q+Vector3.UP*.38*scale,.017*scale,dark)
	oval(p-Vector3.UP*.63*scale,Vector3(.09,.49,.09)*scale,gold)

func rose(p,r,petals,tint):
	for k in [1.,.94,.32,.24]:arc(p,r*k,0,TAU,.085,metal)
	for i in petals:
		var a=i*TAU/petals
		var axis=Vector3(cos(a),sin(a),0)
		var tangent=Vector3(-axis.y,axis.x,0)
		oval(p+axis*r*.61,Vector3(r*.61,r*2.7/petals,.11),tint.lerp(Color("ffdda3"),.17 if i%2 else .0),true,a)
		for side in [-1,1]:
			var prev=p+axis*r*.29+Vector3.BACK*.13
			for j in range(1,11):
				var t=j*.1
				var point=p+axis*r*(.29+.65*t)+tangent*(r*1.48/petals*pow(sin(PI*t),.78)*side)+Vector3.BACK*.13
				bar(prev,point,.054,gold)
				prev=point
		bar(p+axis*r*.055,p+axis*r*.31,.038,gold)
		oval(p+axis*r*.97,Vector3.ONE*.2,glow,true)
	oval(p,Vector3(r*.29,r*.29,.16),glow,true)

func garden(n):
	for z in [-22,-10,2,14]:
		var origin=Vector3(0,6,z)
		if n==0:
			for r in [21.8,22.55]:arc(origin,r,0,PI,.11,metal)
			for i in 37:
				var a=i*PI/36
				var axis=Vector3(cos(a),sin(a),0)
				bar(origin+axis*21.75,origin+axis*22.65,.056,gold)
		for side in [-1,1]:
			var start=Vector3(side*(16+n*2),6+n,z)
			for j in 35:
				var p=start+Vector3(rng.randf_range(-3.5,3.5),-.12,rng.randf_range(-2.8,2.8))
				var length=rng.randf_range(.8,4.6)
				var tint=Color("83449e").lerp(Color("f4b4d7"),rng.randf())
				for k in 8:
					var f=k/8.
					var q=p+Vector3(.15*sin(j+f*5.),-length*f,.1*cos(j+f*6.))
					oval(q,Vector3(.42*(1.-f*.79),length*.22,.37*(1.-f*.7)),tint.lightened(.17*f),false,.25*sin(j+k))
				oval(p,Vector3(1.58,.65,1.52),Color("245a34").lightened(rng.randf()*.12))
			lamp(start+Vector3(-side*2.,0,0),2.3,1.15,glow)
	rose(Vector3(0,14+n,-24),5.5,12+n,Color("3ebcb1"))
	for side in [-1,1]:
		for i in 92:
			var p=Vector3(side*rng.randf_range(6.7,12.7),.02,rng.randf_range(-12,23))
			var tip=p+Vector3(.23*sin(i),rng.randf_range(.32,1.22),.15*cos(i))
			bar(p,tip,.019,Color("4b752b"))
			for k in 5:
				var a=k*TAU/5
				oval(tip+Vector3(cos(a),sin(a),0)*.087,Vector3(.14,.08,.08),Color("ff8e9b") if i%3 else Color("fff5cb"),false,a)
			oval(tip,Vector3.ONE*.085,glow,true)

func port(n):
	for side in [-1,1]:
		for i in 3:
			var foot=Vector3(side*(19.+i*5.),0,-23.+i*14.)
			var height=18.+i*3+n*2
			var top=foot+Vector3.UP*height
			bar(foot,top,.26,dark)
			for band in 5:
				var collar=foot+Vector3.UP*(.16+band*.26)
				bar(collar,collar+Vector3.UP*.24,1.14-band*.17,metal if band%2 else dark)
			var spar=Vector3.RIGHT.rotated(Vector3.UP,side*.37)
			for direction in [-1,1]:
				for level in [3.,7.,11.]:
					var end=top-Vector3.UP*level+spar*5.7*direction
					bar(foot+Vector3.UP*1.35,end,.026,dark)
				var eye=foot+Vector3.UP*1.5+spar*.42*direction
				oval(eye,Vector3.ONE*.28,gold)
			for j in 3:
				var p=top-Vector3.UP*(j*4.+1.)
				bar(p-spar*6.,p+spar*6.,.12,metal)
				for k in [-1,1]:bar(top,p+spar*6.*k,.027,dark)
				var sail=PlaneMesh.new()
				sail.size=Vector2(11.6,3.83)
				sail.subdivide_width=18
				sail.subdivide_depth=12
				var cloth=MeshInstance3D.new()
				cloth.mesh=sail
				cloth.position=anchor+p-Vector3.UP*1.94
				cloth.rotation=Vector3(PI*.5,side*.37,0)
				var mat=ShaderMaterial.new()
				mat.shader=preload("res://canvas_wind.gdshader")
				mat.set_shader_parameter("dye",Color("aa442d") if (i+j+n)%2 else Color("1d6173"))
				cloth.material_override=mat
				g.add_child(cloth)
			lamp(top,1.,1.4,glow)
		for j in 11:
			var p=Vector3(side*(5.3+n*2.),0,j*3.-10)
			bar(p,p+Vector3.UP*1.2,.15,metal)
			if j%3==0:lamp(p+Vector3.UP*1.8,.4,.7,glow)
			if j<10:
				for k in 6:
					var a=k/6.
					var b=(k+1)/6.
					bar(p+Vector3(0,1.-.33*sin(a*PI),a*3.),p+Vector3(0,1.-.33*sin(b*PI),b*3.),.037,gold)

func forge(n):
	for side in [-1,1]:
		for i in 3:
			var p=Vector3(side*(12.+i*7.),7.+i*5,-19.-i)
			var r=4.+i*1.6
			for f in [1.,.84,.32]:arc(p,r*f,0,TAU,.28,metal)
			for k in 32:
				var ray=Vector3(cos(k*TAU/32),sin(k*TAU/32),0)
				bar(p+ray*r,p+ray*(r+.56),.34,dark)
				if k%4==0:bar(p,p+ray*r,.29,metal)
			arc(p,r*.72,0,TAU,.048,Color("ff610d"),true)
		for j in 4:
			var start=Vector3(side*(13.+j*.87),3.7+j*.53,-23)
			bar(start,start+Vector3.BACK*48.,.31,metal)
			for k in 15:
				var p=start+Vector3.BACK*(k*3.1)
				bar(p,p+Vector3.BACK*.28,.39,dark)
				bar(p,p+Vector3.BACK*.06,.41,glow,true)

func winter(n):
	rose(Vector3(0,16,-22),7.8,16,Color("398bde"))
	for side in [-1,1]:
		for j in 17:
			var base=Vector3(side*rng.randf_range(10.3,12.),0,rng.randf_range(-18,20))
			for k in 6:
				var h=rng.randf_range(.43,2.9)
				var axis=Basis(Vector3.BACK,rng.randf_range(-.62,.62))*Basis(Vector3.RIGHT,PI)
				add("quartz",base+Vector3(rng.randf_range(-.53,.53),h*.39,rng.randf_range(-.45,.45)),axis*Basis.from_scale(Vector3(.12+h*.058,h,.14+h*.053)),Color("70b1de").lerp(Color("c6f4ff"),k/7.))
	for z in range(-19,22,8):
		for side in [-1,1]:
			var p=Vector3(side*19.,8,z)
			arc(Vector3(-side*5.,8,z),24.,0. if side>0 else PI*.57,PI*.43 if side>0 else PI,.23,metal)
			for k in 15:
				var top=p+Vector3(rng.randf_range(-3,3),0,rng.randf_range(-3,3))
				var h=rng.randf_range(.8,4.)
				add("spire",top-Vector3.UP*h*.5,Basis.from_scale(Vector3(.31,h,.31)),Color("94cbf0"))
			lamp(p-Vector3.RIGHT*side*3.,3.,1.55,Color("ffc468"))

func shrine(n):
	for z in [-25,-18,-10,2,14]:
		var h=14.+cos(z)*3.+n*1.5
		for side in [-1,1]:
			var p=Vector3(side*16.,0,z)
			bar(p,p+Vector3.UP*h,.46,Color("681b26"))
			for j in 7:
				var x=j*2.5
				var y=h-3.+.013*x*x
				lamp(Vector3(side*(x+.8),y,z),1.+.36*cos(j+z),.8+.28*sin(z+j),Color("ff5237"))
		for j in range(-20,20):
			bar(Vector3(j,h-3.+.013*j*j,z),Vector3(j+1,h-3.+.013*(j+1)*(j+1),z),.09,dark)
	rose(Vector3(0,14,-28),8.,9,Color("be184f"))

func foreground(chapter,n):
	for side in [-1,1]:
		match chapter:
			0:
				for i in 58:
					var p=Vector3(side*rng.randf_range(3.9,8.6),.055,rng.randf_range(7.,23.))
					var size=rng.randf_range(.24,.92)
					add("lotus",p,Basis(Vector3.UP,i*2.4)*Basis.from_scale(Vector3(size,size,size*.87)),Color("28604b").lightened(rng.randf()*.09))
					if i%6:continue
					for j in 9:
						var a=j*TAU/9
						var tip=Vector3.RIGHT.rotated(Vector3.UP,a)
						add("orb",p+tip*.11+Vector3.UP*.1,Basis(Vector3.UP,a)*Basis(Vector3.BACK,.63)*Basis.from_scale(Vector3(.29,.073,.107)),Color("f4a1bf"))
					oval(p+Vector3.UP*.12,Vector3.ONE*.15,glow,true)
			1:
				if n==0:
					for j in 34:
						var p=Vector3(side*4.48,.105,j*.82-7.9)
						bar(p,p+Vector3.BACK*.8,.088,metal)
						oval(p+Vector3.UP*.04,Vector3.ONE*.096,gold)
						bar(p,p+Vector3.RIGHT*side*.64,.075,dark)
				for k in 6:
					var p=Vector3(side*(9.+n*1.7),.18,k*4.-3.)
					for i in 12:
						var a=i*TAU/12
						var b=(i+1)*TAU/12
						bar(p+Vector3(cos(a),0,sin(a))*.63,p+Vector3(cos(b),0,sin(b))*.63,.15,glow if i%3 else Color.WHITE)
			2:
				for j in 35:
					var p=Vector3(side*6.7,.08,j*1.2-17)
					bar(p,p+Vector3.BACK*1.19,.1,dark)
					bar(p+Vector3.RIGHT*.4,p+Vector3.RIGHT*.4+Vector3.BACK*1.19,.05,metal)
					for k in 4:
						var start=p+Vector3.BACK*k*.3
						bar(start,start+Vector3.RIGHT*.4,.043,gold)
			3:
				for j in 16:
					var p=Vector3(side*7.4,.01,j*2.7-18.)
					for k in 4:
						var foot=p+Vector3(rng.randf_range(-.42,.42),0,rng.randf_range(-.34,.34))
						var height=rng.randf_range(.18,.63)
						bar(foot,foot+Vector3.UP*height,.07,Color("eedaa4"))
						oval(foot+Vector3.UP*(height+.1),Vector3(.069,.17,.069),Color(3.,1.4,.28),true)
			4:
				for i in 110:
					var p=Vector3(side*rng.randf_range(3.4,11.),.042,rng.randf_range(-6.,23.))
					oval(p,Vector3(.19,.035,.11),Color("cf2e51").lerp(Color("ff9168"),rng.randf()),false,.13*sin(i))

func gallery(s,n):
	var id=s.chapter*3+n
	var alloy=Color(["596c4d","336575","83412a","586e97","812036"][s.chapter])
	var stone=Color(["c1b596","71807c","564139","9eacbd","463548"][s.chapter])
	for side in [-1,1]:
		for k in 2:
			var top=s.arena.roof(s,n,side,k)-anchor
			var h=top.y
			var face=top-Vector3.RIGHT*side*4.
			for j in 17:
				var p=face+Vector3(0,-.36,j*.54-4.32)
				oval(p,Vector3(.1,.13,.13),gold)
			for z in [-1,1]:
				var foot=Vector3(top.x-side*3.1,0,top.z+z*3.6)
				for m in 5:
					var v=Vector3.UP*(.05+.14*m)
					var r=.94-.078*m
					bar(foot+v,foot+v+Vector3.UP*.15,r,stone if m%2 else alloy)
					bar(foot+Vector3.UP*(h-.68)-v,foot+Vector3.UP*(h-.83)-v,r,alloy if m%2 else gold)
				for j in 12:
					var ray=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/12)
					var p=foot+ray*.59
					bar(p+Vector3.UP*.66,p+Vector3.UP*(h-1.3),.096,stone)
				for j in [1.,h-1.61]:
					bar(foot+Vector3.UP*j,foot+Vector3.UP*(j+.16),.71,metal)
				var shoulder=foot+Vector3.UP*(h-1.3)-Vector3.RIGHT*side*.59
				bar(shoulder,shoulder+Vector3(0,.66,-z*2.),.15,alloy)
				bar(shoulder,shoulder+Vector3(0,.66,-z*1.),.084,gold)
				if s.chapter in [0,3,4]:lamp(shoulder+Vector3(-side*.24,.42,0),1.28,.88,glow)
			if id in [0,1,3,4,7,8,10]:
				var prev
				for j in 31:
					var a=j*PI/30.
					var p=face+Vector3(side*.48,-2.36+1.6*sin(a),3.39*cos(a))
					if j:
						bar(prev,p,.16,alloy)
						bar(prev-Vector3.RIGHT*side*.14,p-Vector3.RIGHT*side*.14,.049,gold)
					if j%2==0:bar(p,Vector3(p.x,h-.62,p.z),.075,metal)
					prev=p
			if k==0 and (id in [1,3,7,10,13] or side==(-1 if id%2 else 1)):
				var crossbar=top+Vector3(0,10,3.8)
				bar(crossbar-Vector3.RIGHT*3.,crossbar+Vector3.RIGHT*3.,.14,metal)
				for sign_x in [-1,1]:
					var cap=crossbar+Vector3.RIGHT*sign_x*2.5
					bar(cap,top+Vector3(3.65*sign_x,0,-3.9),.056,metal)
					oval(cap,Vector3(.53,.73,.53),gold)
					bar(cap,crossbar+Vector3.UP*2.,.078,alloy)
				lamp(crossbar,1.3,1.14,glow)
				pennant(crossbar,alloy,s.chapter)
			if s.chapter==1:
				for j in 3:
					var q=face+Vector3(-side*.18,-1.7,j*2.8-2.8)
					var last
					for i in 25:
						var a=i*TAU/24
						var pt=q+Vector3(0,.66*cos(a),.66*sin(a))
						if i:bar(last,pt,.14,dark)
						last=pt
					bar(q+Vector3.UP*.51,q+Vector3.UP*1.7,.04,gold)
			if s.chapter==4:
				for j in 7:
					var p=face+Vector3(-side*.12,-.55,j*1.24-3.72)
					lamp(p,1.7+.66*cos(j),.69,Color("ff6341"))

func pennant(p,dye,realm):
	var flag=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(3.8,5.75)
	plane.subdivide_width=20
	plane.subdivide_depth=24
	flag.mesh=plane
	flag.rotation.x=PI*.5
	flag.position=anchor+p+Vector3(0,-2.94,-.06)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://pennant.gdshader")
	mat.set_shader_parameter("dye",dye)
	mat.set_shader_parameter("rays",float(4+realm))
	flag.material_override=mat
	g.add_child(flag)

func build(s):
	g=s.g
	rng.seed=451+s.chapter
	for n in 3:
		lights=0
		anchor=s.ROUTES[s.chapter][n]
		match s.chapter:
			0:garden(n)
			1:port(n)
			2:forge(n)
			3:winter(n)
			4:shrine(n)
		gallery(s,n)
		foreground(s.chapter,n)
		flush()

func lily():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 65:
		var a=.16+(TAU-.32)*k/64.
		var dir=Vector3(cos(a),0,sin(a))
		for j in 5:
			var r=.013+.122*j
			var edge=cos(a*9.)*.013+sin(a*15.)*.008
			var p=dir*r*(1.+edge*2.)+Vector3.UP*(.012+r*r*(.13+edge*6.))
			st.set_normal((Vector3.UP-dir*r*.35).normalized())
			st.set_color(Color("34674a")*(.71+.39*r+(.21 if k%4==0 else 0.)))
			st.add_vertex(p)
			if k*j:
				var n=k*5+j
				for idx in [n-6,n-5,n,n-6,n,n-1]:st.add_index(idx)
	return st.commit()

func flush():
	for key in batch:
		var mesh
		if key=="quartz":
			var st=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for k in 6:
				var a=k*TAU/6.
				var b=(k+1)*TAU/6.
				var left=Vector3(cos(a),0,sin(a))
				var right=Vector3(cos(b),0,sin(b))
				var l=left*.74+Vector3.UP*(.21+.08*cos(a))
				var r=right*.74+Vector3.UP*(.21+.08*cos(b))
				var low=left-Vector3.UP*.5
				var high=right-Vector3.UP*.5
				for point in [low,high,l,l,high,r,l,r,Vector3(.21,.5,0)]:
					st.set_color(Color.WHITE*(.62+.38*(point.y+.5)))
					st.add_vertex(point)
			st.generate_normals()
			mesh=st.commit()
		elif key=="lotus":
			mesh=lily()
		elif key.begins_with("orb"):
			mesh=SphereMesh.new()
			mesh.radial_segments=9
			mesh.rings=5
		else:
			mesh=CylinderMesh.new()
			mesh.radial_segments=9
			mesh.height=1.
			mesh.bottom_radius=0. if key=="spire" else 1.
			mesh.top_radius=1.
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=.48
		mat.metallic=.55 if key=="rod" else .08
		if key.ends_with("+"):mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		if key in ["quartz","lotus"]:mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mesh.surface_set_material(0,mat)
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=mesh
		mm.instance_count=batch[key].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batch[key][i][0])
			mm.set_instance_color(i,batch[key][i][1])
		var layer=MultiMeshInstance3D.new()
		layer.multimesh=mm
		layer.visibility_range_end=148.
		layer.visibility_range_end_margin=12.
		layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(layer)
	batch.clear()
