extends RefCounted
# Build the small plates, spines and leaf clusters as one indexed skin per animal.
var st=SurfaceTool.new()
var count=0
var dark
var mid
var edge
var accent

func pin(p,d,w,thick,c,bow=Vector3.ZERO,facets=8):
	var tangent=d.normalized()
	var across=tangent.cross(Vector3.BACK if abs(tangent.z)<.92 else Vector3.UP).normalized()
	var normal=across.cross(tangent)
	for j in 9:
		var t=j/8.
		var profile=.012+pow(maxf(.0,sin(PI*(.14+.86*t))),.71)*(1.-.44*t)
		var center=p+t*d+bow*(4.*t*(1.-t))
		for k in facets+1:
			var a=k*TAU/facets
			var shade=.77+.23*absf(sin(a))
			var tint=c.lerp(edge,smoothstep(.57,1.,t)*.67)*shade
			tint.a=1.
			st.set_color(tint)
			st.set_uv(Vector2(k/float(facets),t))
			var ridge=1.+.14*cos(4.*a+t*2.)
			st.add_vertex(center+(across*cos(a)*w+normal*sin(a)*thick)*profile*ridge)
			if j and k:
				var last=count-facets-1
				for idx in [last-1,last,count,last-1,count,count-1]:
					st.add_index(idx)
			count+=1

func build(r):
	var id=r.id
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	mid=r.skin
	dark=mid.darkened(.54)
	edge=r.bone.lightened(.12) if id!=6 else Color("79321c")
	accent=r.fire.darkened(.33)
	for s in [-1,1]:
		match id:
			0:
				for j in 8:
					var f=j/8.
					pin(Vector3(s*.09,.41-f, .32),Vector3(s*(.29-.13*f),-.19,.06),.124,.069,mid,Vector3(0,.03,.067))
				for j in 6:
					pin(Vector3(s*(.06+j*.056),1.08,.38),Vector3(s*.17,.46-.048*j,-.29),.088,.061,dark)
				pin(Vector3(s*.19,.92,.43),Vector3(s*.34,.25,.095),.08,.065,dark)
			1:
				for j in 23:
					var f=j/23.
					pin(Vector3(s*(.28+.47*sin(f*PI)),.22,-1.28+f*1.48),Vector3(s*.21,.28+.36*sin(f*PI),-.38),.1,.07,dark,Vector3(s*.11,0,0))
				for j in 7:pin(Vector3(s*.25,-.27,.77+j*.054),Vector3(-s*.16,-.19,.06),.038,.033,edge)
			2:
				for j in 26:
					var a=j*TAU/26
					var ray=Vector3(cos(a),sin(a),0)
					pin(Vector3.UP*.48+ray*(.49+s*.08)+Vector3.BACK*(.41+s*.093),-ray*.22+Vector3.BACK*.24,.052,.048,edge,ray*.068)
			3:
				for j in 30:
					var ray=Vector3(cos(j*TAU/30),0,sin(j*TAU/30))
					pin(Vector3.UP*(.83+s*.13)+ray*.98,ray*.43+Vector3.DOWN*(.62+.16*cos(j*4.)),.135,.045,accent,ray*.16)
			4:
				for j in 9:
					pin(Vector3(s*(.7+.047*j),-.25,.52-.13*j),Vector3(s*.51,.43-j*.028,-.18),.154,.128,mid)
				for k in 6:pin(Vector3(s*1.4,.51,.87-k*.12),Vector3(s*.17,.47,.16),.103,.082,dark)
			5:
				for j in 14:
					pin(Vector3(s*.48,1.52,.68-.07*j),Vector3(s*(.44+.034*j),.18+.04*j,-.39),.104,.035,accent,Vector3(0,.13,0))
				for j in 13:pin(Vector3(s*.29,.83-.124*j,.39-.058*j),Vector3(s*.33,-.28,-.04),.13,.061,mid)
			6:
				if s==1:continue
				for j in 5:
					for k in 12:
						var ray=Vector3(cos(k*TAU/12+j*.19),0,sin(k*TAU/12+j*.19))
						var base=ray*(.94-j*.093)+Vector3.UP*(-.88+j*.39)
						pin(base,ray*(.22+.15*sin(k*7.))+Vector3.UP*(.51+.16*cos(k*8.+j)),.31-j*.024,.21,Color("3b2830") if k%2 else Color("211e29"),ray*.062,5)
			7:
				for j in 36:
					var a=j*TAU/36
					var ray=Vector3(cos(a),sin(a),0)
					pin(Vector3.BACK*s*.19+ray*.64,ray*(.56 if j%3==0 else .36),.059,.061,Color("aa7233"),Vector3.ZERO,4)
			8:
				for j in 26:
					var f=j/26.
					pin(Vector3(s*.28,.51,-1.47+f*1.9),Vector3(s*.29,.29+.39*f,-.37),.089,.046,Color("975531"),Vector3(.037*s,.11,0))
				for j in 11:pin(Vector3(s*.16,.79-.064*j,.69),Vector3(s*(.22+.024*j),-.42,.11),.116,.068,mid)
			9:
				for j in 19:
					var f=j/19.
					pin(Vector3(s*(.3+f*1.87),.14+f*.24,.31-.43*f),Vector3(s*.56,.037,-1.95+f*1.55),.245,.085,Color("296589"),Vector3(0,.22,0))
			10:
				for j in 13:
					pin(Vector3(s*.26,1.46-j*.056,.28),Vector3(s*(.23+.039*j),.26-.074*j,.11),.077,.046,dark,Vector3(s*.08,.01,.093))
			11:
				for j in 7:
					pin(Vector3(s*.079,.98-j*.061,.44),Vector3(s*(.3-.028*j),-.23,.16),.107,.084,Color("39617d"),Vector3(0,0,.052),5)
				for j in 6:
					pin(Vector3(s*(.08+j*.049),1.27,.41),Vector3(s*(.13+.057*j),.79-.089*j,-.09),.123,.092,Color("75b3cb"),Vector3.ZERO,5)
					pin(Vector3(s*.42,-.95+j*.124,.28),Vector3(s*.13,.26,.18),.283,.133,mid,Vector3.ZERO,5)
			12:
				for j in 35:
					var a=j*TAU/35
					var ray=Vector3(cos(a),sin(a),0)
					pin(Vector3(0,.54,.79+s*.12)+ray*(.69+s*.14),-ray*.33+Vector3.BACK*.27,.069,.046,edge,ray*.086)
			13:
				for j in 5:
					var x=(j-2)*.79
					for i in 5:
						pin(Vector3(x+s*.18,1.48-abs(x)*.57,.14-i*.052),Vector3(s*(.22+.049*i),.31+.027*i,-.41),.092,.056,mid,Vector3(0,.083,0))
			14:
				for j in 280:
					var a=j*2.39996
					var radius=.37+2.17*sqrt(j/280.)
					var p=Vector3(radius*cos(a),2.19+.44*sin(17.*a)-radius*.14,radius*sin(a))
					var c=Color("942454").lerp(Color("f79f81"),.5+.47*sin(a*22.))
					pin(p,Vector3(.53*cos(a),.18*s+.14*cos(j),.53*sin(a)),.21,.067,c,Vector3(0,.12,0),5)
	st.generate_normals()
	st.generate_tangents()
	var mesh=MeshInstance3D.new()
	mesh.set_meta("decoration",true)
	mesh.mesh=st.commit()
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://scutes.gdshader")
	mat.set_shader_parameter("pattern",r.game.art.beast_hide(id))
	mat.set_shader_parameter("metal",.76 if id in [7,8,11] else .15)
	mesh.material_override=mat
	r.root.add_child(mesh)
