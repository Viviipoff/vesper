extends RefCounted

const NAMES=["La maison des cartes","Le jardin des simples","La bibliothèque","La veillée","La maison des marées","La taillerie","La forge","La poste des cimes","La lutherie","Le cabinet des étoiles"]
const HUES=["367985","467653","983e39","c77539","216178","6f507d","9c4430","326581","a56b36","344768"]
var g
var b
var groups={}
var heights={}

var rooms=[]
var river=preload("res://river.gd").new()
var hands=[]
var center=Vector3.ZERO
var side=1
var visited={}
var ember=Color("ffb95c")*2.7
var brass=Color("bf8742")
var oak=Color("492c21")

func craft(index,tint=Color.WHITE):
	var names=["wood_table_001","rough_plaster_03","brick_wall_001","roof_tiles_14","fabric_pattern_07","metal_plate_02","brown_leather"]
	var tex=g.art.maps(names[index])
	if index not in [4,6] and not heights.has(index):
		var height=Image.load_from_file("res://surfaces/%s_height.jpg"%names[index])
		height.generate_mipmaps()
		heights[index]=ImageTexture.create_from_image(height)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://craft.gdshader")
	mat.set_shader_parameter("finish",index)
	mat.set_shader_parameter("tint",tint)
	if index not in [4,6]:mat.set_shader_parameter("elevation",heights[index])
	for j in 3:mat.set_shader_parameter(["pigment","detail","grain"][j],tex[j])
	return mat

func trim(p,size,color,rotation=Basis.IDENTITY,shape=0):
	if shape==0 and color==brass:shape=7
	if not groups.has(shape):groups[shape]=[]
	groups[shape].append([Transform3D(rotation*Basis.from_scale(size),p),color])

func beam(a,z,width,color):
	var d=z-a
	trim((z+a)*.5,Vector3(width,d.length()+.01,width),color,Basis(Quaternion(Vector3.UP,d.normalized())))

func lantern(p,r=.22):
	trim(p,Vector3(r,r*1.52,r),ember,Basis.IDENTITY,2)
	for h in [-1,1]:trim(p+Vector3.UP*r*h*.76,Vector3(r*1.23,r*.23,r*1.23),brass)

func light(p,r):
	var l=OmniLight3D.new()
	l.position=p
	l.light_color=Color("ffc17a")
	l.light_energy=2.3
	l.omni_range=r
	l.distance_fade_enabled=true
	l.distance_fade_begin=18.
	l.distance_fade_length=8.
	g.add_child(l)

func wall(p,s,kind=6):
	b.box(p,s,kind)
	g.barrier(p,s)

func at(x,y,z):
	return center+Vector3(side*x,y,z)

func profile(i,high,dye):
	var apex=at(-4.2,high+3.4,0)
	var hub=at(-5.65,high+1.42,0)
	for j in 24:
		var a=j*TAU/24
		var axis=Vector3(0,cos(a),sin(a))
		var tangent=Vector3(0,-sin(a),cos(a))
		beam(hub+axis*.98-tangent*.136,hub+axis*.98+tangent*.136,.13,brass)
		if j%3==0:beam(hub,hub+axis*.97,.048,oak)
	trim(hub+Vector3.RIGHT*side*.084,Vector3(.1,1.9,1.9),ember,Basis.IDENTITY,2)
	if i in [0,4,7,9]:
		var radius=1.31 if i!=9 else 2.26
		for j in 12:
			var a=j*TAU/12
			var axis=Vector3(cos(a),0,sin(a))
			var p=apex+axis*radius
			beam(p-Vector3.UP*1.6,p+Vector3.UP*2.15,.145,oak)
			beam(p+Vector3.UP*2.15,apex+Vector3.UP*4.38,.13,brass)
		g.solid(apex+Vector3.UP*2.15,Vector3(radius*2.27,.41,radius*2.27))
		for j in 9:
			var r=radius*(1.3-j*.14)
			g.solid(apex+Vector3.UP*(2.15+j*.26),Vector3(r*1.6,.38,r*1.6))
			trim(apex+Vector3.UP*(2.15+j*.26),Vector3(r*2,.46,r*2),dye if j%3 else brass,Basis.IDENTITY,1)
		lantern(apex+Vector3.UP*4.8,.46)
		if i==9:
			for j in 3:
				var ring=g.hoop(apex+Vector3.UP*4.8,brass)
				ring.scale=Vector3.ONE*(2.1+j*.31)
				ring.rotation.x=.45+j*.54
				hands.append([ring,.22+j*.13])
	elif i in [3,5,6]:
		for j in (3 if i==6 else 1):
			var flue=apex+Vector3(j*1.35*side,0,1.96)
			var h=2.3+1.1*j
			g.solid(flue+Vector3.UP*(h*.5-1.32),Vector3(1.,h+2.64,1.))
			b.box(flue+Vector3.UP*(h*.5-1.32),Vector3(1.,h+2.64,1.),3)
			for k in 4:trim(flue+Vector3.UP*(h-.26*k),Vector3(1.23,.14,1.23),brass if k%2 else oak)
	else:
		for j in [-1,1]:
			var p=at(-4.55,high+1.61,j*3.59)
			g.solid(p+Vector3.UP*.13,Vector3(2.42,2.26,1.98))
			trim(p,Vector3(2.42,2.,1.98),dye)

			for k in [-1,1]:
				trim(p+Vector3(0,1.14,k*.63),Vector3(3.,.21,1.78),oak,Basis(Vector3.RIGHT,k*.51))
			trim(p-Vector3.RIGHT*side*1.23,Vector3(.13,1.31,1.32),ember,Basis.IDENTITY,2)
			for k in [-1,0,1]:trim(p+Vector3(-1.32*side,0,.38*k),Vector3(.09,1.55,.064),brass)
	# Suspended guild plaques face pedestrians on both sides.
	var sign_at=at(-6.46,2.77,-2.16)
	beam(sign_at+Vector3.UP*.82,sign_at+Vector3(side*1.46,.82,0),.09,brass)
	beam(sign_at+Vector3.UP*.82,sign_at,.074,brass)
	trim(sign_at,Vector3(1.24,1.24,.15),brass,Basis(Vector3.BACK,PI/4))
	trim(sign_at,Vector3(1.11,1.11,.17),dye,Basis(Vector3.BACK,PI/4))
	for z in [-1,1]:
		var label=Label3D.new()
		label.position=sign_at+Vector3.BACK*z*.11
		label.rotation.y=PI if z<0 else 0.
		label.text="%02d"%(i+1)
		label.font_size=96
		label.pixel_size=.005
		label.modulate=Color("fff1bf")
		g.add_child(label)

func arched_window(p,dye,i):
	var out=Vector3.LEFT*side
	var base=p+out*.104+Vector3.UP*.19
	var stone=Color("dfbe8e")
	for j in 17:
		var u=(j-8)/8.5
		var h=1.28+sqrt(1.-u*u)
		var pane=base+Vector3(0,h*.5-1.28,u)
		var tint=Color("ffcc83").lerp(dye,.12+.38*pow(abs(u),3.))
		trim(pane,Vector3(.052,h,.119),tint,Basis.IDENTITY,9)
	for j in 17:
		var a=(j+.5)*PI/17.
		var ray=Vector3(0,sin(a),cos(a))
		var rot=Basis(Vector3.RIGHT,-a)
		var keystone=j==8
		trim(base+ray*1.11+out*.103,Vector3(.39 if keystone else .24,.199,.39 if keystone else .25),stone.lightened(.11*cos(j)),rot,3)
		trim(base+ray*.966+out*.093,Vector3(.15,.193,.092),oak,rot)
		if j%3==2:
			beam(base+out*.093,base+ray*.97+out*.093,.042,brass)
	for k in [-1,1]:
		for j in 4:
			trim(base+Vector3(0,-.17-.327*j,k*1.09)+out*.1,Vector3(.25,.315,.23),stone, Basis.IDENTITY,3)
		trim(base+Vector3(0,-.64,k*.965)+out*.12,Vector3(.14,1.36,.104),oak)
		trim(base+Vector3(0,-.64,k*.48)+out*.088,Vector3(.08,1.32,.058),oak)
	for j in 3:
		trim(base+out*.085-Vector3.UP*j*.63,Vector3(.11,.086,2.08),oak)
	for j in 4:
		var tile=base+out*.14-Vector3.UP*.31+Vector3.BACK*(j-1.5)*.48
		trim(tile,Vector3(.043,.165,.165),dye.lightened(.24),Basis(Vector3.RIGHT,.785),9)
	if i%2==0:
		for j in [-1,1]:beam(p+out*.35+Vector3(0,-1.45,j*.74),p+Vector3(0,-1.94,j*.74),.105,oak)

func house(i):
	side=-1 if i<5 else 1
	center=Vector3(side*15.,0,26.-16.*(i%5))
	rooms.append(center)
	var dye=Color(HUES[i])
	var high=8.6+float((i*7)%4)*.69
	for j in 21:
		var a=(j+.5)*PI/21.
		var ray=Vector3(0,sin(a),cos(a))
		var p=at(-5.43,2.14,0)+ray*1.53
		trim(p,Vector3(.49,.224,.28),Color("ddbb85").darkened(.13*abs(sin(j))),Basis(Vector3.RIGHT,-a),3)
		trim(p-ray*.165,Vector3(.39,.219,.1),oak,Basis(Vector3.RIGHT,-a))
	var face=Color("f1d7ac").lerp(dye,.19)
	wall(at(5,high*.5,0),Vector3(.34,high,11.8),0)
	for k in [-1,1]:
		wall(at(0,high*.5,k*5.9),Vector3(10.,high,.29),1)
		for j in 8:
			var p=at(-5.4,.28+j*.465,k*1.62)
			trim(p,Vector3(.64,.442,.42+.14*(j%2)),Color("d4b481"),Basis.IDENTITY,4)
		wall(at(-5,2.,k*3.82),Vector3(.33,4.,4.18),0)
		for y in [0.,4.4]:
			var p=at(-5.22,y+2.,k*3.69)
			trim(p,Vector3(.14,3.8,4.23),face,Basis.IDENTITY,3)
			arched_window(p,dye,i)
			for j in [-1,1]:
				trim(p+Vector3(-side*.19,0,j*1.45),Vector3(.12,2.2,.65),dye)
				for m in 8:trim(p+Vector3(-side*.26,m*.25-.88,j*1.45),Vector3(.07,.045,.64),brass)
			var sill=p+Vector3(-side*.36,-1.23,0)
			trim(sill,Vector3(.66,.32,2.65),oak)
			for j in 17:
				var pos=sill+Vector3(.14*cos(j),.25,j*.15-1.2)
				trim(pos,Vector3(.29,.34,.31),Color("406339"),Basis.IDENTITY,1)
				for f in 3:trim(pos,Vector3(.18,.36,.25),Color("699044"),Basis(Vector3.UP,j*1.4+f*2.)*Basis(Vector3.RIGHT,.98),10)
				trim(pos+Vector3.UP*(.16+.1*sin(j)),Vector3.ONE*.15,Color("f28c85") if j%3 else Color("fff3bd"),Basis.IDENTITY,1)
		for z in [1.65,5.75]:
			b.box(at(-5.39,high*.5,k*z),Vector3(.34,high,.31),6)
		lantern(at(-5.69,2.56,k*1.65),.37)
		# Rounded tile caps follow the slope down to the copper gutter.
		for tile in 32:
			var crown=at(tile*.39-6.,high+3.82,0)
			trim(crown+Vector3(0,-1.73,k*3.2),Vector3(.18,.19,7.53),dye.lightened(.13),Basis(Vector3.RIGHT,.49*k),1)
		for j in 18:
			var p=at(-5.46,3.83,k*(.17+j*.31))
			trim(p,Vector3(.41,.19,.23),oak)
			trim(p-Vector3.RIGHT*side*.22,Vector3(.058,.093,.093),brass,Basis.IDENTITY,1)

		g.solid(at(0,high+3.68-3.32*.54,k*3.32),Vector3(12.8,.32,7.56),k*atan(.54))
		for j in 17:
			var z=.4*j
			var y=high+3.68-z*.54
			trim(at(0,y,k*z),Vector3(12.8,.22,.59),dye.lightened(.18),Basis(Vector3.RIGHT,k*.49),5)
			trim(at(-6.34,y,k*z),Vector3(.22,.32,.6),brass,Basis(Vector3.RIGHT,k*.49))
			trim(at(-5.,high+(y-high)*.5,k*z),Vector3(.25,maxf(.16,y-high),.44),face)
		for j in 15:
			var height=3.54-j*.234
			var back=at(5.,high+height*.5,k*(.2+.423*j))
			trim(back,Vector3(.31,height,.44),face,Basis.IDENTITY,3)
		beam(at(-5.28,high,k*5.8),at(-5.28,high+3.58,0),.24,oak)
		b.ivy(at(-5.6,high,k*5.6),1.25,2.4+i%3)
	for y in [.18,3.89,4.34,high]:
		b.box(at(-5.26,y,0),Vector3(.68,.24,12.6),6)
	trim(at(-5.,(high+7.5)*.5,0),Vector3(.36,high-7.5,11.7),face)
	trim(at(-5.3,high+1.4,0),Vector3(.18,2.8,.22),oak)
	for k in range(-5,6):
		b.box(at(k,high,0),Vector3(.18,.29,12.8),6)
	# Loft, open stairwell, veranda and exterior walk.
	wall(at(-2.6,4.,0),Vector3(9.6,.32,11.9))
	wall(at(-7.3,4.,0),Vector3(2.2,.32,15.95))
	for j in 16:
		b.box(at(3.35,.13+j*.26,3.85-j*.48),Vector3(2.52,.26,.49),6)
	g.solid(at(3.35,2.01,.25),Vector3(2.5,.28,8.74),atan2(4.16,7.68))
	wall(at(3.35,4.,-4.76),Vector3(2.55,.32,2.24))
	for j in 24:
		b.box(at(0,.026,j*.48-5.52),Vector3(9.8,.052,.47),6)
	for j in [-1,1]:
		for z in [-5.,5.]:
			lantern(at(j*1.62,3.3,z),.32)
			beam(at(j*1.62,3.53,z),at(j*1.62,4.,z),.04,brass)
	light(at(0,2.8,0),6.)
	light(at(-1.,6.4,0),5.8)
	var signpost=Label3D.new()
	signpost.text=NAMES[i]
	signpost.font_size=56
	signpost.pixel_size=.008
	signpost.position=at(-5.86,3.47,0)
	signpost.rotation.y=-side*PI*.5
	signpost.modulate=Color("ffe7b0")
	g.add_child(signpost)
	trim(at(-5.73,3.47,0),Vector3(.24,.74,4.62),dye)
	profile(i,high,dye)
	furnish(i,dye)
	interior(i,dye)

func furnish(i,dye):
	for level in [0.,4.16]:
		for k in [-1,1]:
			for j in 9:
				var p=at(j*1.04-4.16,level+.62,k*5.69)
				trim(p,Vector3(1.02,1.18,.098),oak.lightened(.14))
				trim(p-Vector3.BACK*k*.06,Vector3(.88,.94,.045),oak)
				for s in [-1,1]:
					trim(p+Vector3(s*.416,0,-k*.087),Vector3(.031,.93,.038),brass)
					trim(p+Vector3(0,s*.45,-k*.087),Vector3(.85,.037,.039),brass)
			for y in [.16,1.2,1.29]:
				trim(at(0,level+y,k*5.59),Vector3(9.54,.085,.136),oak.lightened(.22))
			for j in 5:
				var p=at(j*1.96-3.93,level+3.45,k*5.51)
				beam(p,p+Vector3(0,-.7,0),.14,oak)
				beam(p+Vector3(0,-.62,0),p+Vector3(0,.19,-k*.87),.12,oak)
				trim(p+Vector3(0,-.53,-k*.09),Vector3.ONE*.083,brass,Basis.IDENTITY,1)
		var desk=at(-.52,level+.84,3.54)
		wall(desk,Vector3(4.,.19,1.42))
		for k in [-1,1]:
			for t in [-1,1]:trim(desk+Vector3(k*1.72,-.41,.57*t),Vector3(.14,.86,.14),oak)
		trim(at(-1.,level+.074,0),Vector3(5.62,.027,3.9),dye,Basis.IDENTITY,6)
		for j in [-1,1]:
			trim(at(-1,level+.092,1.79*j),Vector3(5.5,.012,.046),brass)
		for j in 5:
			var shelf=at(-1.,level+.28+j*.63,-5.27)
			trim(shelf,Vector3(6.,.11,.86),oak)
			for k in 18:
				var p=shelf+Vector3(k*.315-2.67,.29,0)
				var tint=Color(HUES[(i+j*3+k*7)%10])
				if i in [0,2,7,9]:
					var h=.36+.19*abs(sin(k*4.31+j*.75))
					var w=.21+.08*abs(cos(k*1.7+j))
					p+=Vector3(0,h*.5-.235,.073*cos(j+k*3.48))
					trim(p,Vector3(w,h,.5),tint.lightened(.08+.18*abs(sin(k))),Basis.IDENTITY,8)
					for band in [-1,1]:
						trim(p+Vector3(0,(h*.5-.057)*band,.257),Vector3(w*.94,.016,.026),brass)
					if (k+j)%3:
						trim(p+Vector3(0,.024,.262),Vector3(.146,.09,.028),Color("eac491"),Basis.IDENTITY,3)
					else:trim(p+Vector3(0,.024,.262),Vector3(.061,.061,.022),brass,Basis(Vector3.BACK,.785))
					trim(p+Vector3(0,.11,.26),Vector3(.23,.026,.02),brass)
				elif i in [1,3,4]:
					trim(p,Vector3(.26,.41,.26),tint,Basis.IDENTITY,1)
					trim(p+Vector3.UP*.18,Vector3(.12,.17,.12),brass)
				else:
					trim(p,Vector3(.24,.23,.49),brass if k%4 else dye,Basis(Vector3.BACK,k*.2))
		for x in [-4.,2.]:trim(at(x,level+1.6,-5.27),Vector3(.17,3.2,.96),oak)
		match i:
			0,7:
				for k in 7:trim(desk+Vector3(k*.41-1.3,.14+k*.009,.2*sin(k)),Vector3(.82,.019,.61),Color("eac987"),Basis(Vector3.UP,k*.67))
			1,4:
				for j in 5:
					var pot=desk+Vector3(j*.71-1.4,.28,0)
					trim(pot,Vector3(.48,.47,.48),Color("b76645"),Basis.IDENTITY,1)
					for k in 8:trim(pot+Vector3(.18*cos(k),.37,.18*sin(k)),Vector3(.19,.62,.18),Color("628438"),Basis(Vector3.BACK,sin(k)),1)
			2,3:
				for k in 12:trim(desk+Vector3(.83*floor(k/4.)-.7,.17+.14*(k%4),0),Vector3(.65,.12,.87),Color(HUES[k%10]),Basis(Vector3.UP,.23*cos(k)))
			5,6:
				trim(desk+Vector3.UP*.37,Vector3(1.48,.55,.73),Color("283138"))
				for k in 6:trim(desk+Vector3(k*.22-.54,.74,0),Vector3(.18,.21,.21),ember,Basis.IDENTITY,2)
			8,9:
				for k in 5:
					var ring=g.hoop(desk+Vector3.UP*.92,brass)
					ring.scale=Vector3.ONE*(.92-k*.105)
					ring.rotation.x=.45*k
					hands.append([ring,.22+k*.17])

func clocktower():
	var o=Vector3(0,0,-15)
	for k in [-1,1]:
		var p=o+Vector3.RIGHT*k*4.4
		wall(p+Vector3.UP*9,Vector3(1.6,18,3.4),1)
		for j in 9:
			b.box(p+Vector3.UP*(.4+j*2.),Vector3(1.96,.28,3.7),2)
		for j in 4:
			beam(p+Vector3(0,4+j*.48,1.81),o+Vector3(0,9+j*.27,1.81),.24,brass)
		b.ivy(p+Vector3(0,16,2),1.85,8.)
	wall(o+Vector3(0,9.5,3.8),Vector3(15.6,.6,3.7))
	for j in 12:
		var w=13.-j*.91
		g.solid(o+Vector3.UP*(18.+j*.57),Vector3(w,.65,w*.6))
		trim(o+Vector3.UP*(18.+j*.57),Vector3(w,.65,w*.6),Color("1c575a") if j%3 else brass)
	lantern(o+Vector3.UP*25.,1.24)
	var dial=o+Vector3(0,13.85,2.4)
	trim(dial,Vector3(8.5,8.5,.45),Color("122d3b"),Basis.IDENTITY,1)
	for i in 60:
		var a=i*TAU/60
		var d=Vector3(cos(a),sin(a),0)
		beam(dial+d*4.15,dial+Vector3(cos(a+.105),sin(a+.105),0)*4.15,.18,brass)
		beam(dial+d*3.93+Vector3.BACK*.14,dial+d*(3.25 if i%5==0 else 3.74)+Vector3.BACK*.14,.095,ember)
	for j in 12:
		var ray=Vector3(cos(j*TAU/12),sin(j*TAU/12),0)
		beam(dial+ray*2.7+Vector3.BACK*.23,dial+ray*3.86+Vector3.BACK*.23,.094,brass)
		trim(dial+ray*3.18+Vector3.BACK*.26,Vector3(.213,.213,.076),ember,Basis(Vector3.BACK,PI/4),2)
	for j in 2:
		var pivot=Node3D.new()
		g.add_child(pivot)
		pivot.position=dial+Vector3.BACK*(.38+.11*j)
		g.detail(pivot,Vector3.UP*(1.17+.43*j),Vector3(.16,2.4+.84*j,.12),ember,0,0,true)
		pivot.rotation.z=.87-j*2.
		hands.append([pivot,-.008 if j==0 else -.096])
	lantern(dial+Vector3.BACK*.66,.45)
	for z in [-11.2,17.]:
		if z>0:wall(Vector3(0,9.5,z),Vector3(15.6,.6,3.6))
		for s in [-1,1]:
			var rail=Vector3(0,9.81,z+s*1.72)
			g.solid(rail+Vector3.UP*.47,Vector3(13.4,.94,.13))
			for j in 17:
				var p=rail+Vector3(.82*j-6.56,0,0)
				trim(p+Vector3.UP*.54,Vector3(.126,1.14,.126),oak)
				trim(p+Vector3.UP*1.08,Vector3(.18,.079,.18),brass)
				if j%4==0:lantern(p+Vector3.UP*1.36,.24)
				if j<16:
					beam(p+Vector3.UP,p+Vector3(.82,1.,0),.115,oak)
					beam(p+Vector3.UP*.18,p+Vector3(.82,.18,0),.08,brass)
					beam(p+Vector3.UP*.18,p+Vector3(.82,1.,0),.054,brass)
					beam(p+Vector3.UP,p+Vector3(.82,.18,0),.054,brass)
					if j%3==0:b.ivy(p+Vector3(0,-.34,s*.22),.63,1.52+.55*sin(j))
			trim(rail+Vector3(0,-.52,.11*s),Vector3(15.7,.133,.16),brass)
			for k in [-1,1]:
				beam(rail+Vector3(5.1*k,-.6,0),rail+Vector3(7.7*k,-3.18,0),.27,oak)
		for x in [-7.7,7.7]:
			var p=Vector3(x,4.2,z)
			for j in 19:b.box(p+Vector3(0,j*.3,(18-j)*.52),Vector3(2.,.31,.53),6)
			g.solid(p+Vector3(0,2.63,4.68),Vector3(2,.26,11.),atan2(5.4,9.36))

var keepsakes=[]
const RELICS=["Une carte annotée signale une source sous les Serres.","Mira a sauvé les dernières graines avant la crue.","Les livres du rez-de-chaussée portent encore la marque des eaux.","La table est dressée pour les ouvriers du pont.","Un coquillage de Port Azur sert de sifflet aux passeurs.","Le tailleur polit les éclats bleus du Beffroi.","La première pièce forgée ici était une clé de maison.","Une lettre de Sol annonce le retour des charpentiers.","Les cordes du luth viennent des haubans du vieux port.","Le cadran a redémarré le jour où la ville a rouvert."]
func interior(i,dye):
	for j in 16:
		var step=at(2.15,.13+j*.26,3.85-j*.48)
		trim(step+Vector3.UP*.12,Vector3(.09,.12,.51),brass)
		if j%2==0:trim(step+Vector3.UP*.52,Vector3(.065,1.04,.065),oak)
	beam(at(2.15,1.12,3.85),at(2.15,5.02,-3.35),.112,brass)
	for floor_y in [0.,4.16]:
		for z in [-4.6,-2.3,0.,2.3,4.6]:
			trim(at(4.7,floor_y+1.86,z),Vector3(.25,3.68,.22),oak)
			trim(at(-1.5,floor_y+3.68,z),Vector3(7.6,.27,.25),oak)
		for y in [.31,1.,3.42]:
			trim(at(4.7,floor_y+y,0),Vector3(.13,.12,11.7),brass)
		for j in range(-4,5):
			var p=at(-1.+j*.55,floor_y+.095,0)
			for k in [-1,1]:
				trim(p+Vector3.BACK*k*1.52,Vector3(.22,.012,.22),brass,Basis(Vector3.UP,PI*.25))
		var core=at(-.52,floor_y+2.89,0)
		beam(core,core+Vector3.UP*.91,.06,brass)
		for j in 8:
			var p=core+Vector3(cos(j*PI/4.),-.35,sin(j*PI/4.))*.81
			beam(core,p,.055,brass)
			lantern(p,.16)
		for k in [-1,1]:
			var chair=at(-.52+k*1.25,floor_y+.51,2.25)
			trim(chair,Vector3(.81,.17,.69),dye)
			for x in [-1,1]:
				for z in [-1,1]:
					trim(chair+Vector3(.32*x,-.23,.26*z),Vector3(.076,.48,.076),oak)
			trim(chair+Vector3(0,.35,-.3),Vector3(.77,.68,.1),oak)
		var focal=at(-1.4,floor_y,-2.98)
		match i:
			1,4:
				for j in 5:
					var v=focal+Vector3(j*.76-1.6,.46,0)
					trim(v,Vector3(.74,.97,.74),Color("925138"),Basis.IDENTITY,1)
					for k in 12:
						var ray=Vector3(cos(k),0,sin(k))
						beam(v,v+ray*.45+Vector3.UP*(.88+.33*cos(k)),.045,Color("3c8045"))
						trim(v+ray*.45+Vector3.UP*(.88+.33*cos(k)),Vector3(.33,.51,.32),Color("559353"),Basis(Vector3.BACK,k),1)
			5,6:
				for j in 9:
					trim(focal+Vector3(-1.4+j*.34,.43,0),Vector3(.32,.89,1.5),Color("393039"))
					trim(focal+Vector3(-1.4+j*.34,.93,0),Vector3(.26,.17,1.06),ember,Basis.IDENTITY,2)
				light(focal+Vector3.UP*1.5,3.8)
			_:
				wall(focal+Vector3.UP*.7,Vector3(3.4,.15,1.02))
				for k in [-1,1]:
					trim(focal+Vector3(k*1.38,.36,0),Vector3(.25,.72,.72),oak)
					lantern(focal+Vector3(k*1.38,1.,0),.19)
				for k in 16:
					trim(focal+Vector3((k%4)*.64-.97,.86+.13*floor(k/4.),0),Vector3(.58,.12,.71),Color(HUES[(k+i)%10]),Basis(Vector3.UP,.23*cos(k)))
	var p=at(-.5,5.68,1.14)
	var token=g.detail(g,p,Vector3(.26,.26,.26),ember,.785,0,true)
	keepsakes.append(token)

func find_page():
	for i in keepsakes.size():
		if keepsakes[i].visible and keepsakes[i].position.distance_to(g.cam.position)<2.6:return i
	return -1

var petals=[]
var boats=[]
var lake_center=Vector3(-42,0,27)
var lake_level=0.
func lily_mesh():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 25:
		var t=i/24.
		var width=.68*pow(maxf(0.,sin(PI*t)),.71)*(.64+.55*t)
		for j in 13:
			var u=j/6.-1.
			var ridge=.036*cos(u*18.)*sin(t*PI)
			st.set_uv(Vector2(u*.5+.5,t))
			st.add_vertex(Vector3(width*u,.46*t*t+.36*u*u*width+ridge,3.06*t))
			if i*j:
				var k=i*13+j
				for n in [k-14,k-1,k,k-14,k,k-13]:st.add_index(n)
	st.generate_normals()
	return st.commit()

func pavilion():
	var o=lake_center
	for i in 30:
		var a=i*TAU/30
		var ray=Vector3(cos(a),0,sin(a))
		b.box(o+ray*2.6+Vector3.UP*.08,Vector3(1.65,.16,.68),6,-a)
	for j in 9:
		b.box(o+Vector3(j*.57-2.28,.092,0),Vector3(.56,.18,4.7),6)
	for i in 9:
		b.box(o+Vector3(i*.65+2.6,.09,0),Vector3(.64,.18,2.23),6)
	var post=Vector3(-3.1,0,34.)
	b.box(post+Vector3.UP*1.82,Vector3(.19,3.64,.19),6)
	lantern(post+Vector3.UP*3.8,.34)
	for sign_side in [-1,1]:
		var board=Label3D.new()
		board.text="Pavillon du lac"
		board.position=post+Vector3(-.69,2.73,.13*sign_side)
		board.rotation.y=PI if sign_side<0 else 0.
		board.pixel_size=.008
		board.font_size=47
		g.add_child(board)
	trim(post+Vector3(-.69,2.73,0),Vector3(3.43,.67,.22),Color("1b554e"))

	var teal=Color("15565d")
	var jade=Color("358677")
	# The open east and south bays lead back to the market.
	for k in 20:
		var a=(k+.5)*TAU/20
		var axis=Vector3(cos(a),0,sin(a))
		var tangent=Vector3(-sin(a),0,cos(a))
		var foot=o+axis*7.7
		var top=foot+Vector3.UP*5.45
		if k not in [0,4,5,19]:
			wall(foot+Vector3.UP*2.7,Vector3(.32,5.4,.32))
			for j in 4:
				var p=foot+Vector3.UP*(.33+j*.17)
				trim(p,Vector3.ONE*(.64-j*.072),brass if j%2 else teal)
				trim(top-Vector3.UP*(.16+j*.17),Vector3.ONE*(.74-j*.081),teal if j%2 else brass)
			for s in [-1,1]:
				beam(top-Vector3.UP*1.52,top+tangent*s*1.23,.134,oak)
				beam(top-Vector3.UP*.89,top+axis*s*.83,.14,brass)
			b.ivy(top+axis*.38,.7,1.+1.72*abs(sin(k)))
		for j in 3:
			var p=top+Vector3.UP*.18*j
			beam(p-tangent*1.26,p+tangent*1.26,.19,brass if j==1 else teal)
		var prev=top
		for j in 13:
			var t=(j+1)/13.
			var r=7.7*(1.-t)+1.08*sin(t*PI)
			var y=5.45+6.86*t+.62*sin(t*TAU)
			var p=o+axis*r+Vector3.UP*y
			beam(prev,p,.14,brass)
			if j<11:
				var width=r*.154
				for sign_x in [-1,1]:
					var lip=axis*width*.15+tangent*width*sign_x
					beam(prev+lip,p+lip,.064,jade)
					if (j+k)%3==0:beam(prev,p+lip,.054,teal)
				if j in [1,5,9]:
					beam(p-tangent*width,p+tangent*width,.12,teal)
			prev=p
		var drop=top-axis*1.32
		var chain=1.44+.82*sin(k*2.1)
		beam(drop+Vector3.UP*2.,drop-Vector3.UP*chain,.029,brass)
		lantern(drop-Vector3.UP*chain,.32)
		if k%4==0:light(drop-Vector3.UP*chain,4.)
	lantern(o+Vector3.UP*12.7,.76)
	for j in 4:
		var r=g.hoop(o+Vector3.UP*(11.7+j*.39),brass)
		r.scale=Vector3.ONE*(2.-j*.42)
	var blossom=lily_mesh()
	for k in 10:
		var pivot=Node3D.new()
		g.add_child(pivot)
		pivot.position=o+Vector3.UP*.43
		pivot.rotation.y=k*TAU/10
		var leaf=Node3D.new()
		pivot.add_child(leaf)
		var petal=g.detail(leaf,Vector3(0,0,1.56),Vector3(1.11,.26,3.2),Color("c25b77"),0,2)
		petal.mesh=blossom
		petal.position=Vector3.ZERO
		petal.scale=Vector3.ONE*(.89 if k%2 else 1.)
		petal.material_override=ShaderMaterial.new()
		petal.material_override.shader=preload("res://lotus.gdshader")
		var bead=g.detail(leaf,Vector3(0,.46,2.77)*petal.scale.x,Vector3.ONE*.2,ember,0,2,true)
		petals.append([leaf,petal,bead])
	for k in 3:
		var r=g.hoop(o+Vector3.UP*2.6,Color("f6bf66"))
		r.scale=Vector3.ONE*(.98+k*.23)
		r.rotation.x=.8+k*.49
		hands.append([r,.31+k*.11])
	light(o+Vector3.UP*3.,6.)
	for j in 3:
		var r=g.hoop(o+Vector3.UP*(.24+j*.12),brass)
		r.scale=Vector3.ONE*(2.14-j*.34)
	trim(o+Vector3.UP*.36,Vector3(2.84,.63,2.84),teal,Basis.IDENTITY,1)
	beam(o,o+Vector3.UP*2.7,.16,brass)
	for k in 8:
		var a=k*TAU/8
		var axis=Vector3(cos(a),0,sin(a))
		beam(o+axis*.79+Vector3.UP*.44,o+Vector3.UP*2.45,.065,brass)
		trim(o+Vector3.UP*2.55+axis*.32,Vector3(.32,1.14,.32),ember,Basis(axis,.54),2)
	lantern(o+Vector3.UP*2.65,.57)
	for k in 13:
		var p=o+Vector3(0,.08,k*.61)
		b.box(p,Vector3(2.26,.16,.59),6)
	for k in 64:
		var p=o+Vector3(8.+k*.52,.06,7.15)
		b.box(p,Vector3(.51,.12,2.38),6)
		if k%7==0:
			for z in [-1,1]:lantern(p+Vector3(0,.39,z),.22)
	for k in 14:
		b.box(o+Vector3(8,.052,k*.53),Vector3(2.24,.104,.52),6)
	for k in 3:
		var boat=Node3D.new()
		g.add_child(boat)
		boat.position=o+Vector3(-11.+k*8.,0,-9.-k%2*4.)
		boat.rotation.y=k*.69
		for i in 17:
			var u=(i-8)/8.
			var w=.16+.72*(1.-u*u)
			var mid=Vector3(0,.14+.32*u*u,u*2.52)
			g.detail(boat,mid,Vector3(w*2.,.18,.34),oak)
			for s in [-1,1]:
				g.detail(boat,mid+Vector3(s*w,.19,0),Vector3(.1,.45,.36),teal,s*-.34)
			if i in [4,8,12]:g.detail(boat,mid+Vector3.UP*.33,Vector3(w*2,.1,.32),brass)
		g.detail(boat,Vector3(0,1.,1.95),Vector3(.06,1.36,.06),oak)
		g.detail(boat,Vector3(0,1.72,1.95),Vector3(.27,.44,.27),ember,0,2,true)
		boats.append(boat)

func tide(t,dt):
	var pages=g.progress.get_value("refuge","pages",[])
	lake_level=lerpf(lake_level,pages.size()*.1,1.-exp(-dt*2.))
	for k in petals.size():
		var set_piece=petals[k]
		set_piece[0].rotation.x=-.88+.72*lake_level-.034*sin(t*1.42+k*.63)-.15*(k%2)
		set_piece[1].material_override.set_shader_parameter("lit",k in pages)
		set_piece[2].visible=k in pages
	for k in boats.size():
		boats[k].position.y=.052*sin(t*1.2+k)
		boats[k].rotation.z=.043*sin(t*1.41+k*2.)

var walkers=[]
func promenade():
	for s in [-1,1]:
		for i in 145:
			var z=32.-i*.53
			b.box(Vector3(s*6.28,.028,z),Vector3(7.32,.056,.515),6)

		for j in 3:
			var actor=preload("res://citizen.gd").new()
			g.add_child(actor)
			walkers.append([actor,s,j,0.])
		for z in [-6.,10.,26.,-22.,-38.]:
			for k in [-1,1]:
				var foot=Vector3(s*6.98,0,z+k*5.1)
				wall(foot+Vector3.UP*2,Vector3(.27,4,.27))
				for y in [.24,.46,3.35,3.62]:
					trim(foot+Vector3.UP*y,Vector3(.43,.14,.43),brass)
				beam(foot+Vector3.UP*2.63,foot+Vector3(0,3.85,-k*1.52),.17,oak)
				beam(foot+Vector3.UP*2.63,foot+Vector3(s*1.52,3.85,0),.17,oak)
				b.ivy(foot+Vector3(-s*.5,4.,0),.76,1.66)
			var rail=Vector3(s*6.66,4.14,z)
			for j in 27:
				var p=rail+Vector3.BACK*(j*.6-7.8)
				if abs(p.z+15.)<2.1 or abs(p.z-17.)<2.1:continue
				trim(p+Vector3.UP*.48,Vector3(.081,.98,.081),oak)
				trim(p+Vector3.UP*.98,Vector3(.17,.13,.61),brass)
				if j%4==0:lantern(p+Vector3.UP*1.12,.17)
				if j%5==1:b.ivy(p,1.12,1.42+.44*sin(j))

	river.build(self)
	for i in 24:
		var a=i*TAU/24
		var p=Vector3(-42+cos(a)*8.,.08,27+sin(a)*8.)
		b.box(p,Vector3(2.22,.16,2.12),6,-a)
		if i%3==0:lantern(p+Vector3.UP*.36,.39)
	for i in 14:b.box(Vector3(-33.+i*.94,.08,27),Vector3(.95,.16,2.1),6)

const GUIDES=["Anouk","Éloi","Salomé","Tao","Lison","Basile"]
var nearby=-1
var talking=-1
var resume_at=0.

func animate_street(dt):
	nearby=-1
	var radius=3.25
	for i in walkers.size():
		var w=walkers[i]
		var paused=i==talking and g.elapsed<resume_at and w[0].position.distance_to(g.motor.position)<4.
		if paused:w[3]+=dt
		elif talking==i:talking=-1
		var t=g.elapsed-w[3]
		var phase=t*.13+w[2]*2.094+w[1]*.6
		w[0].position=Vector3(w[1]*(3.69+.38*cos(phase)),.065+.028*abs(sin(t*6.))*absf(cos(phase)),-21.+10.7*sin(phase))
		var offset=g.motor.position-w[0].position
		if offset.length()<radius:
			nearby=i
			radius=offset.length()
		var angle=atan2(offset.x,offset.z) if paused else atan2(-w[1]*.38*sin(phase),10.7*cos(phase))
		w[0].rotation.y=lerp_angle(w[0].rotation.y,angle,1.-exp(-dt*9.))
		var strength=0. if paused else absf(cos(phase))
		w[0].stride=t*6.
		w[0].gait=strength

func leaf_mesh():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 9:
		var t=row/8.
		var w=pow(maxf(.012,sin(PI*t)),.71)*.5
		for col in 5:
			var u=col*.5-1.
			st.set_uv(Vector2(col*.25,t))
			st.add_vertex(Vector3(u*w,t,.21*t*t+.06*absf(u)*w))
			if row and col:
				var k=row*5+col
				for idx in [k-6,k-5,k,k-6,k,k-1]:st.add_index(idx)
	st.generate_normals()
	return st.commit()

func build(game):
	g=game
	b=g.grove
	b.surfaces[0]=craft(1,Color("eedabc"))
	b.surfaces[1]=craft(2,Color("c49f82"))
	b.surfaces[6]=craft(0,Color("d4a985"))
	for i in 10:house(i)
	for i in g.progress.get_value("refuge","pages",[]):
		keepsakes[i].hide()
	clocktower()
	promenade()
	pavilion()
	b.flush()
	for shape in groups:
		var mesh=SphereMesh.new() if shape in [1,2] else BoxMesh.new()
		if shape==10:mesh=leaf_mesh()
		if shape not in [1,2,10]:
			mesh.subdivide_width=2
			mesh.subdivide_height=2
			mesh.subdivide_depth=2
		if shape in [1,2]:
			mesh.radial_segments=12
			mesh.rings=6
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=.69
		if shape==2:mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		if shape==9:
			mat.emission_enabled=true
			mat.emission=Color("ffa54d")
			mat.emission_energy_multiplier=.72
			mat.roughness=.18
		if shape==10:
			var foliage=ShaderMaterial.new()
			foliage.shader=preload("res://citrus.gdshader")
			mesh.surface_set_material(0,foliage)
		else:mesh.material=mat if shape in [1,2,9] else craft(0 if shape==0 else shape-2)
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=mesh
		mm.instance_count=groups[shape].size()
		for j in mm.instance_count:
			mm.set_instance_transform(j,groups[shape][j][0])
			mm.set_instance_color(j,groups[shape][j][1])
		var layer=MultiMeshInstance3D.new()
		layer.multimesh=mm
		g.add_child(layer)
	groups.clear()

func tick(dt):
	river.tick(g.elapsed)
	animate_street(dt)
	tide(g.elapsed,dt)
	for page in keepsakes:
		page.rotate_y(dt*1.8)
		page.position.y=5.68+.12*sin(g.elapsed*2.)
	for h in hands:h[0].rotate_z(dt*h[1])
	for i in rooms.size():
		var p=g.motor.position-rooms[i]
		if abs(p.x)<4.8 and abs(p.z)<5.7 and p.y<8.:visited[i]=true
