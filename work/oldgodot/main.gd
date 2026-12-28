extends Node3D
const BLUE=Color("74f9db")
const RED=Color("ff6072")
const CREAM=Color("ffebc5")
const INK=Color("151424ed")
const GOLD=Color("f1b975")
const HEROES=[
	["ROOK","Brass repeater",320,24,18,.105,"Shockwave","Iron skin","Sunburst","A close-range bruiser. Knock enemies back and absorb incoming fire."],
	["WISP","Arc carbine",210,38,10,.062,"Chain arc","Siphon","Overdrive","A mobile duelist. Chain lightning between targets and steal health."],
	["VICAR","Cathedral rifle",245,8,74,.38,"Smite","Renew","Judgment","A marksman. Stun the enemy line and restore nearby allies."]]
var hero=0
var kit=HEROES[0]
var art=preload("res://art.gd").new()
var cam=Camera3D.new()
var hud=Control.new()
var gun
var muzzle=OmniLight3D.new()
var units=[]
var cover=[]
var mode="select"
var result=""
var elapsed=0.0
var wave=0
var hp=320.0
var maximum=320
var ammo=24
var cooldown=[0.,0.,0.,0.]
var charge=0.
var shield=0.
var boost=0.
var reload_time=0.
var recoil=0.
var zoom=0.
var dash=0.
var dash_dir=Vector3.ZERO
var walk=0.
var vy=0.
var dead=0.
var hurt=0.
var hit=0.
var rank=1
var points=0
var kills=0
var tip=""
var notice=0.
var numbers=[]
var player={"side":1,"kind":1,"node":null,"hp":320.,"y":0.0}
var sounds={}
var test=OS.get_cmdline_user_args().has("test")
var ticks=0

func _ready():
	font.font_names=PackedStringArray(['Segoe UI','Arial'])
	font.font_weight=650
	heading.font_names=PackedStringArray(['Georgia'])
	art.read_art()
	art.model("street",self)
	for side in [-1,1]:
		for z in [-29,-13,0,13,29]:cover.append(Vector3(side*(5 if z else 6),1,z))
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("33224e")
	sky.sky_horizon_color=Color("ffc194")
	sky.sky_curve=.44
	sky.sun_angle_max=9
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e1d3eb")
	env.ambient_light_energy=.53
	env.fog_enabled=true
	env.fog_density=.007
	env.fog_light_color=Color("e7948a")
	env.fog_sky_affect=.1
	cam.environment=env
	for i in 2:
		var light=DirectionalLight3D.new()
		add_child(light)
		light.rotation_degrees=Vector3(-21,6,0) if not i else Vector3(-48,157,0)
		light.light_color=Color("ffcf98") if not i else Color("ffdcc0")
		light.light_energy=1.04 if not i else .32
		light.shadow_enabled=not i
		light.directional_shadow_max_distance=46
		light.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY if i else DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
		light.light_angular_distance=4.2
	var moon=MeshInstance3D.new()
	moon.mesh=SphereMesh.new()
	moon.scale=Vector3.ONE*14
	moon.position=Vector3(-9,33,-84)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.disable_fog=true
	mat.albedo_color=Color("ffebad")
	moon.material_override=mat
	moon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(moon)
	add_child(cam)
	cam.near=.025
	cam.add_child(muzzle)
	muzzle.position=Vector3(.09,-.05,-.35)
	muzzle.light_color=Color("ffb060")
	muzzle.omni_range=1.6
	muzzle.light_energy=0
	player.node=cam
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.draw.connect(draw_hud)
	reset()

func reset():
	if showcase:
		showcase.queue_free()
		showcase=null
	shown=-1
	for a in units:a.node.queue_free()
	units.clear()
	numbers.clear()
	elapsed=0.
	wave=0
	rank=1
	points=0
	kills=0
	cooldown=[0.,0.,0.,0.]
	charge=0
	dead=0
	shield=0
	boost=0
	reload_time=0
	dash=0
	zoom=0
	vy=0
	notice=0
	hit=0
	hurt=0
	recoil=0
	muzzle.light_energy=0
	maximum=kit[2]
	hp=maximum
	ammo=kit[3]
	for side in [-1,1]:
		spawn(side,2,0,23*side)
		spawn(side,3,0,38*side)
	send_wave()
	spawn(-1,1,1,-14)
	if gun:gun.queue_free()
	gun=art.model("gun%d"%hero,cam)
	gun.scale=Vector3.ONE*.28
	gun.hide()
	for part in gun.get_children():part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.position=Vector3(-1.85,1.48,14.6)
	cam.rotation=Vector3(.1,.18,0)
	cam.fov=70

func spawn(side,kind,x,z):
	var node=art.model("unit%d_%d"%[side,kind],self)
	node.position=Vector3(x,0,z)
	var life=[145,445,2300,2850][kind]
	var a={"node":node,"side":side,"kind":kind,"hp":life,"max":life,"y":[1.,1.4,2.4,2.4][kind],"legs":[],"cd":randf()*.3,"stun":0.,"phase":randf()*6,"back":0.}
	if kind<2:
		for k in [-1,1]:
			var leg=art.model("leg%d"%side,node)
			leg.position=Vector3(.19*k,.68,0)
			a.legs.append(leg)
		if kind:
			node.scale=Vector3.ONE*1.42
			regalia(node,3)
		elif mode=="play":node.rotation.y=PI if side>0 else 0.
		a.lane=x
	units.append(a)
	return a

func send_wave():
	for side in [-1,1]:
		for x in [-2.9,-1.2,2.9]:spawn(side,0,x,side*(36 if wave else 8+abs(x)))
	if wave>=6:
		var heavy=spawn(-1,0,1.35,-35)
		heavy.hp=500
		heavy.max=500
		heavy.node.scale=Vector3.ONE*1.5
		heavy.y=1.5
	wave+=1

func play():
	if mode=="select":
		reset()
		cooldown[3]=.16
		cam.position=Vector3(0,1.55,16)
		cam.rotation=Vector3.ZERO
		for a in units:
			if not a.kind and a.side>0:a.node.rotation.y=PI
	mode="play"
	gun.show()
	if not test:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func pause():
	mode="pause"
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and not test:pause()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:
			get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		if mode!="play":
			if e.keycode==KEY_ENTER:play()
			elif e.keycode==KEY_ESCAPE and mode=="pause":play()
			elif e.keycode==KEY_M and mode=="pause":
				mode="select"
				result=""
				reset()
			elif mode=="select" and e.keycode in [KEY_1,KEY_2,KEY_3]:
				hero=e.keycode-KEY_1
				kit=HEROES[hero]
			return
		if e.keycode==KEY_ESCAPE:
			pause()
			return
		if dead>0:return
		match e.physical_keycode:
			KEY_SPACE:
				if cam.position.y<=1.56:vy=7
			KEY_SHIFT:
				if cooldown[0]<=0:
					dash=.175
					dash_dir=direction()
					if dash_dir.length()<.1:dash_dir=Vector3.FORWARD.rotated(Vector3.UP,cam.rotation.y)
					cooldown[0]=2.8
					sfx(240,.23)
			KEY_R:reload()
			KEY_Q:power(1)
			KEY_E:power(2)
			KEY_F:power(3)
	if e is InputEventMouseButton and e.pressed and mode!="play" and e.button_index==1:
		if mode=="select":
			for i in 3:
				if Rect2(68+137*i,311,128,45).has_point(e.position):
					hero=i
					kit=HEROES[i]
		if Rect2(68,494,397,62).has_point(e.position):play()
	if mode=="play" and e is InputEventMouseMotion and dead<=0:
		var k=.002*(1-.42*zoom)
		cam.rotation.y-=e.relative.x*k
		cam.rotation.x=clamp(cam.rotation.x-e.relative.y*k,-1.4,1.4)

func direction():
	return Vector3(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),0,int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,cam.rotation.y)

func clear_path(a,b):
	for o in cover:
		if AABB(o-Vector3(1.33,1,1.85),Vector3(2.66,2.04,3.7)).intersects_segment(a,b)!=null:return false
	return true

func free_at(p):
	if abs(p.x)>10.3 or abs(p.z)>42:return false
	for o in cover:
		if abs(p.x-o.x)<1.72 and abs(p.z-o.z)<2.25:return false
	for a in units:
		if a.kind>=2 and a.hp>0 and Vector2(a.node.position.x-p.x,a.node.position.z-p.z).length()<2.12:return false
	return true

func pos(a):return a.node.position+Vector3.UP*a.y

func target(side):
	for a in units:
		if a.side==side and a.kind>=2 and a.hp>0:return a
	return null

func message(t):
	tip=t
	notice=1.55

func sfx(freq,duration=.13):
	if test:return
	if not sounds.has(freq):
		var stream=AudioStreamWAV.new()
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate=22050
		var bytes=PackedByteArray()
		var n=int(duration*22050)
		bytes.resize(n*2)
		for j in n:
			var p=float(j)/n
			var sample=sin(TAU*freq*duration*p*(1-.47*p))*.56+randf_range(-.42,.42)*exp(-9*p)
			bytes.encode_s16(j*2,int(sample*18000*exp(-5*p)))
		stream.data=bytes
		sounds[freq]=stream
	var audio=AudioStreamPlayer.new()
	add_child(audio)
	audio.stream=sounds[freq]
	audio.finished.connect(audio.queue_free)
	audio.play()

func beam(start,finish,color,r=.012):
	if start.distance_to(finish)<.01:return
	var ray=MeshInstance3D.new()
	var box=BoxMesh.new()
	box.size=Vector3(r,r,start.distance_to(finish))
	ray.mesh=box
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=color
	ray.material_override=mat
	ray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ray)
	ray.position=(start+finish)*.5
	ray.look_at(finish,Vector3.RIGHT if abs(start.direction_to(finish).y)>.98 else Vector3.UP)
	var tween=ray.create_tween()
	tween.tween_property(ray,"scale",Vector3(.01,.01,1),.115)
	tween.tween_callback(ray.queue_free)

func reload():
	if reload_time<=0 and ammo<kit[3]:
		reload_time=1.28
		sfx(330,.22)

func damage(a,d,own=false,crit=false):
	if a.hp<=0 or mode!="play":return
	if a.node==cam:
		if dead>0:return
		hurt=.27
		hp=max(0,hp-d*(.19 if shield>0 else 1.))
		player.hp=hp
		if hp<=0:
			dead=4.
			sfx(82,.6)
		return
	if a.kind>=2:
		if target(a.side)!=a:
			if own:message("BREAK THE SPIRE FIRST")
			return
		if own:
			if pos(a).distance_to(cam.position)>18:
				message("CLOSE TO 18 M  /  "+("SPIRE" if a.kind==2 else "HEART"))
				return
			var assisted=false
			for b in units:
				if b.side==1 and b.kind==0 and b.hp>0 and pos(b).distance_to(pos(a))<19:assisted=true
			if not assisted:
				d*=.32
				message("ARMOR ACTIVE   /   ESCORT A SENTINEL")
		else:d*=1.8
	if own:
		d*=1+.13*(rank-1)
		hit=.13
		if boost<=0:charge=min(100.,charge+d*.103)
		numbers.append([pos(a)+Vector3(.45,.5,0),roundi(d),elapsed,crit])
	a.hp=max(0,a.hp-d)
	if a.hp>0:return
	a.node.hide()
	if not test:
		for i in 9:
			var dir=Vector3(randf_range(-1,1),randf_range(-.5,1.4),randf_range(-1,1))
			beam(pos(a)+dir*.25,pos(a)+dir*.88,GOLD,.065)
	if a.side<0:
		if own:kills+=1
		points+=3 if a.kind else 1
		if points>=5 and rank<6:
			rank+=1
			points-=5
			maximum+=25
			if dead<=0:hp=min(maximum,hp+70)
			message("RANK %d   /   +25 HEALTH   +13%% POWER"%rank)
		sfx(940,.24)
	if a.kind==1:a.back=elapsed+7
	if a.kind==2:message("RED HEART EXPOSED" if a.side<0 else "DEFEND YOUR HEART")
	if a.kind==3:
		result=("VICTORY" if a.side<0 else "DEFEAT")+"    /    %d ELIMINATIONS    /    %d SEC"%[kills,elapsed]
		mode="over"

func power(index):
	if index==3 and charge<100:
		message("CHARGE YOUR ULTIMATE BY DEALING DAMAGE")
		return
	if index!=3 and cooldown[index]>0:return
	message(kit[index+5].to_upper())
	sfx(460+index*110,.42)
	if index==2:
		cooldown[2]=12.
		shield=[5.,1.5,2.][hero]
		var heal=[35,35,155][hero]
		for a in units:
			if a.hp<=0 or a.kind>=2 or pos(a).distance_to(cam.position)>15:continue
			if hero==2 and a.side>0:
				a.hp=min(a.max,a.hp+105)
				beam(cam.position-Vector3.UP*.3,pos(a),BLUE,.09)
			if hero==1 and a.side<0 and clear_path(cam.position,pos(a)):
				damage(a,35,true)
				heal+=28
				beam(cam.position-Vector3.UP*.3,pos(a),BLUE,.09)
		hp=min(maximum,hp+heal)
		return
	if index==3:
		charge=0
		if hero==1:
			boost=7
			return
	else:cooldown[1]=7
	var origin=cam.position-Vector3.UP*.35
	var reached=0
	for a in units:
		if a.side>0 or a.hp<=0:continue
		if cam.position.distance_to(pos(a))>(24 if index==3 else [13,17,21][hero]) or not clear_path(cam.position,pos(a)):continue
		reached+=1
		if hero==2:
			origin=pos(a)+Vector3.UP*15
			a.stun=1.65 if a.kind<2 else 0.
		elif hero==0 and a.kind<2:
			a.node.position.z=max(-40,a.node.position.z-2.2)
			a.stun=.62
		beam(origin,pos(a),GOLD if hero!=1 else BLUE,.115)
		if hero==1:origin=pos(a)
		damage(a,[290,0,320][hero] if index==3 else [115,90,82][hero],true)
	if index==3:charge=0
	if not reached:message("NO ENEMIES IN RANGE")

func fire():
	cooldown[3]=kit[5]*(.59 if boost>0 else 1.)
	recoil=1.
	muzzle.light_energy=.58
	sfx([170,270,95][hero])
	if boost<=0:
		ammo-=1
		if ammo<=0:reload()
	var dir=-cam.global_basis.z
	var o=cam.position
	var length=65.
	var victim=null
	var critical=false
	for b in cover:
		var collision=AABB(b-Vector3(1.33,1,1.85),Vector3(2.66,2.04,3.7)).intersects_segment(o,o+dir*length)
		if collision!=null:length=o.distance_to(collision)
	for a in units:
		if a.side>0 or a.hp<=0:continue
		var distance=(pos(a)-o).dot(dir)
		if distance<0 or distance>=length:continue
		var rel=o+dir*distance-a.node.position
		if Vector2(rel.x,rel.z).length()>(1.65 if a.kind>=2 else .53*a.y):continue
		if rel.y<0 or rel.y>(6.2 if a.kind>=2 else a.y*2):continue
		victim=a
		length=distance
		critical=a.kind<2 and rel.y>a.y*1.35
	beam(gun.to_global(Vector3(0,0,-.74)),o+dir*length,GOLD,.009)
	if victim:damage(victim,kit[4]*(1.65 if critical else 1.)*(1.4 if boost>0 else 1.),true,critical)

func update_player(dt):
	if dead>0:
		dead=max(0,dead-dt)
		if dead<=0:
			hp=maximum
			cam.position=Vector3(0,1.55,29)
			cam.rotation=Vector3.ZERO
			shield=3.
			ammo=kit[3]
			vy=0.
			dash=0.
		return
	var dir=direction()
	var movement=dir*dt*(8 if hero==1 else 6.5)
	if dash>0:
		movement+=dash_dir*30*min(dt,dash)
		dash=max(0,dash-dt)
	if free_at(cam.position+Vector3.RIGHT*movement.x):cam.position.x+=movement.x
	if free_at(cam.position+Vector3.BACK*movement.z):cam.position.z+=movement.z
	vy-=18*dt
	cam.position.y=max(1.55,cam.position.y+vy*dt)
	if cam.position.y<=1.55:vy=0
	hp=min(maximum,hp+dt*(26 if cam.position.z>25 else 6 if hurt<-4 else 0))
	player.hp=hp
	if reload_time>0:
		reload_time=max(0,reload_time-dt)
		if reload_time<=0:ammo=kit[3]
	zoom=lerpf(zoom,1. if Input.is_mouse_button_pressed(2) and reload_time<=0 else 0.,1-exp(-16*dt))
	walk+=dt*dir.length()*10
	recoil*=exp(-dt*17)
	muzzle.light_energy=.45*recoil*recoil
	cam.fov=lerpf(cam.fov,70.-22*zoom+dash*45,1-exp(-19*dt))
	var tilt=sin(reload_time/1.28*PI)
	gun.position=.28*Vector3(.241-.153*zoom+.007*sin(walk),-.226+.098*zoom+.005*cos(walk*2)+.003*sin(elapsed*3)-.19*tilt,-.49+.049*recoil)
	gun.rotation=Vector3(.073*recoil,.092,.62*tilt-.04*dir.x)
	if Input.is_mouse_button_pressed(1) and reload_time<=0 and cooldown[3]<=0:fire()

func brains(dt):
	var all=units.duplicate()
	if dead<=0:all.append(player)
	for a in units.duplicate():
		if a.hp<=0:
			if a.kind==1 and elapsed<a.back:continue
			if a.kind==1:spawn(-1,1,1,-32)
			units.erase(a)
			a.node.queue_free()
			continue
		a.stun-=dt
		if a.stun>0:continue
		var nearest=99.
		var victim=null
		for b in all:
			if b.side==a.side or b.hp<=0:continue
			var d=pos(a).distance_to(pos(b))
			if d<nearest and d<23 and clear_path(pos(a),pos(b)):
				nearest=d
				victim=b
		if a.kind<2:
			var moving=nearest>(13 if a.kind else 10)
			if moving:
				a.node.position.z=clamp(a.node.position.z-a.side*dt*(3.45 if a.kind else 3.1),-41.,41.)
				a.phase+=dt*10
			if a.side>0:
				var avoid=1.-smoothstep(1.,5.,abs(cam.position.z-a.node.position.z))
				var lane=a.lane
				if abs(lane-cam.position.x)<2.65:
					lane=lerpf(lane,clamp(cam.position.x+(1 if lane>=cam.position.x else -1)*(1.96 if abs(lane)<2 else 3.17),-3.18,3.18),avoid)
				a.node.position.x=move_toward(a.node.position.x,lane,dt*4.25)
			if a.kind:a.node.position.x=1.04+sin(elapsed*1.37)*1.78
			var angle=PI if a.side==1 else 0.
			if victim:
				var offset=pos(victim)-pos(a)
				angle=atan2(offset.x,offset.z)
			a.node.rotation.y=lerp_angle(a.node.rotation.y,angle,1-exp(-12*dt))
			for j in 2:
				a.legs[j].rotation.x=lerpf(a.legs[j].rotation.x,.57*sin(a.phase+PI*j) if moving else 0.,1-exp(-21*dt))
			if a.side>0:
				var nearby=cam.position.distance_to(pos(a))
				var fade=smoothstep(1.37,2.1,nearby)
				a.node.visible=fade>.26
				
		a.cd-=dt*(1+min(1.5,elapsed/135.) if a.side<0 else 1.)
		if victim and nearest<[12,17,15,14][a.kind] and a.cd<=0:
			a.cd=[1.22,.47,.72,.95][a.kind]+randf()*.12
			var end=pos(victim)
			if victim.node==cam:end+=Vector3.UP*(-.37)+cam.global_basis.x*.28
			beam(pos(a),end,BLUE if a.side>0 else RED,.036)
			damage(victim,[17,16,24,21][a.kind])
			if mode!="play":return

func _process(dt):
	ticks+=1
	dt=min(dt,.06)
	if mode=="play":
		elapsed+=dt
		if elapsed>=wave*10:send_wave()
		for i in 4:cooldown[i]=max(0.,cooldown[i]-dt)
		shield=max(0.,shield-dt)
		boost=max(0.,boost-dt)
		hurt-=dt
		notice-=dt
		hit-=dt
		update_player(dt)
		if mode=="play":brains(dt)
	if mode=="over":
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		mode="select"
		reset()
	if mode=="select":preview()
	hud.queue_redraw()
	if test:run_test()

var font=SystemFont.new()
var heading=SystemFont.new()

func label(t,x,y,size,color=CREAM,width=0,title=false):
	var f=heading if title else font
	var align=HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT
	hud.draw_string(f,Vector2(x+1,y+2),str(t),align,width if width else -1,size,Color(0,0,0,.4))
	hud.draw_string(f,Vector2(x,y),str(t),align,width if width else -1,size,color)

func rect(x,y,w,h,c):hud.draw_rect(Rect2(x,y,w,h),c)

func draw_hud():
	if mode!="play":
		for i in 180:
			rect(i*5,0,5,720,Color(.044,.045,.099,.96*(1.-smoothstep(.38,.94,i/180.))))
		label("◆    T H E   B E L L   W A R      /      S O L O",70,106,14,GOLD)
		label("VESPER",62,202,99,CREAM,0,true)
		if mode=="select":
			label(result if result else "Escort your sentinels through Lantern Row.",70,242,17)
			label("Break the red spire, then silence the enemy heart.",70,267,16)
			for i in 3:
				var x=68+137*i
				var hover=Rect2(x,311,128,45).has_point(hud.get_local_mouse_position())
				rect(x,311,128,45,CREAM if i==hero else Color("524050") if hover else INK)
				label(str(i+1)+"   "+HEROES[i][0],x,340,15,INK if i==hero else CREAM,128)
			label(kit[1]+"    /    "+str(kit[2])+" HP",69,392,17,GOLD)
			hud.draw_multiline_string(font,Vector2(70,419),kit[9],HORIZONTAL_ALIGNMENT_LEFT,412,15,-1,CREAM)
			label("Q  "+kit[6]+"       E  "+kit[7]+"       F  "+kit[8],70,474,14,BLUE)
		else:
			label("PAUSED    /    "+kit[0],70,270,24,GOLD)
			label("M    Return to hero selection and end this run",70,339,16)
			label("Advance within 18 m of the objective.",70,403,17)
			label("Bring friendly sentinels to weaken its armor.",70,430,17)
		rect(68,494,397,62,BLUE.lightened(.3) if Rect2(68,494,397,62).has_point(hud.get_local_mouse_position()) else BLUE)
		label("ENTER THE ROW" if mode=="select" else "RESUME",91,533,18,INK)
		label("→",402,534,25,INK)
		label("WASD   Move     SPACE   Jump     SHIFT   Dash     R   Reload",70,595,14)
		label("LMB   Fire     RMB   Focus     ESC   Pause     F11   Fullscreen",70,622,14)
		return
	if hurt>0 or shield>0:
		for i in 28:
			var c=RED if hurt>0 else BLUE
			c.a=.15*(1-i/28.)*(hurt/.27 if hurt>0 else .45)
			hud.draw_rect(Rect2(i*3,i*3,1280-i*6,720-i*6),c,false,3)
	var taken=[]
	for kind in [1,2,3,0]:
		for a in units:
			if a.kind!=kind or a.hp<=0 or a.side>0:continue
			var d=cam.position.distance_to(pos(a))
			if kind>=2 and target(-1)!=a:continue
			if kind<2 and (d>26 or not clear_path(cam.position,pos(a))):continue
			var top=a.node.position+Vector3.UP*(6.9 if kind>=2 else a.y*(2.88 if kind==1 else 2.)+.28)
			if cam.is_position_behind(top):continue
			var p=cam.unproject_position(top)
			if p.y<90:p.y=90
			var width=103 if kind else 52
			var area=Rect2(p.x-width/2-3,p.y-22,width+6,32)
			if kind>=2:
				p.y-=36
				area.position.y-=36
			if taken.any(func(r):return area.intersects(r)):continue
			taken.append(area)
			rect(p.x-width/2-2,p.y-2,width+4,9,INK)
			rect(p.x-width/2,p.y,width*a.hp/a.max,5,RED)
			if kind:label("HEX" if kind==1 else ("SPIRE" if kind==2 else "HEART")+" · %d m"%roundi(d),p.x-70,p.y-7,14,CREAM,140)
	for a in numbers.duplicate():
		var age=elapsed-a[2]
		if age>.57:numbers.erase(a)
		elif not cam.is_position_behind(a[0]):
			var q=cam.unproject_position(a[0])
			label(a[1],q.x+18+age*40,q.y-age*117,22 if a[3] else 16,GOLD if a[3] else CREAM)
	for j in 4:
		var axis=Vector2.RIGHT.rotated(j*PI/2+(PI/4 if hit>0 else 0))
		hud.draw_line(Vector2(640,360)+axis*5,Vector2(640,360)+axis*16,INK,5,true)
		hud.draw_line(Vector2(640,360)+axis*6,Vector2(640,360)+axis*14,RED if hit>0 else Color.WHITE,2.5,true)
	rect(417,16,446,52,INK)
	for side in [1,-1]:
		var a=target(side)
		if a:
			var x=430 if side==1 else 698
			var col=BLUE if side==1 else RED
			label(("SPIRE   " if a.kind==2 else "HEART   ")+str(ceili(a.hp)),x,46,16,col,152)
			rect(x,55,152*a.hp/a.max,3,col)
	label("%d:%02d"%[int(elapsed/60),int(elapsed)%60],591,50,21,CREAM,98)
	if notice>0:label(tip,340,131,17,GOLD,600)
	if reload_time>0:label("RELOADING",540,425,14,CREAM,200)
	if shield>0 or boost>0:label("WARD  %.1f"%shield if shield>0 else "OVERDRIVE  %.1f"%boost,490,597,16,BLUE,300)
	rect(34,610,262,80,INK)
	label(kit[0]+"   /   RANK "+str(rank),49,646,16)
	label(ceili(hp),197,649,28,BLUE,90)
	rect(49,663,231,11,Color("524359"))
	rect(49,663,231*hp/maximum,11,BLUE)
	for i in 4:
		var x=404+119*i
		var amount=[1.-cooldown[0]/2.8,1.-cooldown[1]/7,1.-cooldown[2]/12,charge/100][i]
		rect(x,614,112,76,INK)
		rect(x,614,112*amount,3,GOLD if i==3 else BLUE)
		var key=["SHIFT","Q","E","F"][i]
		if amount<1:key="F  %d%%"%charge if i==3 else "%.1f"%cooldown[i]
		label(key,x,649,19,GOLD if i==3 else BLUE,112)
		label(kit[i+5] if i else "Dash",x,676,14,CREAM,112)
	rect(1050,610,196,80,INK)
	label(kit[1],1050,637,15,GOLD,196)
	label("%02d   /   %02d"%[ammo,kit[3]],1050,672,25,CREAM,196)
	if dead>0:
		rect(0,0,1280,720,Color("120f2290"))
		label("RETURNING IN  %d"%ceili(dead),340,370,32,CREAM,600)

func run_test():
	if ticks in [4,12,80,81,120,125,129]:
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../work/g%d.jpg"%ticks),.96)
	if ticks==5:
		play()
		for a in units:
			if not a.kind and a.side>0:a.node.rotation.y=PI
	if ticks>12 and ticks<80:cam.position.z-=.143
	if ticks==79:fire()
	if ticks==91:
		for key in [KEY_SHIFT,KEY_SPACE,KEY_E,KEY_R]:
			var e=InputEventKey.new()
			e.physical_keycode=key
			e.keycode=key
			e.pressed=true
			_input(e)
		print("Dash ",dash," shield ",shield," jump ",vy," reload ",reload_time)
	if ticks==118:
		pause()
		play()
	if ticks==90:power(1)
	if ticks==121:
		mode="select"
		hero=1
		kit=HEROES[hero]
		reset()
	if ticks==125:
		hero=2
		kit=HEROES[hero]
	if ticks==130:get_tree().quit()



var showcase
var shown=-1

func detail(root,where,dimensions,color,angle=0.,shape=0,glow=false):
	var piece=MeshInstance3D.new()
	if shape==1:
		piece.mesh=CylinderMesh.new()
		piece.mesh.top_radius=.34
		piece.mesh.height=1.
		piece.mesh.radial_segments=12
	elif shape==2:
		piece.mesh=SphereMesh.new()
		piece.mesh.radial_segments=16
		piece.mesh.rings=8
	else:piece.mesh=BoxMesh.new()
	var m=StandardMaterial3D.new()
	m.albedo_color=color
	m.roughness=.38
	if glow:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	piece.material_override=m
	root.add_child(piece)
	piece.position=where
	piece.rotation.z=angle
	piece.scale=dimensions
	return piece

func regalia(node,style):
	var c=[BLUE,Color("d4a3ff"),GOLD,RED][style]
	var bronze=Color("c08752")
	var black=Color("271e35")
	var coat=[Color("155865"),Color("513175"),Color("853d36"),Color("640f38")][style]
	var crest=Node3D.new()
	node.add_child(crest)
	for k in [-1,1]:
		var arm=detail(crest,Vector3(k*.475,1.22,0),Vector3(.58,.46,.63),coat,-k*.18,1)
		detail(arm,Vector3(0,-.41,0),Vector3(1,.15,1),bronze,0,1)
		detail(crest,Vector3(k*.49,1.31,.284),Vector3(.135,.135,.05),c,PI/4,0,true)
		if style==0:
			detail(crest,Vector3(k*.44,1,.41),Vector3(.46,.43,.65),black,0,2)
			for j in 3:
				detail(crest,Vector3(k*.44,1,.36+j*.14),Vector3(.45,.044,.45),bronze,0,1).rotation.x=PI/2
		elif style==1:
			for j in 3:
				detail(crest,Vector3(k*(.43+.09*j),1.71-.14*j,-.23),Vector3(.12,1.18,.18),coat,-k*(.42+.2*j),1)
				detail(crest,Vector3(k*(.43+.09*j),1.71-.14*j,-.12),Vector3(.033,1.18,.036),c,-k*(.42+.2*j),0,true)
		elif style==3:
			detail(crest,Vector3(k*.67,1.45,-.08),Vector3(.42,1.1,.42),black,-k*.63,1)
			detail(crest,Vector3(k*.74,1.55,.14),Vector3(.064,1.16,.065),RED,-k*.63,0,true)
			detail(crest,Vector3(k*.42,.95,.77),Vector3(.24,.89,.24),black,0,1).rotation.x=PI/2
	if style==2 or style==3:
		var halo=MeshInstance3D.new()
		halo.mesh=TorusMesh.new()
		halo.mesh.outer_radius=.83
		halo.mesh.inner_radius=.796
		halo.mesh.rings=40
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=c
		halo.material_override=m
		crest.add_child(halo)
		halo.position=Vector3(0,1.65,-.42)
		halo.rotation.x=PI/2
		for j in range(-3,4):
			var t=j*.36
			detail(crest,Vector3(.89*sin(t),1.65+.89*cos(t),-.42),Vector3(.09,.4 if j%2==0 else .19,.11),bronze,-t,1)
	if style<3:
		detail(crest,Vector3(0,1.61,.12),Vector3(.64,.6,.51),black,0,2)
		detail(crest,Vector3(0,1.55,.389),Vector3(.42,.055,.04),c,0,0,true)
		detail(crest,Vector3(0,1.79,0),Vector3([1.13,.73,1.35][style],.106,1.14),bronze,0,1)
		detail(crest,Vector3(0,1.93,0),Vector3(.63,.39,.63),coat,0,1)
		detail(crest,Vector3(0,1.93,.27),Vector3(.15,.15,.07),c,PI/4,0,true)
		detail(crest,Vector3(0,1.03,.31),Vector3(.33,.33,.06),bronze,PI/4)
		detail(crest,Vector3(0,1.03,.36),Vector3(.21,.21,.045),c,PI/4,0,true)
		var weapon=art.model("display%d"%style,crest)
		weapon.position=Vector3(.42,.97,.55)
		weapon.rotation=Vector3(.18,2.25,.04)
		weapon.scale=Vector3.ONE*1.52
	return crest

func preview():
	if shown!=hero:
		if showcase:showcase.queue_free()
		shown=hero
		showcase=art.model("unit1_0",self)
		for k in [-1,1]:
			var leg=art.model("leg1",showcase)
			leg.position=Vector3(.21*k,.68,.082*k)
			leg.rotation.z=k*.12
		regalia(showcase,hero)
		showcase.scale=Vector3.ONE*1.31
		showcase.position=Vector3(-.84,0,11.38)
		for a in units:
			if a.side==1 and not a.kind:a.node.hide()
	showcase.rotation.y=-.58+sin(Time.get_ticks_msec()*.00085)*.12


