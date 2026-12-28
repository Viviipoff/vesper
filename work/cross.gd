
var blocks=[]
var guards=[null,null]
var holds=[0.,0.]
var control=[0.,0.]
var signs=[-1,1]
var rings=[]
var names=["MERIDIAN","CRUCIBLE"]
var dyes=[Color("ce9bff"),Color("ff943f")]
var lifts=[]
var spring_time=0.
func barrier(p,size):
	solid(p,size)
	blocks.append(AABB(p-size*.5,size))

func crossroads():
	for i in 2:
		var k=signs[i]
		var col=dyes[i]
		var center=k*27.
		for section in [[-36,16],[-12,16],[12,16],[36,16]]:
			barrier(Vector3(15*k,7,section[0]),Vector3(8.86,14,section[1]))
		for end in [-1,1]:
			var monument=from_blender("Meridian" if not i else "Crucible",self)
			monument.position=Vector3(center,0,end*39)
			barrier(monument.position+Vector3.UP*5.,Vector3(7.7,10.,7.7))
			contact(monument,12.,11.,.042)
		var circle=hoop(Vector3(center,.047,0),col)
		circle.scale=Vector3.ONE*4.4
		rings.append(circle)
		for j in [-1,1]:
			var p=Vector3(center+j*5.87,0,0)
			var totem=from_blender("Meridian" if not i else "Crucible",self)
			totem.position=p
			totem.scale=Vector3(.229,.51,.229)
			barrier(p+Vector3.UP*2.,Vector3(1.95,4.,1.95))
			contact(totem,3.8,3.8,.046)
		for z in [-24,0,24]:
			for x in [10.7,19.41]:
				placard(Vector3(x*k,6.1,z),names[i] if x<12 else "LANTERN ROW",col,-k if x<12 else k)
			for j in [-1,1]:
				for x in [11.36,18.64]:
					var colpos=Vector3(x*k,2.77,z+j*3.79)
					detail(self,colpos,Vector3(.7,5.67,.7),Color("47323d"),0,1)
					detail(self,colpos,Vector3(.77,.16,.77),col,0,1,true)
			for j in [-1,1]:
				var at=Vector3(center+j*5.,.04,z+j*5)
				var pad=hoop(at,col)
				pad.scale=Vector3.ONE*1.35
				lifts.append(at)
				detail(self,at,Vector3(1.66,.065,1.66),Color("302738"),0,1)
				for m in [-1,1]:
					var chevron=detail(self,at+Vector3(.213*m,.054,0),Vector3(.62,.018,.13),col,0,0,true)
					chevron.rotation.y=-m*.64
		for z in range(-32,33,8):
			var lamp=OmniLight3D.new()
			add_child(lamp)
			lamp.position=Vector3(center+sin(z)*3.,4.7,z)
			lamp.light_color=col
			lamp.light_energy=11.2
			lamp.omni_range=10.
			lamp.distance_fade_enabled=true
			lamp.distance_fade_begin=22
			lamp.distance_fade_length=8
		for j in [-1,1]:
			var p=Vector3(center+6.05*j,2.26,12.*j)
			barrier(p,Vector3(2.94,4.52,10.))
			var gallery=detail(self,p,Vector3(2.94,4.52,10.),Color("392a42"))
			var wall=gallery.material_override
			art.surface(wall,"brick_wall_001",Vector3(2.,2.,1.),.86,.42)
			wall.albedo_color=Color("dfced6")
			for h in [1.32,4.32,4.48]:detail(self,p+Vector3(0,h-2.26,0),Vector3(3.04,.061,10.1),col,0,0,true)
			for z in range(-4,5,2):
				detail(self,p+Vector3(-j*1.5,.51,z),Vector3(.1,2.31,1.03),Color("221c32"))
				detail(self,p+Vector3(-j*1.56,.51,z),Vector3(.015,1.84,.12),col,0,0,true)

func placard(p,txt,tint,sign_x):
	detail(self,p,Vector3(.38,1.56,8.35),Color("221729"))
	for j in [-1,1]:detail(self,p+Vector3.UP*.733*j,Vector3(.42,.065,8.4),tint,0,0,true)
	var board=Label3D.new()
	board.font=heading
	board.text=txt
	board.font_size=84
	board.outline_size=5
	board.pixel_size=.011
	board.modulate=tint
	board.rotation.y=sign_x*PI/2
	board.position=p+Vector3.RIGHT*sign_x*.22
	add_child(board)

func ward_tick(dt):
	spring_time=maxf(0.,spring_time-dt)
	for i in 2:
		var point=rings[i].position
		var distance=Vector2(cam.position.x-point.x,cam.position.z).length()
		if holds[i]>0:
			holds[i]=maxf(0.,holds[i]-dt)
			if not i:charge=minf(100.,charge+dt*1.7)
			if holds[i]<=0:
				guards[i].node.queue_free()
				units.erase(guards[i])
				guards[i]=spawn(-1,1,point.x,-5.,signs[i])
				rings[i].material_override.albedo_color=dyes[i]
			continue
		if guards[i].hp<=0 and distance<4.4 and dead<=0:
			control[i]+=dt
			if control[i]>=2.:
				control[i]=0.
				money+=390
				holds[i]=52.
				rings[i].material_override.albedo_color=BLUE
				message("MERIDIAN    /    REGEN + CHARGE" if not i else "CRUCIBLE    /    ARMOR DOWN + HEAVIES")
				pulse(point,6.,BLUE)
				sfx(824,.4)
		else:control[i]=maxf(0.,control[i]-dt*.65)

func city_map():
	var mid=Vector2(94,187)
	plate(26,104,136,170,Color("141024da"))
	for x in [-27,0,27]:
		var lane=mid+Vector2(x*1.71,0)
		hud.draw_line(lane-Vector2(0,68),lane+Vector2(0,68),Color("514259"),17)
	for z in [-24,0,24]:
		var gate=mid+Vector2(0,z*1.71)
		hud.draw_line(gate-Vector2(44,0),gate+Vector2(44,0),Color("514259"),8)
	for a in units:
		if a.hp<=0 or a.ward:continue
		var p=a.node.position
		hud.draw_circle(mid+Vector2(p.x,p.z)*1.71,4 if a.kind>=1 else 1.72,BLUE if a.side==1 else RED)
	for i in 2:
		var x=94+signs[i]*46
		var c=dyes[i] if holds[i]<=0 else BLUE
		hud.draw_circle(Vector2(x,187),8,c)
		label("M" if not i else "C",x-10,191,12,INK,20)
		if holds[i]>0:label("%ds"%ceili(holds[i]),x-20,214,13,BLUE,40)
		if abs(cam.position.x-signs[i]*27)<8. and holds[i]<=0:
			var txt="DEFEAT "+("ORACLE" if not i else "KILN") if guards[i].hp>0 else ("STAND IN THE RING" if control[i]<=0 else "CAPTURING   %d%%"%int(control[i]*50))
			plate(440,145,400,34,INK)
			label(names[i]+"   /   "+txt,440,168,16,c,400)
	var here=mid+Vector2(cam.position.x,cam.position.z)*1.71
	var facing=Vector2.UP.rotated(-cam.rotation.y)
	hud.draw_circle(here,6,INK)
	hud.draw_colored_polygon(PackedVector2Array([here+facing*9,here+facing.rotated(2.36)*6,here+facing.rotated(-2.36)*6]),Color.WHITE)

