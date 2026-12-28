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
var tailor=preload("res://atelier.gd").new()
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
	get_window().title='Vesper — Afterdark 2.0'
	font.font_names=PackedStringArray(['Segoe UI','Arial'])
	font.font_weight=650
	heading.font_names=PackedStringArray(['Georgia'])
	roster=acquire("roster")
	icons=acquire("items")
	game_font.font_names=font.font_names
	art.read_art()
	art.model("street",self)
	setup_lane()
	progress.load("user://records.cfg")
	for side in [-1,1]:
		for z in [-29,-13,0,13,29]:cover.append(Vector3(side*(5 if z else 6),1,z))
	build_collision()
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
		light.light_color=Color("ffb065") if not i else Color("bbcaff")
		light.light_energy=.78 if not i else .41
		light.shadow_enabled=not i
		light.directional_shadow_max_distance=46
		light.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY if i else DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
		light.light_angular_distance=.68
	dusk(env)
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
	for pair in objective_bodies:pair[0].collision_layer=1
	variant=[false,false,false]
	for w in warnings:
		w[0].queue_free()
		w[1].queue_free()
	warnings.clear()
	bell_time=3.
	if ring_node:
		ring_node.queue_free()
		ring_node=null
	blast_timer=4.
	melee=0
	bag.clear()
	fired=0
	connects=0
	total_damage=0
	deaths=0
	money=450
	skills=[false,false,false]
	flags=[0.,0.]
	tokens=0
	shots=0
	melee=0
	recent=""
	banked=0
	banner=0
	click_lock=false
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
	ammo=capacity()
	for side in [-1,1]:
		spawn(side,2,0,23*side)
		spawn(side,3,0,38*side)
	send_wave()
	spawn(-1,1,1,-14)
	if gun:gun.queue_free()
	gun=tailor.weapon(cam,hero)
	gun.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gun.scale=Vector3.ONE*.28
	gun.hide()
	for part in gun.get_children():part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.position=Vector3(-1.85,1.48,14.6)
	cam.rotation=Vector3(.1,.18,0)
	cam.fov=70

func spawn(side,kind,x,z):
	var group=tailor.soldier(self,side,kind==1) if kind<2 else []
	var node=tailor.heart(self,side) if kind==3 else (art.model("unit%d_%d"%[side,kind],self) if kind==2 else group[0])
	node.position=Vector3(x,0,z)
	var life=[175,590,4550,6100][kind]
	if side<0:life=roundi(life*[.76,1.,1.18][level_setting])
	var a={"node":node,"side":side,"kind":kind,"hp":life,"max":life,"y":[1.,1.4,2.4,2.4][kind],"legs":[],"cd":randf()*.3,"stun":0.,"phase":randf()*6,"back":0.}
	if kind<2:
		a.legs=group[2]
		a.body=group[1]
		if kind:node.scale=Vector3.ONE*1.35
		node.rotation.y=PI if side>0 else 0.
		a.lane=x
		a.role=(wave%4) if not kind and side<0 and (x==-1.2 or wave%4==3) else 0
		if a.role==1:
			a.hp*=1.75
			a.max=a.hp
			detail(node,Vector3(-.25,1.05,.48),Vector3(.51,1.06,.104),Color("352548"),-.15)
			detail(node,Vector3(-.25,1.05,.55),Vector3(.31,.31,.06),GOLD,PI/4,0,true)
		if a.role==2:
			detail(node,Vector3(0,1.64,0),Vector3(.69,.06,.65),Color("341734"),0,1)
			detail(node,Vector3(0,1.228,.81),Vector3(.074,.077,.69),GOLD)
		if a.role==3:
			for k in [-1,1]:detail(node,Vector3(.29*k,1.4,0),Vector3(.052,.51,.054),RED,-k*.68,1,true)
	units.append(a)
	return a

func send_wave():
	for side in [-1,1]:
		for x in [-2.9,-1.2,2.9]:spawn(side,0,x,side*(36 if wave else 8+abs(x)))
	if wave>=[12,9,6][level_setting]:
		var heavy=spawn(-1,0,1.35,-35)
		heavy.hp=500
		heavy.max=500
		heavy.node.scale=Vector3.ONE*1.5
		heavy.y=1.5
	wave+=1

func play():
	if mode=="select":
		reset()
		cooldown[3]=0.
		cam.position=Vector3(0,1.55,16)
		warp_camera()
		cam.rotation=Vector3.ZERO
		for a in units:
			if not a.kind and a.side>0:a.node.rotation.y=PI
	mode="play"
	gun.show()
	if not test:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func pause():
	stop_shooting()
	mode="pause"
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and not test:pause()

func _input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed:
			trigger=false
			click_lock=false
		elif mode=="play" and dead<=0:
			click_lock=false
			trigger=true
			pending_shot=.15
			return
	if mode=="summary":
		var click=e is InputEventMouseButton and e.pressed and e.button_index==1
		var key=e is InputEventKey and e.pressed and not e.echo
		if (click and Rect2(574,561,282,61).has_point(e.position)) or (key and e.keycode==KEY_ENTER):
			mode="select"
			result=""
			play()
			click_lock=true
		elif (click and Rect2(867,561,266,61).has_point(e.position)) or (key and e.keycode==KEY_ESCAPE):
			mode="select"
			reset()
		return
	if mode=="market":
		shop_input(e)
		return
	if mode=="play" and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_B:
		mode="market"
		stop_shooting()
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		recent="Choose an item to buy it."
		return
	if e is InputEventKey and e.physical_keycode==KEY_CTRL and not e.echo and mode=="play":
		trigger=e.pressed
		if e.pressed:pending_shot=.15
		return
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
				jump_buffer=.13
			KEY_V:punch()
			KEY_SHIFT:
				if cooldown[0]<=0:
					dash=.18
					dash_dir=direction()
					if dash_dir.length()<.1:dash_dir=Vector3.FORWARD.rotated(Vector3.UP,cam.rotation.y)
					cooldown[0]=1.74 if 6 in bag else 2.8
					sfx(240,.23)
			KEY_R:reload()
			KEY_Q:power(1)
			KEY_E:power(2)
			KEY_F:power(3)
	if e is InputEventMouseButton and e.pressed and mode!="play" and e.button_index==1:
		if mode=="select":
			for j in 3:
				if Rect2(52+136*j,523,126,29).has_point(e.position):level_setting=j
			for i in 3:
				if Rect2(519+246*i,64,233,557).has_point(e.position):
					hero=i
					kit=HEROES[i]
		if (Rect2(52,559,400,62) if mode=="select" else Rect2(68,494,397,62)).has_point(e.position):
			play()
			click_lock=true
	if mode=="play" and e is InputEventMouseMotion and dead<=0:
		var k=.00166*(1-.42*zoom)
		sway=(sway+e.screen_relative*.00018).limit_length(.014)
		cam.rotation.y-=e.screen_relative.x*k
		cam.rotation.x=clamp(cam.rotation.x-e.screen_relative.y*k,-1.4,1.4)

func direction():
	return Vector3(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),0,int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,cam.rotation.y)

func clear_path(a,b):
	for o in cover:
		if AABB(o-Vector3(1.33,1,1.85),Vector3(2.66,2.04,3.7)).intersects_segment(a,b)!=null:return false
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
	if test or practice:return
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
	audio.volume_db=-17 if freq in [64,78] else -4
	audio.finished.connect(audio.queue_free)
	audio.play()

func beam(start,finish,color,r=.012):
	if practice or start.distance_to(finish)<.01:return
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
	if reload_time<=0 and ammo<capacity():
		reload_time=1.28
		sfx(330,.22)

func damage(a,d,own=false,crit=false):
	if a.hp<=0 or mode!="play":return
	if a.node==cam:
		if dead>0:return
		hurt=.27
		hp=max(0,hp-d*[.66,1.,1.38][level_setting]*(.19 if shield>0 else 1.))
		player.hp=hp
		if hp<=0:
			stop_shooting()
			dead=4.
			deaths+=1
			sfx(82,.6)
		return
	if a.kind>=2:
		if target(a.side)!=a:
			if own:message("BREAK THE SPIRE FIRST")
			return
		if own:
			if pos(a).distance_to(cam.position)>18:
				d*=.23
			var assisted=false
			for b in units:
				if b.side==1 and b.kind==0 and b.hp>0 and pos(b).distance_to(pos(a))<19:assisted=true
			if not assisted:
				d*=.16
				message("ARMOR ACTIVE   /   ESCORT A SENTINEL")
		else:d*=1.8
	if own:
		d*=1+.085*(rank-1)
		if crit and 3 in bag:d*=2.45/1.65
		hit=.13
		if boost<=0:charge=min(100.,charge+d*(.098 if 11 in bag else .065))
		numbers.append([pos(a)+Vector3(.45,.5,0),roundi(d),elapsed,crit])
	if own:total_damage+=roundi(min(a.hp,d))
	a.hp=max(0,a.hp-d)
	if a.hp>0:return
	a.node.hide()
	if a.kind>=2:
		for pair in objective_bodies:
			if pair[1]==a.side and pair[2]==a.kind:pair[0].collision_layer=0
	if not test:
		for i in 9:
			var dir=Vector3(randf_range(-1,1),randf_range(-.5,1.4),randf_range(-1,1))
			beam(pos(a)+dir*.25,pos(a)+dir*.88,GOLD,.065)
	if a.side<0:
		if own:kills+=1
		banked=[86,280,560,780][a.kind] if own else [43,140,350,460][a.kind]
		money+=banked
		banner=1.35
		points+=3 if a.kind else 1
		if points>=4 and rank<8:
			rank+=1
			points-=4
			tokens=min(3,tokens+1) if rank<=4 else tokens
			maximum+=25
			if dead<=0:hp=min(maximum,hp+70)
			message("RANK %d   /   B   OPEN THE EXCHANGE"%rank)
		sfx(940,.24)
	if a.kind==1:a.back=elapsed+7
	if a.kind==2:message("HEART EXPOSED    /    JUMP THE BELL PULSE" if a.side<0 else "DEFEND YOUR HEART")
	if a.kind==3:
		win_state=a.side<0
		old_best=progress.get_value(kit[0]+str(level_setting),"best",0)
		archive(win_state)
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
		cooldown[2]=9. if 9 in bag else 12.
		shield=[7. if skills[1] else 5.,1.5,2.][hero]
		if variant[1]:cooldown[0]=0.
		var heal=[35,35,245 if skills[1] else 155][hero]
		for a in units:
			if a.hp<=0 or a.kind>=2 or pos(a).distance_to(cam.position)>15:continue
			if hero==2 and a.side>0:
				a.hp=min(a.max,a.hp+(195 if skills[1] else 105))
				beam(cam.position-Vector3.UP*.3,pos(a),BLUE,.09)
			if hero==1 and a.side<0 and clear_path(cam.position,pos(a)):
				damage(a,80 if skills[1] else 35,true)
				heal+=73 if skills[1] else 28
				beam(cam.position-Vector3.UP*.3,pos(a),BLUE,.09)
		hp=min(maximum,hp+heal)
		return
	if index==3:
		charge=0
		if hero==1:
			boost=11 if skills[2] else 7
			if variant[2]:charge=32
			return
	else:cooldown[1]=5.25 if 9 in bag else 7
	var origin=gun.to_global(Vector3(0,0,-.7))-cam.basis.z*.85
	var reached=0
	for a in units:
		if a.side>0 or a.hp<=0:continue
		if a.kind>=2 and (target(-1)!=a or cam.position.distance_to(pos(a))>18):continue
		if cam.position.distance_to(pos(a))>(24 if index==3 else [13,17,21][hero]+(6 if variant[0] else 0)) or not clear_path(cam.position,pos(a)):continue
		reached+=1
		if hero==2:
			origin=pos(a)+Vector3.UP*15
			a.stun=(2.65 if skills[0] else 1.65) if a.kind<2 else 0.
		elif hero==0 and a.kind<2:
			surge(a)
			a.stun=.62
		if hero==1:shock(origin,pos(a),COLORS[1])
		elif hero==2:
			beam(origin,pos(a),GOLD,.136)
			pulse(a.node.position+Vector3.UP*.1,1.93,GOLD)
		else:beam(origin,pos(a),GOLD,.055)
		if hero==1:origin=pos(a)
		var force=([290,0,320][hero]+([150,0,175][hero] if skills[2] else 0)) if index==3 else ([115,90,82][hero]+([65,55,0][hero] if skills[0] else 0))
		damage(a,force*(1.4 if 8 in bag else 1.),true)
	if index==3:charge=100 if not reached else (32 if variant[2] else 0)
	if not reached:
		message("NO ENEMIES IN RANGE")
		if index==1:cooldown[1]=0.
	elif hero==0:
		for i in 3:pulse(cam.position-Vector3.UP*(1.4-i*.19),24. if index==3 else 13.,GOLD if i==1 else COLORS[0],.37+i*.07)

func fire():
	fired+=1
	cooldown[3]=kit[5]/(1.28 if 1 in bag else 1.)*(.59 if boost>0 else 1.)
	recoil=1.
	muzzle.light_energy=.085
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
		var h=[1.78,2.77,6.1,6.6][a.kind]
		var w=[.375,.54,1.62,1.83][a.kind]
		if not a.kind and a.y>1.3:
			h*=1.5
			w*=1.5
		var b=AABB(a.node.position-Vector3(w,0,w),Vector3(w*2,h,w*2))
		var contact=b.intersects_segment(o,o+dir*length)
		if contact==null:continue
		length=o.distance_to(contact)
		victim=a
		critical=a.kind<2 and contact.y-a.node.position.y>h*.775
	var muzzle_pos=gun.to_global(Vector3(0,0,-.91 if hero==2 else -.71))
	if zoom<.8 or hero!=2:
		beam(muzzle_pos,o+dir*length,COLORS[hero],.0045)
		for j in 4:
			beam(muzzle_pos,muzzle_pos+dir*.091+Vector3(randf_range(-.023,.023),randf_range(-.023,.023),0),GOLD,.009)
	else:
		beam(o+dir*.6-Vector3.UP*.1,o+dir*length,GOLD,.003)
	if victim:
		var old=victim.hp
		damage(victim,kit[4]*(1.23 if 0 in bag else 1.)*(1.65 if critical else 1.)*(1.4 if boost>0 else 1.),true,critical)
		if old>victim.hp:
			if not practice:
				var point=o+dir*length
				var flash=COLORS[hero] if not critical else GOLD
				for j in 6:
					var v=Vector3(randf_range(-1.,1.),randf_range(-1.,1.),randf_range(-1.,1.)).normalized()
					beam(point+v*.035,point+v*randf_range(.1,.32),flash,.023)
				sfx(1240 if critical else 867,.048)
			connects+=1
			if 5 in bag:hp=min(maximum,hp+(old-victim.hp)*.11)
			shots+=1
			if 10 in bag and shots%5==0:
				for other in units:
					if other.side<0 and other!=victim and other.hp>0 and pos(other).distance_to(pos(victim))<11:
						beam(pos(victim),pos(other),COLORS[1],.11)
						damage(other,55,true)
						break

func update_player(dt):
	if dead>0:
		dead=max(0,dead-dt)
		if dead<=0:
			hp=maximum
			cam.position=Vector3(0,1.55,29)
			warp_camera()
			cam.rotation=Vector3.ZERO
			shield=3.
			ammo=capacity()
			vy=0.
			dash=0.
		return
	var dir=direction()
	if is_processing():track_camera(dt)
	if 7 in bag:hp=min(maximum,hp+dt*7)
	hp=min(maximum,hp+dt*(26 if cam.position.z>25 else 6 if hurt<-4 else 0))
	player.hp=hp
	if reload_time>0:
		reload_time=max(0,reload_time-dt)
		if reload_time<=0:ammo=capacity()
	zoom=lerpf(zoom,1. if Input.is_mouse_button_pressed(2) and reload_time<=0 else 0.,1-exp(-16*dt))
	var bob=visual_step*(1.-zoom*.84)
	recoil*=exp(-dt*17)
	muzzle.light_energy=.085*recoil*recoil
	gun.visible=not (hero==2 and zoom>.8)
	cam.fov=lerpf(cam.fov,70.-(40. if hero==2 else 22.)*zoom+dash*45,1-exp(-19*dt))
	var tilt=sin(reload_time/1.28*PI)
	var strike=sin(clamp((1.1-melee)*4.,0.,1.)*PI)
	gun.position=.28*Vector3(.241-.153*zoom+.006*sin(walk)*bob+sway.x,-.226+.098*zoom+.004*cos(walk*2)*bob+sway.y-.26*landing+.003*sin(elapsed*3)-.19*tilt,-.49+.049*recoil-.173*strike)
	gun.rotation=Vector3(.073*recoil,.092,.62*tilt-.04*dir.x+.27*strike)
	attempt_shot(dt)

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
			var moving=nearest>(13 if a.kind else [10,7,17,4][a.role])
			if moving:
				a.node.position.z=clamp(a.node.position.z-a.side*dt*(3.45 if a.kind else [3.1,2.95,3.2,5.6][a.role]),-41.,41.)
				a.phase+=dt*10
			if a.side>0:
				var avoid=1.-smoothstep(1.,5.,abs(cam.position.z-a.node.position.z))
				var lane=a.lane
				if abs(lane-cam.position.x)<2.65:
					lane=lerpf(lane,clamp(cam.position.x+(1 if lane>=cam.position.x else -1)*(1.96 if abs(lane)<2 else 3.17),-3.18,3.18),avoid)
				a.node.position.x=move_toward(a.node.position.x,lane,dt*4.25)
			a.body.position.y=.028*abs(sin(a.phase)) if moving else .009*sin(elapsed*3+a.phase)
			if a.kind:
				var lane_x=sin(elapsed*1.37)*2.77 if elapsed>a.stun else a.node.position.x
				a.node.position.x=move_toward(a.node.position.x,lane_x,dt*3.5)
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
		if victim and nearest<([12,10,19,6][a.role] if not a.kind else [12,17,15,14][a.kind]) and a.cd<=0:
			a.cd=[1.22,.47,.72,.95][a.kind]+randf()*.12
			var end=pos(victim)
			if victim.node==cam:end+=Vector3.UP*(-.37)+cam.global_basis.x*.28
			beam(a.node.to_global(Vector3(0,1.235,.89)) if a.kind<2 else pos(a),end,BLUE if a.side>0 else RED,.036)
			damage(victim,[17,16,24,21][a.kind] if a.kind else [17,20,23,26][a.role])
			if mode!="play":return

func _process(dt):
	ticks+=1
	dt=min(dt,.06)
	if mode=="play":
		elapsed+=dt
		money+=int(elapsed*3)-int((elapsed-dt)*3)
		banner-=dt
		if elapsed>=wave*10:send_wave()
		for i in 4:cooldown[i]=max(0.,cooldown[i]-dt)
		shield=max(0.,shield-dt)
		boost=max(0.,boost-dt)
		hurt-=dt
		notice-=dt
		hit-=dt
		update_player(dt)
		lane_tick(dt)
		if mode=="play":brains(dt)
	if mode=="over":
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		mode="summary"
	hud.queue_redraw()
	if test and not practice:run_test()

var font=SystemFont.new()
var heading=SystemFont.new()

func label(t,x,y,size,color=CREAM,width=0,title=false):
	var f=heading if title else font
	var align=HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT
	hud.draw_string(f,Vector2(x+1,y+2),str(t),align,width if width else -1,size,Color(0,0,0,.4))
	hud.draw_string(f,Vector2(x,y),str(t),align,width if width else -1,size,color)

func rect(x,y,w,h,c):hud.draw_rect(Rect2(x,y,w,h),c)

func draw_hud():
	if mode=="summary":
		summary_draw()
		return
	if mode=="select":
		roster_draw()
		return
	if mode=="market":
		shop_draw()
		return
	if mode!="play":
		for i in 180:
			rect(i*5,0,5,720,Color(.044,.045,.099,.96*(1.-smoothstep(.38,.94,i/180.))))
		label("◆    T H E   B E L L   W A R      /      S O L O",70,106,14,GOLD)
		label("VESPER",62,202,99,CREAM,0,true)
		if mode=="pause":
			label("PAUSED    /    "+kit[0],70,270,24,GOLD)
			label("M    Return to hero selection and end this run",70,339,16)
			label("B    Buy relics and improve your abilities",70,373,16)
			label("Advance within 18 m of the objective.",70,403,17)
			label("Bring friendly sentinels to weaken its armor.",70,430,17)
		rect(68,494,397,62,BLUE.lightened(.3) if Rect2(68,494,397,62).has_point(hud.get_local_mouse_position()) else BLUE)
		label("ENTER THE ROW" if mode=="select" else "RESUME",91,533,18,INK)
		label("→",402,534,25,INK)
		label("WASD   Move     SPACE   Jump     SHIFT   Dash     R   Reload",70,595,14)
		label("LMB / Ctrl   Fire     RMB   Focus     ESC   Pause     F11   Fullscreen",70,622,14)
		return
	if hero==2 and zoom>.8:
		var sight=Vector2(640,360)
		hud.draw_arc(sight,564,0,TAU,164,Color("080914eb"),520,true)
		hud.draw_arc(sight,305,0,TAU,128,GOLD,2,true)
		for j in 4:
			var dir=Vector2.RIGHT.rotated(j*PI/2)
			hud.draw_line(sight+dir*27,sight+dir*305,INK,2)
			for k in range(1,10):
				var center=sight+dir*30*k
				hud.draw_line(center-dir.orthogonal()*6,center+dir.orthogonal()*6,INK,2)
	lane_ui()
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
			if p.y<168:p.y=168
			var width=103 if kind else 52
			var area=Rect2(p.x-width/2-3,p.y-22,width+6,32)
			if kind>=2 and taken.any(func(r):return area.intersects(r)):
				p.y+=36
				area.position.y+=36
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
	if notice>0:
		var wide=font.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+32
		rect(640-wide/2,104,wide,29,INK)
		label(tip,340,125,16,GOLD,600)
	if reload_time>0:label("RELOADING",540,425,14,CREAM,200)
	if shield>0 or boost>0:label("WARD  %.1f"%shield if shield>0 else "OVERDRIVE  %.1f"%boost,490,597,16,BLUE,300)
	rect(28,608,337,82,INK)
	portrait(hero,Rect2(34,614,68,68),true)
	rect(29,20,196,54,INK)
	label("◆  %d"%money,42,54,20,GOLD)
	label("B   SHOP",147,53,15,BLUE)
	if tokens>0:label("%d SKILL PTS"%tokens,31,96,14,GOLD)
	if banner>0:label("+%d CROWNS"%banked,30,123,15,GOLD)
	for i in bag.size():icon(bag[i],30+43*i,562,38)
	label(kit[0]+"   /   RANK "+str(rank),115,646,16)
	label(ceili(hp),266,649,28,BLUE,90)
	rect(115,663,231,11,Color("524359"))
	rect(115,663,231*hp/maximum,11,BLUE)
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
	label("%02d   /   %02d"%[ammo,capacity()],1050,672,25,CREAM,196)
	if dead>0:
		rect(0,0,1280,720,Color("120f2290"))
		label("RETURNING IN  %d"%ceili(dead),340,370,32,CREAM,600)

func run_test():
	if ticks in [4,12,80,81,104,120,125,129,140,147,166,169,170,208,213]:
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../work/g%d.jpg"%ticks),.96)
	if ticks==5:
		play()
		for a in units:
			if not a.kind and a.side>0:a.node.rotation.y=PI
	if ticks>12 and ticks<80:
		cam.position.z-=.143
		warp_camera()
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
	if ticks==100:
		mode="market"
		stop_shooting()
		money=1530
		tokens=1
	if ticks==108:close_market()
	if ticks==121:
		mode="select"
		hero=1
		kit=HEROES[hero]
		reset()
	if ticks==125:
		hero=2
		kit=HEROES[hero]
	if ticks==130:
		play()
		cam.position=Vector3(0,1.55,-4)
		for a in units:
			if a.kind==1:
				a.node.position=Vector3(0,0,-10)
				a.stun=1.
			elif a.kind==0:a.node.position.z+=a.side*4
	if ticks==142:
		cam.position=Vector3(8.9,4.04,7.)
		cam.rotation=Vector3(-.25,.67,0)
	if ticks==149:
		mode="select"
		hero=1
		kit=HEROES[hero]
		play()
		cam.position=Vector3(0,1.55,-5.7)
		blast_timer=.1
		for a in units:
			if a.side<0 and a.kind==0:a.node.position.z=-10
	if ticks==168:power(1)
	if ticks==173:
		for a in units:
			if a.kind==2 and a.side<0:
				a.hp=0
				a.node.hide()
		cam.position=Vector3(1.,1.55,-27)
		cam.rotation=Vector3(.1,0.,0.)
		bell_time=.01
	if ticks==209:
		win_state=true
		mode="summary"
	if ticks==215:get_tree().quit()




const ITEMS=[
	["Hellfire",400,"+23% bullet damage"],
	["Escapement",520,"+28% fire rate"],
	["Sixth chamber",330,"+50% magazine size"],
	["Hawkeye",650,"Headshots deal 2.45×"],
	["Iron mantle",480,"+110 maximum health"],
	["Blood jade",760,"Heal 11% of gun damage"],
	["Fleetfoot",350,"+20% speed, faster dash"],
	["Green tonic",430,"Regenerate 7 HP / sec"],
	["Grimoire",580,"+40% ability damage"],
	["Borrowed time",620,"−25% Q and E cooldown"],
	["Storm coil",870,"Every 5th hit arcs for 55"],
	["Eclipse",550,"+50% ultimate charge"]]
const ROLES=["VANGUARD","DUELIST","MARKSMAN"]
const COLORS=[Color("69e5d6"),Color("c49aff"),Color("ffbf70")]
const LORE=["Former prizefighter. Now the last warden of the furnace.","A courier who learned to outrun her own ghost.","A disgraced bell keeper hunting the voice beneath the city."]
const MOVES=[
	["Blast enemies back within 13 m.","Gain 81% damage reduction for 5 s.","Detonate a 24 m ring of fire."],
	["Chain lightning through enemies in 17 m.","Drain nearby enemies and gain a ward.","7 s of rapid fire with infinite ammo."],
	["Stun foes in 21 m for 1.65 s.","Heal yourself and nearby sentinels.","Rain solar fire in a 24 m radius."]]
const TALENTS=[["+65 damage","+2 s ward","+150 damage"],["+55 damage","+45 drain","+4 s duration"],["+1 s stun","+90 healing","+175 damage"]]
var money=450
var bag=[]
var skills=[false,false,false]
var tokens=0
var shots=0
var melee=0.
var flags=[0.,0.]
var roster
var icons
var flares=[]
var sound_wait=0.
var banner=0.
var banked=0
var recent=""
var sprint=0.
var mode_before="play"
var game_font=SystemFont.new()
var click_lock=false

func acquire(path):
	var im=Image.load_from_file("res://"+path+".png")
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

func cell(i):
	return Rect2(68+287*(i%4),156+110*floor(i/4.),274,98)

func slot(i):return Rect2(69+i*65,565,56,56)

func close_market():
	stop_shooting()
	mode="play"
	click_lock=Input.is_mouse_button_pressed(1)
	if not test:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func shop_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode==KEY_B or e.keycode==KEY_ESCAPE:close_market()
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		if Rect2(1045,592,154,56).has_point(e.position):close_market()
		for i in 12:
			if not cell(i).has_point(e.position):continue
			if i in bag:recent="Already equipped"
			elif bag.size()>=6:recent="All slots full. Sell an equipped item first."
			elif money<ITEMS[i][1]:recent="Need %d more crowns"%(ITEMS[i][1]-money)
			else:
				money-=ITEMS[i][1]
				bag.append(i)
				if i==4:
					maximum+=110
					if dead<=0:hp+=110
				if i==2:ammo+=int(kit[3]/2)
				recent=ITEMS[i][0]+" equipped"
				sfx(745,.25)
			return
		for i in bag.size():
			if slot(i).has_point(e.position):
				var id=bag[i]
				money+=int(ITEMS[id][1]*.75)
				if id==4:
					maximum-=110
					hp=min(hp,maximum)
				if id==2:ammo=min(ammo,kit[3])
				recent=ITEMS[id][0]+" sold for %d"%int(ITEMS[id][1]*.75)
				bag.remove_at(i)
				sfx(513,.19)
				return
		for i in 3:
			if Rect2(656,533+45*i,357,41).has_point(e.position):
				if not skills[i] and not variant[i] and tokens>0:
					if e.position.x>=850:variant[i]=true
					else:skills[i]=true
					tokens-=1
					sfx(881,.4)
					recent=kit[6+i]+" upgraded"
				elif not skills[i] and not variant[i]:recent="Gain a rank to earn a skill point"

func capacity():return int(kit[3]*1.5) if 2 in bag else kit[3]

func icon(i,x,y,n):
	hud.draw_texture_rect_region(icons,Rect2(x,y,n,n),Rect2((i%4)*362,[0,351,696][int(i/4)],362,[350,343,374][int(i/4)]))

func portrait(i,dest,face=false):
	var src=Rect2(i*512+48,50,415,415) if face else Rect2(i*512+1,0,510,1024)
	hud.draw_texture_rect_region(roster,dest,src)

func outline(r,c,b=1.):hud.draw_rect(r,c,false,b)

func shop_draw():
	var mouse=hud.get_local_mouse_position()
	rect(0,0,1280,720,Color("070b15f7"))
	label("The Night Exchange",66,80,48,CREAM,0,true)
	label("EQUIP UP TO SIX RELICS     /     MATCH PAUSED",71,112,14,GOLD)
	label("%d   CROWNS"%money,958,74,25,GOLD,240)
	label("RANK %d     •     %d SKILL PTS"%[rank,tokens],955,107,14,BLUE,244)
	for i in 12:
		var r=cell(i)
		var c=[GOLD,BLUE,COLORS[1]][int(i/4)]
		var x=r.position.x
		var y=r.position.y
		var over=r.has_point(mouse)
		hud.draw_rect(r,Color("282534") if over else Color("101422"))
		outline(r,c if over or i in bag else Color("353142"),2 if over else 1)
		icon(i,x+9,y+15,66)
		label(ITEMS[i][0],x+84,y+30,17,c)
		label(ITEMS[i][2],x+84,y+54,13,CREAM)
		label("EQUIPPED" if i in bag else "◆  %d"%ITEMS[i][1],x+84,y+80,14,BLUE if i in bag else GOLD if money>=ITEMS[i][1] else Color("ca8793"))
	label("LOADOUT    /    CLICK TO SELL AT 75%",69,540,14,GOLD)
	for i in 6:
		var r=slot(i)
		outline(r,RED if r.has_point(mouse) else Color("585467"))
		if i<bag.size():icon(bag[i],r.position.x+2,r.position.y+2,52)
	label(recent,69,658,16,BLUE)
	label("MASTERY    /    CHOOSE ONE PER ROW FOR 1 POINT",497,516,14,GOLD)
	for i in 3:
		var r=Rect2(496,533+45*i,517,41)
		hud.draw_rect(r,Color("3b3045") if r.has_point(mouse) else Color("181929"))
		label(["Q","E","F"][i]+"   "+kit[6+i],510,559+45*i,15,CREAM)
		for branch in 2:
			var x=656+branch*194
			var chosen=variant[i] if branch else skills[i]
			var locked=skills[i] or variant[i]
			var col=BLUE if chosen else Color("746e77") if locked else GOLD
			if not locked and Rect2(x,533+45*i,178,41).has_point(mouse):rect(x,533+45*i,164,41,Color("483a42"))
			label(("✓ " if chosen else "")+([["+6 m range","Reset dash","Keep 32% charge"][i],TALENTS[hero][i]][1-branch]),x,559+45*i,14,col)
	rect(1045,592,154,56,BLUE)
	label("B   /   BACK",1045,627,16,INK,154)

func roster_draw():
	rect(0,0,1280,720,Color("0c0f19"))
	var mouse=hud.get_local_mouse_position()
	var accent=COLORS[hero]
	for i in 3:
		var r=Rect2(519+246*i,64,233,557)
		var selected=hero==i
		var over=r.has_point(mouse)
		portrait(i,Rect2(r.position.x,64,233,467))
		for j in 80:rect(r.position.x,374+2*j,233,2,Color(.047,.059,.098,j/79.))
		if not selected: hud.draw_rect(r,Color(0,0,0,.1 if over else .38))
		outline(r,COLORS[i] if selected or over else Color("393746"),2 if selected else 1)
		if selected:rect(r.position.x,64,233,5,accent)
		label(HEROES[i][0],r.position.x,537,30,CREAM,233,true)
		label(ROLES[i],r.position.x,572,14,COLORS[i],233)
		label("0%d"%(i+1),r.position.x,601,12,CREAM,233)
	label("V E S P E R    /    A F T E R D A R K    2 . 0",51,77,14,GOLD)
	label(kit[0].capitalize(),45,169,85,CREAM,0,true)
	label(ROLES[hero]+"    /    "+str(kit[2])+" HP    /    "+kit[1].to_upper(),52,209,15,accent)
	hud.draw_multiline_string(game_font,Vector2(52,246),LORE[hero],HORIZONTAL_ALIGNMENT_LEFT,412,18,-1,CREAM)
	for i in 3:
		var y=319+72*i
		outline(Rect2(54,y,42,42),accent)
		label(["Q","E","F"][i],54,y+28,19,accent,42)
		label(kit[6+i],113,y+14,17,CREAM)
		label(MOVES[hero][i],113,y+38,15,Color("c1c3d0"))
	for j in 3:
		rect(52+j*136,523,126,29,Color("38414a") if j==level_setting else INK)
		label(["STORY","STANDARD","NIGHTMARE"][j],52+j*136,543,13,accent if j==level_setting else Color("a6a1a1"),126)
	var key=kit[0]+str(level_setting)
	label("PERSONAL BEST    /    "+(str(progress.get_value(key,"best",0))+" s" if progress.has_section(key) else "—")+"      •      %d WINS"%progress.get_value(key,"wins",0),52,692,12,GOLD)
	rect(52,559,400,62,accent.lightened(.16) if Rect2(52,559,400,62).has_point(mouse) else accent)
	label("ENTER LANTERN ROW",73,598,18,INK)
	label("→",395,598,26,INK)
	label(result if result else "Escort the wave. Break the spire. Destroy the heart.",51,658,15,CREAM)
	label("1 – 3    Select     /     Enter    Deploy     /     B    Shop     /     Esc    Controls",519,658,15,Color("b1adbc"))



var fired=0
var connects=0
var total_damage=0
var deaths=0
var old_best=0
var win_state=false
var bell_time=3.
var ring_node=null
var bell_radius=0.
var ring_hit=false
var pickups=[]
var warnings=[]
var blast_timer=4.
var variant=[false,false,false]
var progress=ConfigFile.new()
var practice=false
var level_setting=1
const WAVE_NAMES=["RIFLEMEN","BULWARK","MARKSMAN","RAIDERS"]

func surface(p):
	return 2.49*clampf((19.5-abs(p.z))/6.,0.,1.) if abs(p.x)>7.32 else 0.

func setup_lane():
	tailor.district(self)
	for sign_x in [-1,1]:
		var orb=detail(self,Vector3(sign_x*8.95,3.54,0),Vector3(.51,.51,.51),BLUE if sign_x==1 else GOLD,PI*.25,0,true)
		var loop=hoop(orb.position,BLUE if sign_x==1 else GOLD)
		loop.rotation.x=PI/2
		loop.scale=Vector3.ONE*.61
		pickups.append([orb,loop])

func hoop(p,c):
	var node=MeshInstance3D.new()
	node.mesh=TorusMesh.new()
	node.mesh.outer_radius=1.
	node.mesh.inner_radius=.988
	node.mesh.rings=64
	node.mesh.ring_segments=5
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=c
	node.material_override=m
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.position=p
	return node

func pulse(p,r,c,duration=.38):
	if practice:return
	var effect=hoop(p,c)
	effect.scale=Vector3.ONE*.13
	var tween=effect.create_tween()
	tween.tween_property(effect,"scale",Vector3.ONE*r,duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(effect.queue_free)

func escort(a):
	for b in units:
		if b.side>0 and b.hp>0 and b.kind==0 and pos(b).distance_to(pos(a))<19:return b
	return null

func surge(a):
	var push=cam.position.direction_to(a.node.position)
	push.y=0
	push=push.normalized()*.14
	for j in 17:
		var p=a.node.position+push
		if abs(p.x)<3.42 and abs(p.z)<40:a.node.position=p
	a.stun=.62

func shock(a,b,c):
	var previous=a
	for i in 8:
		var next=a.lerp(b,(i+1)/8.)
		if i<7:next+=Vector3(randf_range(-.24,.24),randf_range(-.24,.24),randf_range(-.24,.24))
		beam(previous,next,c,.017)
		previous=next

func bell_tick(dt):
	var core=target(-1)
	if not core or core.kind!=3:return
	var center=core.node.position
	var d=Vector2(cam.position.x,cam.position.z-center.z).length()
	if ring_node:
		bell_radius+=dt*10.4
		ring_node.scale=Vector3.ONE*bell_radius
		if not ring_hit and d<=bell_radius+.26:
			ring_hit=true
			if cam.position.y<2.22:damage(player,92)
			elif dead<=0:
				charge=min(100,charge+12)
				message("DODGED    /    +12% CHARGE")
		if bell_radius>22:
			ring_node.queue_free()
			ring_node=null
	elif d<21 and dead<=0:
		bell_time-=dt
		if bell_time<0:
			ring_hit=false
			bell_radius=1.5
			ring_node=hoop(center+Vector3.UP*.29,RED)
			ring_node.scale=Vector3.ONE*1.5
			bell_time=5.5
			sfx(112,.95)

func lane_tick(dt):
	bell_tick(dt)
	melee=maxf(0,melee-dt)
	for i in 2:
		flags[i]=maxf(0,flags[i]-dt)
		var crystal=pickups[i][0]
		var halo=pickups[i][1]
		crystal.visible=flags[i]<=0
		halo.visible=crystal.visible
		crystal.rotation.y=elapsed*1.6
		crystal.position.y=3.59+sin(elapsed*3.)*.085
		halo.position=crystal.position
		halo.rotation.y=elapsed
		if dead<=0 and crystal.visible and crystal.position.distance_to(cam.position)<1.56:
			flags[i]=33.
			pulse(crystal.position,4.,GOLD)
			sfx(824,.3)
			if not i:
				money+=285
				message("WEST BANK    /    +285 CROWNS")
			else:
				hp=min(maximum,hp+135)
				charge=min(100,charge+35)
				message("EAST BANK    /    +135 HP    +35% CHARGE")
	blast_timer-=dt
	if blast_timer<0 and dead<=0:
		for a in units:
			if a.kind!=1 or a.side>0 or a.hp<=0 or a.stun>0 or pos(a).distance_to(cam.position)>21:continue
			var p=cam.position
			p.y=surface(p)+.159
			var edge=hoop(p,RED)
			edge.scale=Vector3.ONE*2.85
			warnings.append([edge,hoop(p,GOLD),1.42])
			blast_timer=7.6
			sfx(616,.37)
			break
	for w in warnings.duplicate():
		w[2]-=dt
		w[1].scale=Vector3.ONE*max(.015,w[2]*2.)
		if w[2]>0:continue
		var point=w[0].position
		pulse(point,3.4,RED,.28)
		beam(point,point+Vector3.UP*18,RED,.63)
		if Vector2(point.x-cam.position.x,point.z-cam.position.z).length()<2.85 and dead<=0:damage(player,88.)
		for node in [w[0],w[1]]:node.queue_free()
		warnings.erase(w)

func lane_ui():
	rect(1048,20,206,62,INK)
	label("NEXT   /   "+WAVE_NAMES[wave%4],1048,43,13,GOLD,206)
	rect(1060,57,180,4,Color("483a42"))
	rect(1060,57,180*clamp((elapsed-(wave-1)*10)/10.,0.,1.),4,BLUE)
	label("WAVE  %02d    ·    %d s"%[wave,ceili(10*wave-elapsed)],1048,76,12,CREAM,206)
	var objective=target(-1)
	if objective:
		var ally=escort(objective)
		var range_m=pos(objective).distance_to(cam.position)
		var status="ARMORED" if not ally else "EXPOSED"
		rect(502,70,276,24,INK)
		label(status+"    /    "+("IN RANGE" if range_m<=18 else "ADVANCE %d m"%ceili(range_m-18)),502,87,13,BLUE if ally else GOLD,276)
	if ring_node and not ring_hit:
		var d=Vector2(cam.position.x,cam.position.z+38).length()
		var t=maxf(0,(d-bell_radius)/10.4)
		rect(506,385,268,35,INK)
		label("JUMP    /    BELL PULSE    %.1f s"%t,506,408,16,GOLD if t>.5 else RED,268)
	if not warnings.is_empty():
		var marker=warnings[0]
		var delta=marker[0].position-cam.position
		var safe=Vector2(delta.x,delta.z).length()>=2.85
		var col=BLUE if safe else RED
		rect(510,450,260,37,INK)
		label(("CLEAR" if safe else "DASH OUT")+"    /    %.1f s"%max(0.,marker[2]),510,475,18,col,260)
		rect(510,486,260*marker[2]/1.42,3,col)
	for i in 2:
		var spot=pickups[i][0].position
		if cam.is_position_behind(spot) or cam.position.distance_to(spot)>24:continue
		var pt=cam.unproject_position(spot+Vector3.UP*.95)
		if pt.x<65 or pt.x>1215 or pt.y<140 or pt.y>510:continue
		rect(pt.x-62,pt.y-17,124,23,INK)
		label((["BANK +285","RESTORE"][i] if flags[i]<=0 else "%ds"%ceili(flags[i])),pt.x-62,pt.y,13,GOLD if not i else BLUE,124)
	if elapsed<4 and notice<=0:
		rect(417,530,446,29,INK)
		label("LMB / CTRL   FIRE      /      B   SHOP      /      V   MELEE",417,550,14,CREAM,446)
	for i in 4:rect(115+58*i,680,54,3,BLUE if points>i else Color("52445b"))
	if melee>0:label("MELEE  %.1f"%melee,540,470,14,CREAM,200)
	if rank>=8:rect(115,680,231,3,GOLD)
	if level_setting==2:label("NIGHTMARE",1050,107,13,RED,200)

func punch():
	if melee>0:return
	melee=1.1
	sfx(134,.17)
	recoil=1.9
	for a in units:
		if a.side<0 and a.kind<2 and a.hp>0 and pos(a).distance_to(cam.position)<3.65 and cam.position.direction_to(pos(a)).dot(-cam.basis.z)>.4:
			surge(a)
			damage(a,110,true)
			pulse(pos(a),1.55,GOLD,.14)

func archive(win):
	if test or practice:return
	var key=kit[0]+str(level_setting)
	var old=progress.get_value(key,"best",0)
	if win:
		progress.set_value(key,"wins",progress.get_value(key,"wins",0)+1)
		if not old or old>elapsed:progress.set_value(key,"best",ceili(elapsed))
	progress.save("user://records.cfg")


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


func summary_draw():
	rect(0,0,1280,720,Color("080b14f9"))
	portrait(hero,Rect2(125,52,309,616))
	outline(Rect2(125,52,309,616),COLORS[hero])
	var accent=BLUE if win_state else RED
	label("L A N T E R N   R O W     /     "+["STORY","STANDARD","NIGHTMARE"][level_setting],571,105,14,GOLD)
	label("Victory" if win_state else "Defeat",566,198,85,accent,0,true)
	label(kit[0]+"     /     RANK %d     /     %d:%02d"%[rank,int(elapsed/60),int(elapsed)%60],574,246,18,CREAM)
	if win_state and (not old_best or old_best>elapsed):label("PERSONAL BEST",975,246,15,GOLD)
	var stat_names=["ELIMINATIONS","DEATHS","DAMAGE","ACCURACY"]
	var values=[kills,deaths,total_damage,"%d%%"%roundi(100.*connects/max(1,fired))]
	for i in 4:
		var x=574+(i%2)*285
		var y=285+floor(i/2.)*73
		rect(x,y,274,64,Color("1e2030"))
		label(stat_names[i],x+13,y+40,13,GOLD)
		label(values[i],x+155,y+42,24,CREAM,110)
	for i in 6:
		outline(Rect2(574+i*69,453,61,61),Color("474350"))
		if i<bag.size():icon(bag[i],576+i*69,455,57)
	rect(574,561,282,61,accent)
	label("ENTER   /   REMATCH",574,599,17,INK,282)
	outline(Rect2(867,561,266,61),CREAM)
	label("ESC   /   CHANGE HERO",867,599,16,CREAM,266)

var motor=CharacterBody3D.new()
var trigger=false
var pending_shot=0.
var jump_buffer=0.
var grace=0.
var locomotion=Vector3.ZERO
var landing=0.
var carry=0.
var objective_bodies=[]
var last_foot=Vector3.ZERO
var current_foot=Vector3.ZERO
var stride=0.
var visual_step=0.
var sway=Vector2.ZERO

func solid(p,size,angle=0.):
	var block=StaticBody3D.new()
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=size
	block.position=p
	block.rotation.x=angle
	block.add_child(shape)
	add_child(block)
	return block

func build_collision():
	var capsule=CollisionShape3D.new()
	capsule.shape=CapsuleShape3D.new()
	capsule.shape.radius=.34
	capsule.shape.height=1.79
	capsule.position.y=.895
	motor.add_child(capsule)
	motor.floor_snap_length=.29
	motor.floor_max_angle=deg_to_rad(46.)
	motor.floor_constant_speed=true
	motor.max_slides=6
	add_child(motor)
	solid(Vector3(0,-.5,0),Vector3(26,1,100))
	for location in cover:solid(location,Vector3(2.78,2.1,3.8))
	for k in [-1,1]:
		solid(Vector3(k*11,5,0),Vector3(.88,11,100))
		solid(Vector3(0,5,k*43),Vector3(26,11,1.4))
		solid(Vector3(k*8.92,1.245,0),Vector3(3.21,2.49,27))
		for j in [-1,1]:
			var angle=j*atan(2.49/6.)
			solid(Vector3(k*8.92,1.245,j*16.5)-Vector3.UP.rotated(Vector3.RIGHT,angle)*.18,Vector3(3.21,.36,6.496),angle)
		for z in range(-40,41,8):
			solid(Vector3(k*6.86,1.87,z),Vector3(.17,3.74,.17))
		for z in [23,38]:
			var block=solid(Vector3(0,2.4,k*z),Vector3(3.55,4.8,3.55))
			objective_bodies.append([block,k,2 if z==23 else 3])

func warp_camera():
	motor.position=cam.position-Vector3.UP*1.55
	motor.velocity=Vector3.ZERO
	last_foot=motor.position
	current_foot=motor.position
	locomotion=Vector3.ZERO
	jump_buffer=0.
	grace=.09
	landing=0.
	carry=0.
	dash=0.
	visual_step=0.
	sway=Vector2.ZERO
	trigger=false
	pending_shot=0.

func _physics_process(dt):
	if mode!="play" or dead>0:return
	var grounded=motor.is_on_floor()
	grace=.095 if grounded else maxf(0.,grace-dt)
	var wish=direction()
	var max_speed=(7.85 if hero==1 else 6.6)*(1.2 if 6 in bag else 1.)*(1.-zoom*.32)
	var accel=(52. if wish.length_squared()>.01 else 68.) if grounded else 16.
	locomotion=locomotion.move_toward(wish*max_speed,accel*dt)
	if jump_buffer>0 and grace>0:
		vy=7.65
		jump_buffer=0
		grace=0
		grounded=false
	jump_buffer=maxf(0,jump_buffer-dt)
	vy=maxf(-29.,vy-22.8*dt)
	var move=locomotion
	if dash>0:
		var ratio=dash/.18
		move=dash_dir*(13.+34.*ratio)
		dash=maxf(0,dash-dt)
	motor.velocity=move+Vector3.UP*vy
	last_foot=motor.position
	motor.move_and_slide()
	current_foot=motor.position
	if motor.is_on_ceiling():vy=minf(vy,0.)
	if motor.is_on_floor():
		if vy< -4.5:
			landing=minf(.074,absf(vy)*.006)
			sfx(78,.09)
		vy=0.
		var step_size=current_foot.distance_to(last_foot)
		walk+=step_size*1.65
		stride+=step_size
		if stride>2.1:
			stride=0.
			if dash<=0:sfx(64,.055)
	visual_step=move_toward(visual_step,clampf(motor.get_real_velocity().length()/6.6,0.,1.) if motor.is_on_floor() else 0.,dt*8.)

func track_camera(dt):
	if (practice or test) and cam.position.distance_to(current_foot+Vector3.UP*1.55)>.55:
		warp_camera()
	landing=move_toward(landing,0.,dt*.55)
	var foot=last_foot.lerp(current_foot,Engine.get_physics_interpolation_fraction())
	cam.position=foot+Vector3.UP*(1.55-landing)
	sway=sway.lerp(Vector2.ZERO,1-exp(-14*dt))

func stop_shooting():
	trigger=false
	pending_shot=0.
	click_lock=false

func attempt_shot(dt):
	pending_shot=maxf(0.,pending_shot-dt)
	if not click_lock and (trigger or pending_shot>0) and cooldown[3]<=0 and reload_time<=0 and dead<=0:
		pending_shot=0.
		fire()


func dusk(env):
	var image=Image.create(128,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var r=Vector2(x-64,y-64).length()/64.
			image.set_pixel(x,y,Color(1.,.51,.19,pow(maxf(0.,1.-r),3.)*.52))
	var soft=ImageTexture.create_from_image(image)
	var sky_shader=Shader.new()
	sky_shader.code="""shader_type sky;
uniform sampler2D city : source_color, filter_linear_mipmap;
void sky(){
	vec3 ray=normalize(EYEDIR);
	float h=asin(clamp(ray.y,-1.0,1.0));
	float a=atan(ray.x,abs(ray.z)+0.00001);
	vec2 uv=vec2(0.407+a*.49,.844-h*.868);
	vec3 sky=texture(city,clamp(uv,vec2(.001),vec2(.999))).rgb;
	float blend=smoothstep(.35,.48,abs(uv.x-.5))+smoothstep(.88,1.0,uv.y)+1.-smoothstep(.0,.11,uv.y);
	COLOR=mix(sky*1.14,vec3(.014,.019,.066),clamp(blend,0.,1.));
}"""
	var skymat=ShaderMaterial.new()
	skymat.shader=sky_shader
	skymat.set_shader_parameter("city",acquire("skyline"))
	env.sky.sky_material=skymat
	env.glow_enabled=false
	env.glow_intensity=.89
	env.glow_bloom=.044
	env.glow_hdr_threshold=.91
	env.glow_strength=1.05
	env.ssao_enabled=true
	env.ssao_radius=.92
	env.ssao_intensity=2.1
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.06
	env.tonemap_white=4.
	env.fog_light_color=Color("805789")
	env.fog_light_energy=.75
	env.fog_density=.008
	env.fog_sky_affect=.0
	env.ambient_light_energy=.52
	env.ambient_light_color=Color("8da3e5")
	for side in [-1,1]:
		for i in range(-5,6):
			var source=OmniLight3D.new()
			add_child(source)
			source.position=Vector3(side*6.86,3.7,i*8)
			var halo=Sprite3D.new()
			halo.texture=soft
			halo.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			halo.pixel_size=.032
			halo.position=Vector3(side*6.86,4.11,i*8)
			halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(halo)
			source.light_color=Color("ffb454")
			source.light_energy=8.5
			source.omni_range=7.6
			source.omni_attenuation=1.45
			source.distance_fade_enabled=true
			source.distance_fade_begin=27
			source.distance_fade_length=12
		for i in [23,38]:
			var beacon=OmniLight3D.new()
			add_child(beacon)
			beacon.position=Vector3(0,2.77,(i-1.6)*side)
			beacon.light_color=BLUE if side>0 else RED
			beacon.light_energy=4.
			beacon.omni_range=8.
			beacon.omni_attenuation=1.47
	var keylight=OmniLight3D.new()
	cam.add_child(keylight)
	keylight.position=Vector3(-.12,.07,-.12)
	keylight.light_color=Color("ffd4ac")
	keylight.light_energy=.079
	keylight.omni_range=.64
	keylight.omni_attenuation=1.


