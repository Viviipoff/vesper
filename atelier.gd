extends RefCounted

const BLACK=Color("181421")
const LEATHER=Color("422736")
const BRASS=Color("bd8250")
const LIGHT=Color("efc07d")
const STEEL=Color("37354a")
const IVORY=Color("d8b891")
var cache={}
var batches=[]
var materials=[]
var basic={}
var total=[0,0]

func _init():
	for i in 2:
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.roughness=.54
		if i:mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		materials.append(mat)
	var enamel=ShaderMaterial.new()
	enamel.shader=preload("res://enamel.gdshader")
	materials[0]=enamel
	materials[1].emission_enabled=true
	materials[1].emission=Color(.19,.095,.026)
	var ball=SphereMesh.new()
	ball.radial_segments=12
	ball.rings=6
	basic["orb"]=ball
	basic["box"]=BoxMesh.new()
	var rod=CylinderMesh.new()
	rod.height=1.
	rod.radial_segments=24
	basic["rod"]=rod

func begin():
	batches=[]
	total=[0,0]
	for i in 2:
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(materials[i])
		batches.append(st)

func finish(id):
	var m=ArrayMesh.new()
	for i in 2:
		if total[i]>0:batches[i].commit(m)
	cache[id]=m
	return m

func vert(p,n,c,l=0):
	batches[l].set_color(c)
	batches[l].set_normal(n)
	batches[l].add_vertex(p)
	total[l]+=1

func put(shape,p,size,c,angles=Vector3.ZERO,l=0):
	var t=Basis.from_euler(angles)*Basis.from_scale(size)
	var inv=t.inverse().transposed()
	var data=basic[shape].surface_get_arrays(0)
	var base=total[l]
	for k in data[Mesh.ARRAY_VERTEX].size():
		vert(p+t*data[Mesh.ARRAY_VERTEX][k],(inv*data[Mesh.ARRAY_NORMAL][k]).normalized(),c,l)
	for j in data[Mesh.ARRAY_INDEX]:batches[l].add_index(base+j)

func line(a,b,w,c,l=0):
	var ax=(b-a).normalized()
	var ortho=ax.cross(Vector3.RIGHT if abs(ax.y)>.9 else Vector3.UP).normalized()
	var rot=Basis(ortho,ax,ortho.cross(ax)).get_euler()
	put("rod",(a+b)*.5,Vector3(w,a.distance_to(b),w),c,rot,l)

func sphere(x,y,z,w,h,d,c,l=0):put("orb",Vector3(x,y,z),Vector3(w,h,d),c,Vector3.ZERO,l)

func plate(x,y,z,w,h,d,c,rot=0.,l=0):put("box",Vector3(x,y,z),Vector3(w,h,d),c,Vector3(0,0,rot),l)

func ring(y,xr,zr,h,c,l=0):put("rod",Vector3(0,y,0),Vector3(xr*2,h,zr*2),c,Vector3.ZERO,l)

func cloth(rows,c,fold=0.,open=0.):
	var base=total[0]
	var count=36
	for j in rows.size():
		var r=rows[j]
		for k in count+1:
			var a=open+(TAU-open*2)*k/count
			var f=sin(9*a+.38*j)
			var radius=1.+fold*f
			var p=Vector3(sin(a)*r[1]*radius,r[0]+(fold*.34*sin(a*5) if j==0 else 0.),cos(a)*r[2]*radius)
			if r.size()>3:p.z+=r[3]
			var n=Vector3(sin(a-fold*4*cos(9*a)),.08,cos(a-fold*4*cos(9*a))).normalized()
			vert(p,n,c.darkened(maxf(0.,-f*fold*2.7)))
			if j and k:
				var idx=base+j*(count+1)+k
				for q in [idx,idx-1,idx-count-2,idx,idx-count-2,idx-count-1]:batches[0].add_index(q)

func part(parent,id):
	var m=MeshInstance3D.new()
	m.mesh=cache[id]
	parent.add_child(m)
	return m

func soldier(parent,side,special):
	var key="soldier%d%d"%[side,int(special)]
	var root=Node3D.new()
	parent.add_child(root)
	var cloth_color=Color("144351") if side>0 else Color("812742")
	var light=Color("4fffe5") if side>0 else Color("ff3e59")
	if special:
		cloth_color=Color("422343") if side<0 else Color("13413e")
	if not cache.has(key):
		begin()
		cloth([[.75,.174,.123],[.96,.14,.12],[1.13,.207,.15],[1.3,.24,.14],[1.39,.14,.1]],BLACK,.022)
		cloth([[.49,.304,.233,-.08],[.67,.253,.205,-.05],[.91,.182,.145],[1.09,.212,.163],[1.32,.259,.175],[1.39,.137,.11]],cloth_color,.065,.51)
		for y in [.905,.961]:ring(y,.207,.163,.044,LEATHER)
		plate(0,.928,.165,.096,.082,.026,BRASS)
		plate(0,.928,.181,.067,.053,.018,BLACK)
		for k in [-1,1]:
			for i in 4:
				sphere(k*(.07+.011*i),1.018+.079*i,.157,.025,.025,.024,LIGHT)
			line(Vector3(k*.09,.98,.14),Vector3(k*.21,1.34,.091),.024,BRASS)
			line(Vector3(k*.149,.5,.122),Vector3(k*.085,.92,.123),.014,BRASS)
			plate(k*.157,.89,.124,.088,.136,.07,LEATHER,k*.11)
			plate(k*.157,.92,.16,.09,.024,.016,BRASS)
			for j in 3:
				sphere(k*(.241+j*.015),1.336-j*.052,0,.264-j*.015,.166,.34-j*.015,BRASS if j==1 else STEEL)
			line(Vector3(k*.28,1.27,0),Vector3(k*.296,1.044,.092),.161,cloth_color)
			line(Vector3(k*.296,1.044,.092),Vector3(k*.112,1.187,.358),.133,BLACK)
			sphere(k*.296,1.044,.092,.166,.158,.166,LEATHER)
			sphere(k*.113,1.189,.359,.147,.13,.177,LEATHER)
			for j in 4:
				sphere(k*.089,1.164,.331+j*.026,.109,.089,.033,BRASS)
			for j in 3:
				sphere(k*.277,1.334-j*.042,.146,.043,.027,.02,light,1)
			if special:
				for j in 4:
					line(Vector3(k*.19,1.26,-.1),Vector3(k*(.34+.084*j),1.84-.117*j,-.29),.076,BRASS if j%2 else BLACK)
					line(Vector3(k*.216,1.26,-.04),Vector3(k*(.34+.084*j),1.84-.117*j,-.235),.018,light,1)
		sphere(0,1.215,-.176,.253,.269,.093,BLACK)
		plate(0,1.215,-.23,.145,.145,.024,BRASS,PI/4)
		plate(0,1.215,-.25,.092,.092,.019,light,PI/4,1)
		cloth([[1.31,.209,.154],[1.375,.239,.174],[1.473,.213,.151]],cloth_color,.065,.44)
		ring(1.405,.137,.145,.083,BLACK)
		sphere(0,1.555,0,.304,.354,.301,BLACK)
		cloth([[1.397,.062,.083,.058],[1.46,.104,.09,.052],[1.57,.14,.112,.043],[1.638,.143,.138,.016]],IVORY if special else BRASS,.016)
		for k in [-1,1]:
			plate(k*.066,1.557,.139,.118,.053,.03,BLACK,k*.24)
			plate(k*.067,1.563,.156,.072,.022,.02,light,k*.26,1)
			line(Vector3(k*.106,1.51,.116),Vector3(k*.047,1.418,.149),.016,BLACK)
			for j in 3:
				plate(k*(.026+.02*j),1.464,.152-.007*j,.01,.067-.012*j,.021,BLACK,k*.14)
			sphere(k*.147,1.551,0,.045,.112,.099,BRASS)
		if special:
			ring(1.654,.373,.326,.032,BLACK)
			ring(1.641,.369,.322,.009,LIGHT)
			ring(1.764,.182,.187,.219,BLACK)
			ring(1.706,.187,.19,.052,cloth_color)
			line(Vector3(0,1.508,.152),Vector3(0,1.38,.314),.074,IVORY)
			for j in range(-10,11):
				var t=j*.196
				var v=Vector3(sin(t),cos(t),0)
				var origin=Vector3(0,1.525,-.274)
				line(origin+v*.338,origin+v*(.52 if j%2==0 else .427),.014,light,1)
				line(origin+v*.355,origin+Vector3(sin(t+.196),cos(t+.196),0)*.355,.015,BRASS)
		else:
			sphere(0,1.64,0,.359,.244,.372,cloth_color)
			ring(1.632,.205,.211,.028,BLACK)
			ring(1.647,.189,.198,.013,BRASS)
			plate(0,1.699,.166,.069,.069,.024,light,PI/4,1)
		plate(0,1.221,.344,.132,.125,.437,BLACK)
		for i in 5:plate(0,1.263,.29+i*.038,.14,.044,.012,BRASS)
		line(Vector3(0,1.235,.47),Vector3(0,1.235,.89),.079,STEEL)
		for z in [.56,.64,.76,.87]:
			line(Vector3(0,1.235,z-.022),Vector3(0,1.235,z),.102,BRASS)
		sphere(0,1.235,.9,.05,.05,.014,light,1)
		finish(key)
		begin()
		line(Vector3.ZERO,Vector3(0,-.358,.034),.17,STEEL)
		sphere(0,-.344,.056,.17,.183,.154,BRASS)
		line(Vector3(0,-.341,0),Vector3(0,-.695,-.012),.144,BLACK)
		for i in 4:line(Vector3(0,-.42-.051*i,-.005),Vector3(0,-.439-.051*i,-.005),.153,LEATHER)
		sphere(0,-.715,.041,.171,.151,.312,BLACK)
		plate(0,-.77,.04,.173,.044,.299,LEATHER)
		finish(key+"leg")
	var body=part(root,key)
	var legs=[]
	for k in [-1,1]:
		var limb=part(root,key+"leg")
		limb.position=Vector3(k*.113,.8,0)
		legs.append(limb)
	return [root,body,legs]


func weapon(parent,hero):
	var id="hand%d"%hero
	if cache.has(id):return part(parent,id)
	begin()
	var shade=[Color("13414a"),Color("412055"),Color("641d31")][hero]
	var light=[Color("5af4cb"),Color("c782ff"),Color("ffc366")][hero]
	var width=[.064,.045,.052][hero]
	var tip=[-.71,-.68,-.91][hero]
	var tube=func(x,y,z,end,r,c,l=0):line(Vector3(x,y,z),Vector3(x,y,end),r*2,c,l)
	tube.call(0,0,tip,-.14,width*.68,STEEL)
	tube.call(0,0,-.55,.064,width,BLACK)
	for k in [-1,1]:
		tube.call(k*width*.85,.006,-.487,.051,.021,shade)
		tube.call(k*width*.98,.014,-.425,.046,.013,BRASS)
		tube.call(k*width*1.1,.014,-.421,.045,.006,light,1)
		for j in 8:
			tube.call(k*width*.48,.048,-.241+j*.026,-.231+j*.026,.012,LEATHER)
		line(Vector3(k*.029,.063,.042),Vector3(k*.026,.087,.042),.012,BRASS)
	for j in 13:
		var z=-.321-.014*j
		tube.call(0,0,z,z+.006,width*1.08,BRASS if j%3 else LIGHT)
	for j in 9:
		var z=tip+j*.013
		tube.call(0,0,z,z+.006,width*.83,BRASS if j%2 else BLACK)
	plate(0,.054,-.157,.056,.016,.411,STEEL)
	plate(0,.066,-.158,.013,.007,.395,BRASS)
	plate(0,.081,-.43,.008,.024,.009,light,0,1)
	for i in 7:tube.call(0,0,.041+i*.009,.051+i*.009,width*(1.12-.045*i),[BRASS,LEATHER,LIGHT,BLACK,BRASS,STEEL,BLACK][i])
	for i in 16:
		var t=i*PI/8
		sphere(cos(t)*width*.685,sin(t)*width*.685,.105,.006,.006,.008,LIGHT)
	tube.call(0,0,.1,.11,width*.51,light,1)
	tube.call(0,0,.11,.115,width*.38,BLACK)
	plate(0,0,.116,.018,.018,.004,LIGHT,PI/4)
	if hero==0:
		for i in 8:
			var a=i*PI/4
			tube.call(.063*cos(a),.063*sin(a),-.25,.027,.019,LEATHER)
			tube.call(.063*cos(a),.063*sin(a),-.066,.029,.02,BRASS)
		for z in [-.27,-.23,-.063,.017]:tube.call(0,0,z,z+.009,.087,BRASS)
	elif hero==1:
		for k in [-1,1]:
			for i in 3:
				line(Vector3(.041*k,0,-.213+i*.045),Vector3((.08+.012*i)*k,.104,-.007+i*.036),.011,LIGHT)
				line(Vector3(.042*k,0,-.223+i*.045),Vector3((.08+.012*i)*k,.104,-.02+i*.036),.007,light,1)
		for j in 6:tube.call(0,0,-.294+j*.037,-.286+j*.037,.061,light,1)
	else:
		tube.call(0,.117,-.41,.03,.044,BLACK)
		for z in [-.41,-.39,-.27,-.12,-.03,.024]:tube.call(0,.117,z,z+.012,.05,BRASS)
		for z in [-.3,-.13]:plate(0,.079,z,.037,.046,.044,LEATHER)
		tube.call(0,.117,.034,.038,.041,Color("2e1726"))
		tube.call(0,.117,.038,.04,.034,Color("e59958"),1)
		plate(0,.117,.041,.067,.002,.001,BLACK)
		plate(0,.117,.041,.002,.067,.001,BLACK)
		sphere(-.014,.133,.042,.013,.01,.004,CREAM_COLOR,1)
	var elbow=Vector3(-.328,-.324,-.24)
	var wrist=Vector3(-.079,-.097,-.335)
	line(elbow,wrist,.153,shade)
	var along=(wrist-elbow).normalized()
	var lat=Vector3(-along.y,along.x,0).normalized()
	var face=along.cross(lat).normalized()
	var cuff=func(t,offset,depth):return elbow.lerp(wrist,t)+lat*offset+face*depth
	for t in [.36,.42,.8,.844,.96]:
		line(cuff.call(t,0,0),cuff.call(t+.028,0,0),.166,BRASS if t!=.42 else BLACK)
	match hero:
		0:
			for j in 5:
				var t=.48+j*.065
				line(cuff.call(t,0,0),cuff.call(t+.054,0,0),.168,STEEL)
				line(cuff.call(t+.02,.076,.035),cuff.call(t+.02,.018,.083),.014,light,1)
			for k in [-1,1]:
				line(cuff.call(.435,.073,.03*k),cuff.call(.836,.073,.03*k),.029,BRASS)
				for t in [.46,.73,.81]:
					var a=cuff.call(t,.083,.032*k)
					put("orb",a,Vector3.ONE*.018,LIGHT)
			for k in [-1,1]:
				for j in 6:
					var z=-.185+.027*j
					tube.call(.066*k,.044,z,z+.012,.006,light,1)
		1:
			for k in [0,2,4]:
				for j in 29:
					var t=j*.36+k
					var a=cuff.call(.16+j*.027,.098*cos(t),.098*sin(t))
					var b=cuff.call(.16+(j+1)*.027,.098*cos(t+.36),.098*sin(t+.36))
					line(a,b,.006,light,1)
			for j in 6:
				plate(-.07,-.04,-.33+j*.017,.014,.014,.013,LIGHT,PI/4)
		2:
			for j in 6:
				var t=.42+j*.061
				var a=cuff.call(t,.036,.078)
				var b=cuff.call(t+.056,.077,.037)
				line(a,b,.006,LIGHT)
				line(cuff.call(t,.077,.037),cuff.call(t+.056,.036,.078),.006,LIGHT)
			for i in 24:
				var t=TAU*i/24
				tube.call(.047*cos(t),.117+.047*sin(t),-.013,.012,.003,BRASS)
				tube.call(.037*cos(t),.117+.037*sin(t),.041,.044,.002,BLACK)
			for k in [-1,1]:
				for j in 10:
					var z=-.257+j*.019
					line(Vector3(.041*k,.125,z),Vector3(.044*k,.108,z+.013),.0025,LIGHT)
	sphere(-.057,-.064,-.351,.145,.116,.17,LEATHER)
	for i in 4:
		var z=-.399+i*.033
		sphere(-.082,-.022,z,.068,.107,.037,BLACK)
		sphere(-.099,.003,z,.049,.051,.035,BRASS if hero==0 else LEATHER)
		sphere(-.109,.014,z,.019,.027,.02,LIGHT)
	line(Vector3(.007,-.086,.029),Vector3(.158,-.318,.294),.163,shade)
	sphere(0,-.091,.022,.122,.151,.157,BLACK)
	finish(id)
	return part(parent,id)
const CREAM_COLOR=Color("ffedc8")



func district(parent):
	begin()
	var rail=Color("252636")
	var frame=Color("523943")
	var tile=Color("795254")
	for k in [-1,1]:
		var x=8.92*k
		for i in range(-19,20):
			var y=2.49*clampf((19.5-abs(i))/6.,0.,1.)
			var rot=0. if abs(i)<14 else .393*sign(i)
			put("box",Vector3(x,y-.12,i),Vector3(3.21,.23,1.1),frame,Vector3(rot,0,0))
			for j in [-1,1]:put("box",Vector3(x+1.48*j,y,i),Vector3(.095,.069,1.1),BRASS,Vector3(rot,0,0))
			if i%2==0:
				plate(x-1.42*k,y+.05,i,.28,.028,.1,LIGHT,0,1)
			if abs(i)<14 and i%3==0:
				plate(x-1.35*k,1.21,i,.22,2.44,.22,rail)
				for m in [-1,1]:line(Vector3(x-1.35*k,1.39,i),Vector3(x-1.35*k,2.36,i+m),.157,rail)
		for j in [-1,1]:
			for z in [22*j]:
				var px=k*7.52
				plate(px,3.8,z,.41,7.6,.47,rail)
				for h in [1.,4.7,5.1,7.1,7.55]:plate(px,h,z,.56,.11,.61,BRASS)
				for d in [-1,1]:
					var anchor=Vector3(px,4.7,z+.26*d)
					for i in 13:
						var a=i*PI/26
						var b=(i+1)*PI/26
						line(anchor+Vector3(k*3.1*(cos(a)-1),2.4*sin(a),0),anchor+Vector3(k*3.1*(cos(b)-1),2.4*sin(b),0),.146,rail)
				if k==1:continue
				for index in 19:
					var loc=-6.75+index*.75
					for front in [-1,1]:
						plate(loc,7.39,z+.278*front,.67,.324,.044,frame)
						sphere(loc-.27,7.4,z+.314*front,.059,.059,.036,LIGHT)
						sphere(loc+.27,7.4,z+.314*front,.059,.059,.036,LIGHT)
					if index%3==0:
						line(Vector3(loc,7.14,z),Vector3(loc,6.81,z),.044,BLACK)
						sphere(loc,6.78,z,.177,.23,.177,Color("ffcc88"),1)
				plate(0,7.4,z,15.2,.51,.53,rail)
				plate(0,7.71,z,15.2,.073,.64,BRASS)
				for i in range(-12,13):
					plate(i*.58,8.07,z,.032,.87,.035,rail)
				plate(0,8.47,z,15.22,.058,.068,rail)
				for d in [-1,1]:
					plate(0,7.37,z+d*.33,.78,.78,.09,BRASS,PI/4)
					plate(0,7.37,z+d*.39,.56,.56,.06,rail,PI/4)
					plate(0,7.37,z+d*.44,.33,.33,.08,LIGHT,PI/4,1)
	for side in [-1,1]:
		for i in range(-6,7):
			var x=i*7.6
			var z=side*(55+abs(i%3)*1.8)
			var h=16+5*sin(14*i)+4*cos(i)
			plate(x,h*.5,z,6,h,5,rail)
			plate(x,h,z,4,4,4,frame)
			plate(x,h+2,z,2.74,2.74,2.74,rail)
			plate(x,h+5,z,.087,6,.087,BLACK)
			sphere(x,h+8,z,.24,.24,.24,Color("ff8562"),1)
			for n in range(-2,3):
				for j in 6:
					if sin(i*n+3*j)>.01:plate(x+n,h-1.5-j*1.73,z-2.53*side,.22,1.,.04,LIGHT,0,1)
		for z in [-29,-13,0,13,29]:
			var x=side*(5 if z else 6)
			for k in [-1,1]:
				for d in [-1,1]:
					plate(x+1.27*d,1,z+1.78*k,.162,2.04,.168,rail)
					for y in [.13,.34,1.65,1.9]:
						plate(x+1.27*d,y,z+1.78*k,.18,.051,.18,BRASS)
				for i in 9:
					plate(x+1.32*k,1,z-1.36+i*.34,.073,1.5,.28,frame if i%2 else rail)
				plate(x+1.37*k,1.41,z,.05,.06,3.02,BRASS)
				plate(x+1.37*k,.54,z,.05,.06,3.02,BRASS)
				put("box",Vector3(x+1.4*k,.98,z),Vector3(.052,.57,.57),LIGHT,Vector3(PI/4,0,0))
				put("box",Vector3(x+1.44*k,.98,z),Vector3(.06,.465,.465),BLACK,Vector3(PI/4,0,0))
				put("box",Vector3(x+1.47*k,.98,z),Vector3(.06,.25,.25),Color("ffb866"),Vector3(PI/4,0,0),1)
			plate(x,2.03,z,2.74,.095,3.77,rail)
	finish("district")
	part(parent,"district")



func heart(parent,side):
	var key="bell%d"%side
	var light=Color("f84d61") if side<0 else Color("69ffce")
	var shell=Color("441828") if side<0 else Color("123638")
	if not cache.has(key):
		begin()
		for j in 6:ring(.094+.18*j,2.13-j*.14,2.13-j*.14,.18,BRASS if j%2 else STEEL)
		ring(1.09,1.43,1.43,.05,light,1)
		for k in [-1,1]:
			for d in [-1,1]:
				var x=k*1.52
				var z=d*.77
				plate(x,2.96,z,.36,5.25,.36,STEEL)
				for y in [1.01,1.17,4.71,5.14,5.82]:
					plate(x,y,z,.54,.11,.54,BRASS)
				for m in [-1,1]:
					plate(x+m*.126,3,z+d*.19,.043,3.54,.034,light,0,1)
				put("rod",Vector3(x,6.11,z),Vector3(.32,.68,.32),BRASS)
				sphere(x,6.49,z,.222,.222,.222,light,1)
				line(Vector3(x,4.96,z),Vector3(0,6.58,z),.24,BRASS)
				line(Vector3(x,4.69,z),Vector3(0,6.18,z),.15,STEEL)
		cloth([[2.31,1.37,1.37],[2.5,1.32,1.32],[2.8,1.04,1.04],[3.3,.848,.848],[4.12,.756,.756],[4.42,.58,.58],[4.64,.32,.32]],shell,.019)
		for k in 20:
			var a=k*PI/10
			var dir=Vector3(sin(a),0,cos(a))
			line(Vector3.UP*2.85+dir*1.024,Vector3.UP*3.35+dir*.85,.045,BRASS)
			line(Vector3.UP*3.35+dir*.85,Vector3.UP*4.07+dir*.76,.043,BRASS)
			put("orb",Vector3.UP*2.57+dir*1.28,Vector3.ONE*.083,light,Vector3.ZERO,1)
		for row in [[2.3,1.42],[2.41,1.388],[2.73,1.196],[3.99,.798],[4.16,.779],[4.59,.48]]:
			ring(row[0],row[1],row[1],.083,BRASS)
		ring(2.24,1.325,1.325,.038,light,1)
		ring(4.99,.134,.134,.86,BRASS)
		ring(5.41,1.91,1.91,.182,BLACK)
		ring(5.53,1.96,1.96,.07,BRASS)
		sphere(0,1.83,0,.976,.976,.976,light,1)
		for k in [-1,1]:
			var center=Vector3(0,3.45,k*1.12)
			for i in 48:
				var a=i*PI/24
				var u=Vector3(cos(a),sin(a),0)
				var v=Vector3(cos(a+PI/24),sin(a+PI/24),0)
				line(center+u*.88,center+v*.88,.053,LIGHT)
				line(center+u*.91,center+u*(1.34 if i%4==0 else .99),.032,light if i%4==0 else BRASS,1 if i%4==0 else 0)
			sphere(0,3.45,k*1.14,1.67,1.67,.128,BLACK)
			plate(0,3.45,k*1.25,1.03,1.03,.095,BRASS,PI/4)
			plate(0,3.45,k*1.327,.917,.917,.063,light,PI/4,1)
			plate(0,3.45,k*1.38,.672,.672,.062,BLACK,PI/4)
			sphere(0,3.45,k*1.42,.51,.51,.207,LIGHT,1)
			plate(0,6.18,k*.92,.66,.66,.127,light,PI/4,1)
		finish(key)
	return part(parent,key)

