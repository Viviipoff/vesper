extends Node3D
const BLUE=Color("74f9db")
const RED=Color("ff6072")
const CREAM=Color("ffebc5")
const INK=Color("151424ed")
const GOLD=Color("f1b975")
const HEROES=[
	["ROOK","Breakwater",320,24,18,.105,"Shockwave","Iron skin","Sunburst","A close-range bruiser. Knock enemies back and absorb incoming fire."],
	["WISP","Swift carbine",210,38,10,.062,"Chain arc","Siphon","Overdrive","A mobile duelist. Chain lightning between targets and steal health."],
	["VICAR","Long watch",245,8,74,.38,"Smite","Renew","Judgment","A marksman. Stun the enemy line and restore nearby allies."],
	["RIVET","Rivet driver",265,18,29,0.16,"Sentry","Lodestone","Foundry"],
	["VEIL","Hush pistol",205,14,39,0.2,"Afterimage","Rewind","Still frame"],
	["BRIAR","Thorn bow",245,9,65,0.36,"Bramble","Graft","Wild bloom"],
	["CINDER","Flare cannon",335,8,82,0.48,"Firebomb","Backdraft","Firebreak"],
	["RIME","Glacier rifle",225,16,34,0.19,"Ice shelf","Skate","Whiteout"],
	["TEMPO","Sixfold",230,6,71,0.34,"Satellites","Accelerate","Orrery"],
	["SABLE","Order rifle",275,20,27,0.15,"Reinforce","Standard","Last march"],
	["KESTREL","Merlin H-11",240,30,22,.097,"Spotter","Fast hands","Deadeye"]]
var pilot
var jet_max=2
var jets=2
var fuel_clock=0.
var wall_axis=Vector3.ZERO
var wall_memory=0.
var burst_time=0.
var grove=preload("res://grove.gd").new()
var wild=false
var campaign=false
var story=preload("res://echoes.gd").new()
var expedition=false
var ridge=preload('res://highland.gd').new()
var ward_x=27.
var arts=preload("res://disciplines.gd").new()
var tether=0.
var hook_cd=0.
var hook_goal=Vector3.ZERO
var hook_pending=false
var counter=0.
var counter_cd=0.
var primed=0
var reload_attempt=false
var streak=0
var streak_time=0.
var volley=0.
var hero=0
var kit=HEROES[0]
var tailor=preload("res://atelier.gd").new()
var art=preload("res://art.gd").new()
var cam=Camera3D.new()
var hud=Control.new()
var gun
var canal=preload("res://mirror.gd").new()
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
var action_parts
var reload_time=0.
var impulse=Vector3.ZERO
var spring_arm=Vector3.ZERO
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
var claimed=[false,false]
var kill_flash=0.

func hunt_bonus():
	return mini(kills,15)*2

func hunt_ui():
	var flash=clampf(kill_flash*2.,0.,1.)
	plate(26,348,192,60,INK)
	label("HUNT   %02d    /    +%d%% DMG"%[kills,hunt_bonus()],26,372,14,CREAM.lerp(GOLD,flash),192)
	for i in 15:
		rect(40+i*11,385,9,5+flash*3,GOLD if kills>i else Color("52445b"))
	if kills<5 or claimed.count(true)<2:
		plate(26,500,192,30,INK)
		var task="%d / 5 KILLS    +250"%kills if kills<5 else "CLAIM BOTH    +500"
		label(task,26,520,13,GOLD,192)
	var goal=target(-1)
	if not goal:return
	var title="BREAK THE SPIRE" if goal.kind==2 else "DESTROY THE HEART"
	var hint="Escort your sentinels"
	var spot=pos(goal)
	if wild and grove.attuned<7. and cam.position.distance_to(grove.SPRING)<27.:
		title="LAKE TRIAL"
		hint="Stay inside for 7s"
		spot=grove.SPRING
	elif escort(goal)!=null or holds[1]>0:hint="Strike within 18 m"
	elif goal.kind==2 and not claimed[1]:
		title="SEIZE CRUCIBLE"
		spot=rings[1].position
		hint="Defeat Kiln" if guards[1].hp>0 else "Hold the ring for 2s"
		if wild and abs(cam.position.x)<20.:
			spot=grove.gates[2]
			hint="Enter the gold portal"
	plate(26,415,192,78,INK)
	label(title,26,437,14,GOLD,192)
	label(hint,26,458,13,CREAM,192)
	var local=cam.to_local(spot)
	var arrow=Vector2(local.x,local.z).normalized()
	var center=Vector2(53,477)
	hud.draw_colored_polygon(PackedVector2Array([center+arrow*8,center+arrow.rotated(2.42)*7,center+arrow.rotated(-2.42)*7]),BLUE)
	label("%d m   /   %d of 2 wards"%[ceili(spot.distance_to(cam.position)),claimed.count(true)],69,481,12,BLUE)

var tip=""
var notice=0.
var numbers=[]
var player={"side":1,"kind":1,"node":null,"hp":320.,"y":0.0}
var sounds={}
var test=OS.get_cmdline_user_args().has("test")
var ticks=0

var attack_label="Q"
var key_pattern=RegEx.new()
var sens=1.
var wide=74.
var camera_rise=0.
var arm_offset=Vector2.ZERO
var dash_queue=0.
var stride_time=0.
var camera_roll=true
var last_gait=0.
var glide=0.
var glide_side=0.
var detail_mode=false
var village=false
var haven=preload("res://haven.gd").new()
func _ready():
	village=get_tree().get_meta("village",false)
	Input.use_accumulated_input=false
	key_pattern.compile("\\bQ\\b")
	if DisplayServer.get_name()!="headless" and DisplayServer.keyboard_get_keycode_from_physical(KEY_Q)==KEY_A:attack_label="A"
	wild=get_tree().get_meta("grove",OS.get_cmdline_user_args().has("grove"))
	expedition=get_tree().get_meta("expedition",OS.get_cmdline_user_args().has("skyline"))
	campaign=get_tree().get_meta("story",not (wild or expedition or village or OS.get_cmdline_user_args().has("crossroads")))
	story.chapter=get_tree().get_meta("district",0)
	if campaign or expedition:wild=true
	ward_x=66. if wild else 27.
	get_window().title=("Vesper • Atelier | " if OS.get_cmdline_user_args().has("atelier") else "Vesper | ")+(story.PLACES[story.chapter] if campaign else "Skyline" if expedition else "Verdant Hollow" if wild else "After Rain")
	font.font_names=PackedStringArray(['Segoe UI','Arial'])
	font.font_weight=650
	font.oversampling=1.5
	heading.font_names=PackedStringArray(['Georgia'])
	glyphs=acquire("sigils")
	roster=acquire("cast")
	pilot=acquire("kestrel")
	icons=acquire("items")
	game_font.font_names=font.font_names
	if get_tree().has_meta("choice"):
		var choice=get_tree().get_meta("choice")
		hero=choice[0]
		kit=HEROES[hero]
		level_setting=choice[1]
	art.read_art()
	var buildings=Node3D.new() if wild else art.model("street",self)
	for piece in buildings.get_children():
		var mat=piece.material_override
		if mat is BaseMaterial3D and not mat.transparency and not mat.emission_enabled and mat.shading_mode!=BaseMaterial3D.SHADING_MODE_UNSHADED:
			piece.material_override=paint(mat,"City")
	setup_lane()
	street_atmosphere()
	if not wild:
		arcades()
		weathering()
	progress.load("user://records.cfg")
	sens=progress.get_value("handling","sens",1.)
	wide=progress.get_value("handling","wide",74.)
	camera_roll=progress.get_value("handling","camera_roll",true)
	detail_mode=progress.get_value("handling","detail_mode",true)
	for side in ([] if wild else [-1,1]):
		for z in [-29,-13,0,13,29]:cover.append(Vector3(side*(5 if z else 6),1,z))
	for k in ([] if wild else [-1,1]):
		for z in [-16,16,-32,32]:cover.append(Vector3(k*(23 if z>0 else 31),1,z))
	for b in cover:
		var building=from_blender("CableCar" if (b.z==0 or (b.x>0)==(b.z>0)) else "Dynamos",self)
		building.position=Vector3(b.x,0,b.z)
		contact(building,5.,6.4,.046)
		if building.name.begins_with("CableCar"):
			for j in [-1,1]:
				var lamp=OmniLight3D.new()
				building.add_child(lamp)
				lamp.light_color=Color("ffb975")
				lamp.light_energy=1.44
				lamp.omni_range=3.35
				lamp.position=Vector3(0,.82,j*2.15)
	for id in [95,170,270,330]:
		var clip_name={95:"rifle",170:"shot",270:"arc",330:"slide"}[id]
		sounds[id]=AudioStreamWAV.load_from_file("res://"+clip_name+".wav")
	if wild:
		buildings.free()
		grove.build(self)
		buildings=grove.ground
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
		light.light_color=Color("ffdaa2") if not i else Color("9cb5ec")
		light.light_energy=1.21 if not i else .32
		light.shadow_enabled=not i
		light.directional_shadow_max_distance=46
		light.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY if i else DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
		light.light_angular_distance=.68
	if not wild:dusk(env)
	tune()
	if wild:grove.daylight(env)
	if campaign:story.lighting(env)
	if expedition:
		var panorama=grove.shader("highland")
		panorama.set_shader_parameter("peaks",acquire("peaks"))
		env.sky.sky_material=panorama
		env.fog_density=.0065
		env.fog_light_color=Color("c0e0df")
		env.volumetric_fog_density=.002
		env.tonemap_exposure=.95
	add_child(cam)
	cam.near=.025
	etch()
	add_child(canal)
	canal.setup(cam,buildings)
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
	if village:
		haven.build(self)
		play()
		cam.position.y=2.4
		warp_camera()

var bolts=[]
func launch_bolt(origin,goal,amount,fast):
	var dir=(goal-origin).normalized()
	var node=detail(self,origin,Vector3(.048,.048,.42),Color("ff3936"),0,2,true)
	node.look_at(goal,Vector3.RIGHT if abs(dir.y)>.99 else Vector3.UP)
	detail(node,Vector3(0,0,-.19),Vector3(.67,.67,.68),Color("fff0a6"),0,2,true)
	if campaign:
		var tint=Color("ff4762") if fast else Color("ffac42")
		node.material_override.albedo_color=tint*2.
		var tail=detail(node,Vector3.BACK*1.1,Vector3(.34,.34,2.1),tint,0,2,true)
		tail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bolts.append([node,dir*(27. if fast else 19.),amount,4. if campaign else 1.55])

func advance_bolts(dt):
	for i in range(bolts.size()-1,-1,-1):
		var b=bolts[i]
		var start=b[0].position
		var end=start+b[1]*dt
		b[3]-=dt
		if arts.stopped(start):
			b[3]+=dt
			continue
		var remove=b[3]<=0 or arts.intercept(start,end) or not clear_path(start,end)
		if not remove and dead<=0:
			var top=cam.position+Vector3.UP*.13
			var foot=motor.position+Vector3.UP*.24
			var line=Geometry3D.get_closest_points_between_segments(start,end,foot,top)
			if line[0].distance_squared_to(line[1])<.19:
				if counter>0:reflect_bolt(start,b[2])
				else:damage(player,b[2])
				remove=true
		if remove:
			b[0].queue_free()
			bolts.remove_at(i)
		else:
			b[0].position=end
			b[0].scale=(Vector3(.17,.17,.56) if campaign else Vector3(.048,.048,.42))*smoothstep(.2,1.77,cam.position.distance_to(end))

func reset():
	jet_max=2
	impulse=Vector3.ZERO
	spring_arm=Vector3.ZERO
	hook_cd=0.
	counter=0.
	counter_cd=0.
	primed=0
	reload_attempt=false
	streak=0
	streak_time=0.
	volley=4.
	grove.gate_cd=0.
	if wild and not expedition and not campaign:grove.restart()
	for b in bolts:b[0].queue_free()
	bolts.clear()
	reset_spells()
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
	holds=[0.,0.]
	for i in rings.size():rings[i].material_override.albedo_color=dyes[i]
	for a in units:a.node.queue_free()
	units.clear()
	numbers.clear()
	elapsed=0.
	wave=0
	rank=1
	points=0
	kills=0
	claimed=[false,false]
	kill_flash=0.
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
	if village:story.restore_pack(self)
	if campaign:story.reset()
	if expedition:ridge.reset()
	for side in ([] if expedition or campaign or village else [-1,1]):
		spawn(side,2,0,23*side)
		spawn(side,3,0,38*side)
	if not expedition and not campaign and not village:
		send_wave()
		spawn(-1,1,1,-14)
	for i in (0 if expedition or campaign or village else 2):
		control[i]=0.
		holds[i]=0.
		guards[i]=spawn(-1,1,ward_x*signs[i],-4,signs[i])
	if gun:gun.queue_free()
	gun=from_blender("Field"+str(hero),cam)
	rotor=gun.find_child("Cycler*",true,false)
	bracer=gun.find_child("Bracer*",true,false)
	clip=gun.find_child("Cartridge*",true,false)
	wrist=bracer.position
	socket=clip.position
	action_parts=preload("res://action_parts.gd").new()
	action_parts.build(self)
	gun.scale=Vector3.ONE*.26
	gun.hide()
	for part in gun.find_children("*","GeometryInstance3D",true,false):
		part.layers=2
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.position=Vector3(-1.85,1.48,14.6)
	cam.rotation=Vector3(.1,.18,0)
	cam.fov=wide

func spawn(side,kind,x,z,ward=0):
	var node=tailor.heart(self,side) if kind==3 else (from_blender("Belfry1" if side==1 else "Belfry0",self) if kind==2 else from_blender(("Oracle" if ward<0 else "Kiln") if ward else ("Marshal" if kind else ("Runner" if absf(x)>2 and x*side>0 else "Ranger")),self))
	node.position=Vector3(x,0,z)
	var life=[175,590,4550,6100][kind]
	if side<0:life=roundi(life*[.76,1.,1.18][level_setting])
	var a={"ward":ward,"brand":0.,"node":node,"side":side,"kind":kind,"hp":life,"max":life,"y":[1.,1.4,2.4,2.4][kind],"legs":[],"cd":randf()*.3,"stun":0.,"phase":randf()*6,"back":0.}
	if ward:
		a.hp=420 if ward<0 else 625
		a.max=a.hp
		a.y=1.38
	if kind<2:
		var sk=node.find_children("*","Skeleton3D",true,false)[0]
		a.rig=sk
		contact(node,2.07 if ward else 1.56,1.78 if ward else 1.25,.049)
		a.soles=[]
		if ward>=0:
			for foot in 2:
				var patch=contact(node,.59 if ward else .44,.74 if ward else .59,.013)
				patch.material_override=boot_mat
				a.soles.append(patch)
		a.rhythm=randf_range(.85,1.15)
		a.brace=randf_range(-.12,.12)
		a.draw_time=.08+(.165 if x>0 else (.32 if x<-2. else .03))
		a.weight=0.
		a.stride=Vector2.ZERO
		a.flinch=0.
		a.previous=node.position
		a.action=0.
		a.bones={}
		for j in sk.get_bone_count():a.bones[sk.get_bone_name(j)]=j
		if side==1:
			var skin=node.find_children("*","MeshInstance3D",true,false)[0]
			for i in skin.mesh.get_surface_count():
				var material=skin.mesh.surface_get_material(i)
				if "Uniform" in material.resource_name or "Signal" in material.resource_name:
					var dyed=material.duplicate()
					dyed.set_shader_parameter("pigment",Color("127388"))
					if "Signal" in material.resource_name:
						dyed.set_shader_parameter("flame",BLUE)
						dyed.set_shader_parameter("pigment",BLUE)
					skin.set_surface_override_material(i,dyed)
		if kind:node.scale=Vector3.ONE*1.35
		if ward<0:node.scale=Vector3(1.16,1.4,1.18)
		if ward>0:node.scale=Vector3(1.61,1.35,1.47)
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
	if holds[1]>0:
		var automaton=spawn(1,0,1.3,25)
		automaton.hp=395
		automaton.max=395
		automaton.y=1.32
		automaton.node.scale=Vector3.ONE*1.32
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
		if campaign:story.respawn()
		if expedition:ridge.respawn()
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

var trophies=preload("res://trophies.gd").new()
var journal=preload("res://bestiary.gd").new()
const SHOP_BUTTON=Rect2(52,628,400,40)

func _input(e):
	if journal.handle(self,e):return
	if mode=="select":
		var click_shop=e is InputEventMouseButton and e.pressed and e.button_index==1 and SHOP_BUTTON.has_point(e.position)
		if click_shop or (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_B):
			story.resume(self,true)
			return
	if village and haven.handle(self,e):return
	if campaign and story.cinema>0:
		if e is InputEventKey and e.pressed and e.keycode in [KEY_SPACE,KEY_ESCAPE]:story.end_scene()
		return
	if campaign and story.chart.handle(story,e):return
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
		if mode=="play" and campaign and story.triumph.fragments.is_empty() and story.duel.choose(self,e.physical_keycode):return
		if mode=="select" and e.keycode==KEY_P:
			story.resume(self)
			return
		if mode=="select" and e.keycode==KEY_M:
			story.travel(self,0)
			return
		if mode=="play" and campaign and story.cleared and e.keycode==KEY_H:
			story.travel(self,story.chapter+1,true)
			return
		if mode=="play" and campaign and story.cleared and e.keycode==KEY_ENTER:
			story.travel(self,story.chapter+1)
			return
		if mode=="select" and e.keycode==KEY_K:
			hero=10
			kit=HEROES[10]
			return
		if mode=="select" and e.keycode==KEY_TAB:
			change_map()
			return
		if mode=="select" and e.keycode==KEY_J:
			switch_sky()
			return
		if e.keycode==KEY_F8:
			clean_view=not clean_view
			return
		if e.keycode==KEY_F11:
			get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		if mode!="play":
			if mode=="pause" and e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_F6,KEY_F7]:
				if e.keycode in [KEY_LEFT,KEY_RIGHT]:sens=clampf(sens+(.1 if e.keycode==KEY_RIGHT else -.1),.2,3.)
				if e.keycode in [KEY_UP,KEY_DOWN]:wide=clampf(wide+(2 if e.keycode==KEY_UP else -2),60,90)
				if e.keycode==KEY_F6:camera_roll=not camera_roll
				if e.keycode==KEY_F7:
					detail_mode=not detail_mode
					tune()
				for q in ["sens","wide","camera_roll","detail_mode"]:progress.set_value("handling",q,get(q))
				progress.save("user://records.cfg")
				return
			if e.keycode==KEY_ENTER:play()
			elif e.keycode==KEY_ESCAPE and mode=="pause":play()
			elif e.keycode==KEY_M and mode=="pause":
				mode="select"
				result=""
				reset()
			elif mode=="select" and ((e.keycode>=KEY_0 and e.keycode<=KEY_9) or (e.physical_keycode>=KEY_0 and e.physical_keycode<=KEY_9)):
				var number=e.keycode if e.keycode>=KEY_0 and e.keycode<=KEY_9 else e.physical_keycode
				hero=(number-KEY_1+10)%10
				kit=HEROES[hero]
			return
		if e.keycode==KEY_ESCAPE:
			pause()
			return
		if dead>0:return
		match e.physical_keycode:
			KEY_SPACE:
				jump_buffer=.14
				want_vault=.32
			KEY_C:queued_slide=true
			KEY_V:punch()
			KEY_SHIFT:dash_queue=.16
			KEY_R:time_reload()
			KEY_X:parry()
			KEY_T:
				if campaign:story.ascent.toggle(story)
			KEY_G:hook_pending=true
			KEY_Q:power(1)
			KEY_E:power(2)
			KEY_F:power(3)
	if e is InputEventMouseButton and e.pressed and mode!="play" and e.button_index==1:
		if mode=="select":
			if Rect2(491,614,752,32).has_point(e.position):
				switch_sky()
				return
			for j in 3:
				if Rect2(52+136*j,523,126,29).has_point(e.position):level_setting=j
			for i in 11:
				if cast_rect(i).has_point(e.position):
					hero=i
					kit=HEROES[i]
		if (Rect2(52,559,400,62) if mode=="select" else Rect2(68,494,397,62)).has_point(e.position):
			play()
			click_lock=true
	if mode=="play" and e is InputEventMouseMotion and dead<=0:
		var k=.00166*sens*(1.-(.61 if hero in [2,7] else .32)*zoom)
		sway=(sway+e.screen_relative*.00018).limit_length(.014)
		cam.rotation.y-=e.screen_relative.x*k
		cam.rotation.x=clamp(cam.rotation.x-e.screen_relative.y*k,-1.4,1.4)

func direction():
	return Vector3(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),0,int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,cam.rotation.y)

func clear_path(a,b):
	if maxf(absf(a.x),absf(b.x))>(6.9 if wild else 10.4) or (wild and maxf(a.y,b.y)>8.):
		for wall in blocks:
			if wall.intersects_segment(a,b)!=null:return false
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
	audio.volume_db=-17 if freq in [64,78] else (-7 if freq in [95,170,270,330] else -4)
	if freq in [95,170,270]:audio.pitch_scale=randf_range(.96,1.05)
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

func parry():
	if counter_cd>0 or dead>0:return
	counter=.38
	counter_cd=3.2
	sfx(330,.12)
	pulse(cam.position-Vector3.UP*1.35,3.,BLUE,.32)

func reflect_bolt(start,amount):
	counter_cd=.72
	primed=maxi(primed,2)
	charge=minf(100.,charge+8.)
	var enemy=aim_candidate(32.,.32)
	if enemy:
		shock(start,pos(enemy),BLUE)
		if enemy.kind<2:enemy.stun=.85
		damage(enemy,amount*3.,true)
	message("RIPOSTE    /    +2 CHARGED ROUNDS")
	sfx(1240,.14)

func time_reload():
	if reload_time<=0:
		reload()
	elif not reload_attempt:
		reload_attempt=true
		if reload_time>=.39 and reload_time<=.65:
			ammo=capacity()
			reload_time=0
			primed=[3,6,2][hero%3]
			sfx(824,.21)
			message(["BLAST SHELLS","ARC ROUNDS","PIERCING LIGHT"][hero%3])
		else:
			sfx(82,.12)

func reload():
	if reload_time<=0 and ammo<capacity():
		reload_attempt=false
		reload_time=1.28
		sfx(330,.22)

func damage(a,d,own=false,crit=false):
	if campaign and not story.seen and not test and a.has("beast"):return
	if a.hp<=0 or mode!="play":return
	if a.node==cam:
		if dead>0:return
		if campaign and trophies.equipped(self)%3==1:d*=.92
		hurt=.27
		if shield>0 and hero==0:priority=minf(42.,priority+d*.81)
		hp=max(0,hp-d*[.66,1.,1.38][level_setting]*(.19 if shield>0 else 1.))
		player.hp=hp
		if hp<=0:
			stop_shooting()
			dead=4.
			deaths+=1
			primed=0
			counter=0.
			streak=0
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
			if not assisted and holds[1]<=0:
				d*=.16
				message("ARMOR ACTIVE   /   ESCORT A SENTINEL")
		else:d*=1.8
	if own:
		d*=(1+.085*(rank-1))*(1.+hunt_bonus()*.01)
		if crit and 3 in bag:d*=2.45/1.65
		if campaign and a.has("beast"):
			var charm=trophies.equipped(self)
			if charm>=0:
				if int(charm/3.)==story.chapter:d*=1.06
				if crit and charm%3==0:d*=1.12
			d=story.duel.impact(story,a,d,crit)
		hit=.13
		if spell_mode=="nova":stored+=d
		if spell_mode=="" and arts.ultimate<=0:charge=min(100.,charge+d*(.098 if 11 in bag else .065))
		numbers.append([pos(a)+Vector3(.45,.5,0),roundi(d),elapsed,crit])
	if a.kind<2:a.flinch=(.69 if crit else .32)*a.rhythm
	if own:total_damage+=roundi(min(a.hp,d))
	a.hp=max(0,a.hp-d)
	if a.hp>0:return
	if campaign and a.has("regalia"):story.triumph.collapse(story,a)
	a.node.hide()
	if a.kind>=2:
		for pair in objective_bodies:
			if pair[1]==a.side and pair[2]==a.kind:pair[0].collision_layer=0
	if not test:
		for i in 9:
			var dir=Vector3(randf_range(-1,1),randf_range(-.5,1.4),randf_range(-1,1))
			beam(pos(a)+dir*.25,pos(a)+dir*.88,GOLD,.065)
	if a.side<0:
		if own and a.kind<2:
			if campaign:hp=minf(maximum,hp+12.*story.duel.relics[1])
			kills+=1
			streak=streak+1 if streak_time>0 else 1
			streak_time=4.
			if streak>=2:
				cooldown[0]=0.
				primed=maxi(primed,1)
				message("CHAIN x%d    /    DASH READY"%streak)
			kill_flash=.75
			if kills==5:
				money+=250
				message("HUNT COMPLETE    /    5 KILLS    +250")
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
	if a.kind==1:a.back=elapsed+(7 if not a.ward else 99999)
	if a.kind==2:message("HEART EXPOSED    /    JUMP THE BELL PULSE" if a.side<0 else "DEFEND YOUR HEART")
	if a.kind==3:
		win_state=a.side<0
		old_best=progress.get_value(kit[0]+str(level_setting)+("_sky" if expedition else "_grove" if wild else ""),"best",0)
		archive(win_state)
		result=("VICTORY" if a.side<0 else "DEFEAT")+"    /    %d ELIMINATIONS    /    %d SEC"%[kills,elapsed]
		mode="over"

var spell_mode=""
var spell_life=0.
var spell_next=0.
var spell_spot=Vector3.ZERO
var spell_node
var echoes=0
var stored=0.
var priority=0.
var records=[]
var spell_origin=Vector3.ZERO
var flashes=[]
var feedback=0.

func reset_spells():
	arts.reset(self)
	spell_mode=""
	spell_life=0.
	priority=0.
	echoes=0
	stored=0.
	if is_instance_valid(spell_node):spell_node.queue_free()
	spell_node=null
	for w in records:
		if is_instance_valid(w[0]):w[0].queue_free()
	records.clear()
	feedback=0.

func aim_candidate(radius,angle=0.73):
	var best=null
	var score=-2.
	for a in units:
		if a.side>0 or a.hp<=0 or (a.kind>=2 and target(-1)!=a):continue
		var vec=pos(a)-cam.position
		var d=vec.length()
		if d>radius or not clear_path(cam.position,pos(a)):continue
		var facing=-cam.basis.z.dot(vec.normalized())
		var value=facing-d*.002+(0.04 if a.kind==1 else 0.)
		if facing>=angle and value>score:
			best=a
			score=value
	return best

func destination(radius):
	var a=aim_candidate(radius,.976)
	if a:return a.node.position+Vector3.UP*.15
	var d=-cam.basis.z
	var r=clampf((cam.position.y-.1)/maxf(.04,-d.y),2.,radius)
	var p=cam.position+d*r
	p.x=clampf(p.x,-319.,319.) if campaign else clampf(p.x,-97.,97.) if wild else clamp(p.x,-34.,34.)
	p.z=clampf(p.z,-319.,319.) if campaign else clampf(p.z,-91.,91.) if wild else clamp(p.z,-42.,42.)
	p.y=surface(p)+.15
	return p

func can_hit(a):
	return a.side<0 and a.hp>0 and (a.kind<2 or target(-1)==a)

func power(index):
	if mode!="play" or dead>0:return
	if hero>=3:
		arts.cast(index)
		return
	var origin=cam.position-cam.basis.z*.66-Vector3.UP*.15
	if index==3:
		if spell_mode=="nova":
			detonate()
			return
		if spell_mode=="blink":
			if echoes<=0 or spell_next>0:return
			echoes-=1
			spell_next=.48
			dash_dir=-cam.basis.z
			dash_dir.y=0.
			dash_dir=dash_dir.normalized()
			dash=.18
			vy=maxf(vy,1.3)
			shield=maxf(shield,.46)
			shock(origin,origin+dash_dir*5.,COLORS[1])
			arts.burst(origin+dash_dir*4.,COLORS[1],40,6.)
			for b in units:
				if not can_hit(b):continue
				var offset=pos(b)-cam.position
				if offset.dot(dash_dir)>0 and offset.dot(dash_dir)<9 and offset.cross(dash_dir).length()<3.35:
					shock(origin,pos(b),COLORS[1])
					damage(b,(160 if b.brand>0 else 84)*amp(),true)
					b.brand=3.
			sfx(533,.21)
			return
		if spell_mode=="verdict":
			if spell_next<=0:verdict()
			return
		if charge<100:
			message("DEAL DAMAGE TO CHARGE YOUR ULTIMATE")
			return
		charge=32. if variant[2] else 0.
		spell_next=0.
		if hero==0:
			spell_mode="nova"
			spell_life=4.5
			spell_spot=destination(18)
			spell_node=seal(spell_spot,Color("ff7533"))
			spell_node.scale=Vector3.ONE*6.
			stored=0.
		elif hero==1:
			spell_mode="blink"
			spell_life=11. if skills[2] else 7.
			boost=spell_life
			echoes=3
		else:
			spell_mode="verdict"
			spell_life=8.
			echoes=3
			spell_node=seal(destination(32),GOLD,1.)
			spell_node.scale=Vector3.ONE*4.6
		sfx(880,.54)
		return
	if cooldown[index]>0:return
	if index==2:
		cooldown[2]=9. if 9 in bag else 12.
		if variant[1]:cooldown[0]=0.
		if hero==0:
			shield=7. if skills[1] else 5.
			priority=shield
			hp=min(maximum,hp+35)
			message("IRON SKIN   /   BLOCK HITS TO EMPOWER Q")
		elif hero==1:
			shield=1.5
			var heal=35.
			for a in units:
				if not can_hit(a) or a.kind>=2 or pos(a).distance_to(cam.position)>16 or not clear_path(cam.position,pos(a)):continue
				shock(pos(a),origin,COLORS[1])
				heal+=28 if not skills[1] else 73
				if a.brand>0:
					heal+=36
					cooldown[0]=maxf(0.,cooldown[0]-1.5)
					a.brand=0.
					damage(a,76.*amp(),true)
				damage(a,(80 if skills[1] else 35)*amp(),true)
			hp=min(maximum,hp+heal)
			message("SIPHON   /   +%d HP"%heal)
		else:
			shield=2.
			var anchor=cam.position
			anchor.y=surface(anchor)+.155
			var zone=seal(anchor,BLUE)
			zone.scale=Vector3.ONE*6.5
			records.append([zone,6.,0.,1])
			hp=min(maximum,hp+(150 if skills[1] else 60))
			message("SANCTUARY   /   REGEN + QUICK RELOAD")
		pulse(cam.position-Vector3.UP*1.3,5.,BLUE)
		sfx(642,.42)
		return
	var radius=[13.,17.,21.][hero]+(6 if variant[0] else 0)
	var first=aim_candidate(radius,.34 if not hero else .76)
	if first==null:
		message("AIM AT AN ENEMY")
		return
	cooldown[1]=5.25 if 9 in bag else 7.
	if hero==0:
		var factor=1.+clampf((cam.position.y-1.6)*.19,0.,.68)
		var force=((180. if skills[0] else 115.)+minf(125.,priority*3.))*factor
		priority=0
		for a in units:
			if not can_hit(a) or pos(a).distance_to(cam.position)>radius or not clear_path(cam.position,pos(a)):continue
			if cam.position.direction_to(pos(a)).dot(-cam.basis.z)<.32:continue
			if a.kind<2:surge(a)
			a.brand=4.
			hit_flare(pos(a),0)
			damage(a,force*amp(),true)
		pulse(cam.position-Vector3.UP*1.28,radius,GOLD)
		message("RUPTURE   /   +35% BULLET DAMAGE")
	elif hero==1:
		var prev=origin
		var chain=[]
		for jump in 6:
			if first==null:break
			var here=pos(first)
			shock(prev,here,COLORS[1])
			chain.append(first)
			first.brand=5.
			hit_flare(here,1)
			damage(first,(145 if skills[0] else 90)*amp(),true)
			prev=here
			first=null
			var reach=9.
			for a in units:
				if not can_hit(a) or chain.has(a):continue
				var gap=pos(a).distance_to(prev)
				if gap<reach and clear_path(prev,pos(a)):
					first=a
					reach=gap
		message("CHAIN ×%d   /   E TO DRAIN MARKS"%chain.size())
	else:
		var anchor=first.node.position
		for a in units:
			if not can_hit(a) or a.node.position.distance_to(anchor)>5.5:continue
			a.brand=6.
			if a.kind<2:a.stun=2.65 if skills[0] else 1.65
			beam(pos(a)+Vector3.UP*12,pos(a),GOLD,.115)
			damage(a,82.*amp(),true)
		pulse(anchor+Vector3.UP*.08,5.5,GOLD)
		message("MARKED   /   HEADSHOTS EXTEND THE SEAL")
	sfx(482,.35)

func amp():return 1.4 if 8 in bag else 1.

func hit_flare(p,h):
	if practice:return
	for i in 7:
		var angle=i*TAU/7.+p.x
		var d=Vector3(cos(angle),sin(angle*3.)*.8,sin(angle))
		beam(p+d*.11,p+d*randf_range(.24,.57),Color("fff1ff") if h==1 else COLORS[h],.012)

func detonate():
	var power_scale=clampf(stored/390.,0.,1.)
	arts.burst(spell_spot,GOLD,95,11.)
	var damage_out=(92.+power_scale*476.+(150 if skills[2] else 0))*amp()
	for j in 4:
		pulse(spell_spot+Vector3.UP*(.1+.18*j),6.+power_scale*2,GOLD if j%2 else RED,.34+j*.06)
	for i in 12:
		var r=TAU*i/12
		var point=spell_spot+Vector3(cos(r),0,sin(r))*(2.5+power_scale*2.7)
		beam(spell_spot+Vector3.UP*.15,point+Vector3.UP*.29,Color("ff7a33"),.079)
		if i%4==0:pillar(point,Color("ff5627"),.32)
	pulse(spell_spot,6.+2.*power_scale,Color("ff9258"),.63)
	var count=0
	for a in units:
		if not can_hit(a) or a.node.position.distance_to(spell_spot)>6.+power_scale*2:continue
		count+=1
		hit_flare(pos(a),0)
		if a.kind<2:a.stun=1.3
		damage(a,damage_out,true)
	if not count:charge=100.
	message("SUNBURST    /    %d TARGETS"%count)
	sfx(99,.47)
	end_ult()

func verdict():
	if echoes<=0:return
	var p=destination(32.)
	arts.burst(p,GOLD,36,6.)
	var ring=seal(p,RED,1.)
	ring.scale=Vector3.ONE*4.6
	records.append([ring,.41,0.,0])
	echoes-=1
	spell_next=.66
	sfx(708,.24)
	if echoes<=0:end_ult()

func end_ult():
	if is_instance_valid(spell_node):spell_node.queue_free()
	spell_node=null
	spell_mode=""
	spell_life=0.
	boost=0.

func skill_tick(dt):
	arts.tick(dt)
	for a in units:a.brand=maxf(0.,a.brand-dt)
	feedback=maxf(0.,feedback-dt)
	if dead>0 and spell_mode!="":end_ult()
	if spell_mode!="":
		spell_life-=dt
		spell_next=maxf(0.,spell_next-dt)
		if spell_mode=="nova":
			for a in units:
				if can_hit(a) and a.kind<2 and a.node.position.distance_to(spell_spot)<7:
					var v=spell_spot-a.node.position
					v.y=0.
					a.node.position+=v.normalized()*dt*2.35
					a.node.position.x=clamp(a.node.position.x,a.ward*ward_x-3.22,a.ward*ward_x+3.22)
			spell_node.material_override.set_shader_parameter("charge",minf(1.,stored/390.))
			spell_node.scale=Vector3.ONE*(6.+clampf(stored/195.,0.,2.))
			if spell_next<=0:
				spell_next=.17
				for i in 8:
					var spin_angle=TAU*i/8+elapsed*2.4
					var p=spell_spot+Vector3(sin(spin_angle),.095,cos(spin_angle))*5.83
					var q=spell_spot+Vector3(sin(spin_angle+.52),.055,cos(spin_angle+.52))*3.65
					beam(p,q,Color("ff9c46"),.027)
			if spell_life<=0:detonate()
		elif spell_mode=="verdict":
			spell_node.position=destination(32.)
			if spell_life<=0:
				if echoes==3:charge=100.
				end_ult()
		elif spell_life<=0:end_ult()
	for r in records.duplicate():
		r[1]-=dt
		var anchor=r[0].position
		if r[3]==1:
			r[2]-=dt
			if r[2]<=0:
				r[2]=.5
				pulse(anchor,6.45,BLUE,.44)
				if dead<=0 and anchor.distance_to(cam.position)<6.6:
					hp=min(maximum,hp+9)
					if reload_time>0:reload_time=maxf(.01,reload_time-.32)
				for b in units:
					if b.side>0 and b.hp>0 and b.kind==0 and pos(b).distance_to(anchor)<6.6:b.hp=min(b.max,b.hp+14)
		elif r[1]<=0:
			pillar(anchor,GOLD,.95)
			pulse(anchor,4.6,GOLD)
			sfx(99,.28)
			for a in units:
				if can_hit(a) and a.node.position.distance_to(anchor)<4.6:
					var amount=132.+(58 if skills[2] else 0)
					if a.brand>0:amount*=1.8
					if a.kind<2 and a.hp<a.max*.24:amount=a.hp+300
					hit_flare(pos(a),2)
					damage(a,amount*amp(),true)
		if r[1]<=0:
			r[0].queue_free()
			records.erase(r)

func skill_ui():
	arts.draw_ui()
	if spell_mode!="" and dead<=0:
		var text=""
		match spell_mode:
			"nova":text="F   DETONATE    /    %d%% HEAT"%mini(100,int(stored/3.9))
			"blink":text="F   PHASE DASH     ×%d"%echoes
			"verdict":text="F   CALL STRIKE     ×%d"%echoes
		rect(457,495,366,33,INK)
		label(text+"   ·   %.1f s"%spell_life,457,517,15,COLORS[hero],366)
		rect(457,527,366*maxf(0.,spell_life)/[4.5,11. if skills[2] else 7.,8.][hero],3,COLORS[hero])
	if priority>0 and not hero:label("Q   +%d"%mini(125,int(priority*3)),489,602,14,GOLD,120)


func charged_hit(victim,point,dir):
	var tint=COLORS[hero]
	pulse(point,3.8 if hero%3==0 else .92,tint,.24)
	var count=0
	for other in units.duplicate():
		if other==victim or other.side>0 or other.hp<=0 or other.kind>=2:continue
		var delta=pos(other)-point
		if hero%3==0 and delta.length()>3.8:continue
		if hero%3==1 and delta.length()>8.:continue
		if hero%3==2 and (delta.dot(dir)<0 or delta.cross(dir).length()>1.55 or delta.length()>18):continue
		if not clear_path(point,pos(other)):continue
		shock(point,pos(other),tint)
		other.stun=maxf(other.stun,.36)
		damage(other,[43.,24.,100.][hero%3],true)
		count+=1
		if hero%3==1 and count>=2:break

func monster_hit(a,start,end):
	var nearest=null
	a.gem_hit=false
	a.plate_hit=-1
	for part in a.parts:
		if part.mesh is TorusMesh or not part.is_visible_in_tree():continue
		var inv=part.global_transform.affine_inverse()
		var hit_at=part.get_aabb().intersects_segment(inv*start,inv*end)
		if hit_at!=null:
			if not part.skin:
				if not part.mesh.has_meta("hit_surface"):
					var surface=TriangleMesh.new()
					surface.create_from_faces(part.mesh.get_faces())
					part.mesh.set_meta("hit_surface",surface)
				var exact=part.mesh.get_meta("hit_surface").intersect_segment(inv*start,inv*end)
				if exact.is_empty():continue
				hit_at=exact.position
			var world_hit=part.global_transform*hit_at
			if nearest==null or start.distance_squared_to(world_hit)<start.distance_squared_to(nearest):
				nearest=world_hit
				a.gem_hit=part==a.get("gem")
				a.plate_hit=part.get_meta("breakable",-1)
	return nearest

func fire():
	var powered=primed>0
	if powered:primed-=1
	fired+=1
	cooldown[3]=kit[5]/(1.28 if 1 in bag else 1.)*(.59 if boost>0 else 1.)
	recoil=1.
	var weight=[1.1,.42,2.1,.67,.76,1.3,2.45,1.73,1.55,.96,.58][hero]
	impulse+=Vector3(weight*2.7,(-1 if fired%2 else 1)*weight*.69,weight*1.65)
	muzzle.light_energy=.085
	if campaign:
		story.triumph.impact.play(self,[0,1,2,0,1,1,2,0,0,1,2][hero],1.+.022*sin(fired*2.7))
	else:sfx([170,270,95,217,154,368,81,124,111,190,244][hero],[.16,.09,.31,.14,.12,.19,.37,.25,.28,.13,.11][hero])
	if boost<=0:
		ammo-=1
		if ammo<=0:reload()
	var dir=-cam.global_basis.z
	var o=cam.position
	if hero in [5,6]:
		arts.launch(o,dir,powered)
		return
	var length=65.
	for wall in blocks:
		var cut_hit=wall.intersects_segment(o,o+dir*length)
		if cut_hit!=null:length=o.distance_to(cut_hit)
	var victim=null
	var critical=false
	for b in cover:
		var collision=AABB(b-Vector3(1.33,1,1.85),Vector3(2.66,2.04,3.7)).intersects_segment(o,o+dir*length)
		if collision!=null:length=o.distance_to(collision)
	for a in units:
		if a.side>0 or a.hp<=0:continue
		var h=[1.78,2.77,6.1,6.6][a.kind]
		var w=[.375,.54,1.62,1.83][a.kind]
		if a.ward>0:w=.717
		if a.has('beast'):
			w=(1.03 if a.kind else .81)*a.y
			h=(2.65 if a.kind else 2.1)*a.y
		if not a.kind and a.y>1.3:
			h*=1.5
			w*=1.5
		var b=AABB(a.node.position-Vector3(w,0,w),Vector3(w*2,h,w*2))
		var contact=monster_hit(a,o,o+dir*length) if a.has('parts') else b.intersects_segment(o,o+dir*length)
		if contact==null:continue
		length=o.distance_to(contact)
		victim=a
		critical=a.get("gem_hit",false) or (a.kind<2 and contact.y-a.node.position.y>h*.775)
	var muzzle_pos=gun.to_global(Vector3(0,0,[-.69,-.585,-.94,-.695,-.73,-.84,-.77,-.88,-.59,-.84,-.79][hero]))
	if zoom<.8 or hero not in [2,7]:
		beam(muzzle_pos,o+dir*length,COLORS[hero],.0045)
		for j in 4:
			beam(muzzle_pos,muzzle_pos+dir*.091+Vector3(randf_range(-.023,.023),randf_range(-.023,.023),0),GOLD,.009)
	else:
		beam(o+dir*.6-Vector3.UP*.1,o+dir*length,GOLD,.003)
	if powered:shock(muzzle_pos,o+dir*length,COLORS[hero])
	if victim:
		if victim.get("gem_hit",false):
			if not practice:arts.burst(o+dir*length,BLUE,14,4.)
		var old=victim.hp
		arts.on_hit(victim)
		if victim.brand>0 and critical and hero==2:
			victim.brand=minf(8.,victim.brand+1.6)
			cooldown[1]=maxf(0.,cooldown[1]-1.)
		damage(victim,(1.35 if (not hero or (hero==10 and zoom>.7)) and victim.brand>0 else 1.)*kit[4]*(1.7 if powered else 1.)*(1.23 if 0 in bag else 1.)*(1.65 if critical else 1.)*(1.4 if boost>0 else 1.),true,critical)
		if old>victim.hp:
			if victim.has("regalia"):trophies.hit(self,victim,old-victim.hp,o+dir*length)
			if campaign:story.triumph.hit(self,critical)
			if powered:charged_hit(victim,o+dir*length,dir)
			if hero==10 and zoom>.7 and arts.ultimate>0:
				for other in units.duplicate():
					if other==victim or not can_hit(other):continue
					var delta=pos(other)-o
					if delta.dot(dir)>length and delta.dot(dir)<65 and delta.cross(dir).length()<1.45 and clear_path(o,pos(other)):
						beam(o+dir*length,pos(other),GOLD,.027)
						damage(other,42.*amp(),true)
			if not practice:
				var point=o+dir*length
				if critical:arts.burst(point,GOLD,11,3.)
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
			if campaign:story.respawn()
			if expedition:ridge.respawn()
			shield=3.
			ammo=capacity()
			vy=0.
			dash=0.
		return
	var dir=direction()
	if is_processing():track_camera(dt)
	if 7 in bag:hp=min(maximum,hp+dt*7)
	if holds[0]>0:hp=min(maximum,hp+dt*12)
	hp=min(maximum,hp+dt*(26 if cam.position.z>25 else 6 if hurt<-4 else 0))
	player.hp=hp
	if reload_time>0:
		reload_time=max(0,reload_time-dt)
		if reload_time<=0:
			ammo=capacity()
			if wild and grove.attuned>=7.:primed=maxi(primed,1)
	zoom=lerpf(zoom,1. if Input.is_mouse_button_pressed(2) and reload_time<=0 else 0.,1-exp(-16*dt))
	var bob=visual_step*(1.-zoom*.84)
	var lateral=locomotion.dot(cam.basis.x)
	var weight=Vector2(clampf(-lateral*.0017,-.02,.02),clampf(-vy*.0028,-.028,.025))
	arm_offset=arm_offset.lerp(weight*(1.-zoom*.94),1.-exp(-dt*12.))
	recoil*=exp(-dt*[19.,24.,11.,16.,18.,13.,10.,14.,12.,18.,21.][hero])
	var stiffness=[22.,35.,14.,26.,24.,16.,12.,17.,19.,25.,32.][hero]
	var v=impulse+spring_arm*stiffness
	spring_arm=(spring_arm+v*dt)*exp(-stiffness*dt)
	impulse=(impulse-v*stiffness*dt)*exp(-stiffness*dt)
	var kick=recoil*[.96,.55,1.42,.84,.83,.44,1.66,1.21,1.29,.89,.56][hero]
	muzzle.light_energy=(.38 if primed>0 else .15)*recoil*recoil
	gun.visible=not (hero in [2,7] and zoom>.8) and (not campaign or story.triumph.fragments.is_empty())
	cam.fov=lerpf(cam.fov,wide-(wide-30. if hero in [2,7] else 22.)*zoom+(.37*rush_fx+dash*13.+clampf((locomotion.length()-8.)*.31,0.,4.))*(1.-zoom)*float(camera_roll),1-exp(-19*dt))
	var cycle=clampf(1.-reload_time/1.28,0.,1.)
	var tilt=sin(cycle*PI)
	rotor.position.z=-.066+.049*kick+.045*tilt
	rotor.rotation.x=tilt*.3 if hero in [2,7] else 0.
	var grasp=smoothstep(.04,.31,cycle)-smoothstep(.76,.985,cycle)
	var pull=smoothstep(.29,.52,cycle)-smoothstep(.6,.79,cycle)
	clip.position=socket+Vector3(-.052,-.235,.055)*pull
	clip.rotation.z=-.34*pull
	action_parts.tick(self,dt,kick,pull,tilt)
	bracer.position=wrist.lerp(clip.position+Vector3(-.022,-.025,0),grasp)+Vector3(-.036,0,0)*sin(PI*grasp)
	bracer.rotation.z=-.29*grasp
	bracer.rotation.y=-.12*grasp
	var strike=sin(clamp((1.1-melee)*4.,0.,1.)*PI)
	gun.position=.28*Vector3(.241-.153*zoom+.01*sin(walk)*bob+sway.x+arm_offset.x,-.226+.098*zoom+.007*cos(walk*2)*bob+sway.y+arm_offset.y-.26*landing+.003*sin(elapsed*3)-.026*tilt,-.49+.047*kick-.173*strike-.075*sin(vault_time/.34*PI))
	gun.position+=Vector3(spring_arm.y*.18,-.004*clampf(vy*.12,-1.,1.),spring_arm.z*.28)*(1.-zoom*.87)
	gun.rotation=Vector3(-.18,.39,-.61)*strike+spring_arm*(1.-zoom*.77)+Vector3(.071*kick,.092+.012*kick,-.55*tilt-.033*kick+arm_offset.x*2.7+.27*strike+.42*sin(vault_time/.34*PI)+low*.18)
	if hero==10:
		var lock=smoothstep(.04,.98,zoom)
		gun.rotation=gun.rotation.lerp(Vector3(.008*kick,0,0),lock)
		gun.position=gun.position.lerp(Vector3(0,-.14*.26,-.103+.002*kick),lock)
	attempt_shot(dt)

func brains(dt):
	var all=units.duplicate()
	if dead<=0:all.append(player)
	for a in units.duplicate():
		if a.hp<=0:
			if a.ward or a.has("beast"):continue
			if a.kind==1 and elapsed<a.back:continue
			if a.kind==1:spawn(-1,1,1,-32)
			units.erase(a)
			a.node.queue_free()
			continue
		a.stun-=dt
		if a.stun>0:continue
		if a.has("beast"):
			story.think(a,dt)
			continue
		if expedition and a.has("relay"):
			ridge.guard(a,dt)
			continue
		var nearest=99.
		var victim=null
		for b in all:
			if b.side==a.side or b.hp<=0:continue
			var d=pos(a).distance_to(pos(b))
			if d<nearest and d<23 and clear_path(pos(a),pos(b)):
				nearest=d
				victim=b
		if hero==4 and arts.distract(a,dt):continue
		if a.ward:
			var center=ward_x*a.ward
			var desired=Vector3(center+sin(elapsed*1.12)*2.65,0,-3.3+cos(elapsed*.92)*2.2)
			if a.ward>0:desired=Vector3(center+sin(elapsed*.88)*2.55,0,-2.8+cos(elapsed*.91)*1.44)
			if victim:
				var aim=pos(victim)-pos(a)
				a.node.rotation.y=lerp_angle(a.node.rotation.y,atan2(aim.x,aim.z),1.-exp(-dt*9.))
				if nearest>10:desired.z=clampf(victim.node.position.z,-11.,11.)
			else:a.node.rotation.y=lerp_angle(a.node.rotation.y,0.,1.-exp(-dt*2.))
			if spell_mode!="nova" or a.node.position.distance_to(spell_spot)>7:a.node.position=a.node.position.move_toward(desired,dt*(4.7 if a.ward<0 else 2.85))
			pose_guard(a,true,dt)
		elif a.kind<2:
			var moving=nearest>(13 if a.kind else [10,7,17,4][a.role])
			if a.side<0 and not a.kind and not moving and a.stun<=0:
				var lane_offset=sin(elapsed*1.94+a.lane*2.)*(.46 if a.role!=3 else .85)
				a.node.position.x=move_toward(a.node.position.x,clampf(a.lane+lane_offset,-3.22,3.22),dt*.84)
			if moving and (spell_mode!="nova" or a.side>0 or a.node.position.distance_to(spell_spot)>7):
				a.node.position.z=clamp(a.node.position.z-a.side*dt*(3.45 if a.kind else [3.1,2.95,3.2,5.6][a.role]),-41.,41.)

			if a.side>0:
				var avoid=1.-smoothstep(1.,5.,abs(cam.position.z-a.node.position.z))
				var lane=a.lane
				if abs(lane-cam.position.x)<2.65:
					lane=lerpf(lane,clamp(cam.position.x+(1 if lane>=cam.position.x else -1)*(1.96 if abs(lane)<2 else 3.17),-3.18,3.18),avoid)
				a.node.position.x=move_toward(a.node.position.x,lane,dt*4.25)
			if a.kind and spell_mode!="nova":
				var lane_x=sin(elapsed*1.37)*2.77 if elapsed>a.stun else a.node.position.x
				a.node.position.x=move_toward(a.node.position.x,lane_x,dt*3.5)
			var angle=PI if a.side==1 else 0.
			if victim:
				var offset=pos(victim)-pos(a)
				angle=atan2(offset.x,offset.z)
			a.node.rotation.y=lerp_angle(a.node.rotation.y,angle,1-exp(-12*dt))
			pose_guard(a,moving,dt)
			if a.side>0:
				var nearby=cam.position.distance_to(pos(a))
				var fade=smoothstep(1.37,2.1,nearby)
				a.node.visible=fade>.26
				
		a.cd-=dt*(1+min(1.5,elapsed/135.) if a.side<0 else 1.)
		if victim and nearest<([12,10,19,6][a.role] if not a.kind else [12,17,15,14][a.kind]) and a.cd<=0:
			if a.kind<2:
				if a.draw_time>0:
					a.draw_time-=dt
					continue
				a.action=1.
				a.draw_time=randf_range(.015,.097)
			a.cd=[1.22,.47,.72,.95][a.kind]+randf()*.12
			var end=pos(victim)
			var origin=a.node.to_global(Vector3(0,1.235,.89)) if a.kind<2 else pos(a)
			var amount=[17,16,24,21][a.kind] if a.kind else [17,20,23,26][a.role]
			if victim.node==cam:
				launch_bolt(origin,end-Vector3.UP*.31,amount,a.kind!=0 or a.role==2)
				if a.ward==1:
					a.cd=1.29
					for j in [-1,1]:launch_bolt(origin,end+Vector3(j*1.35,-.62,0),21,false)
				elif a.ward==-1:a.cd=.61
				elif a.kind==1 and volley<=0:
					volley=4.8
					for j in [-2,-1,1,2]:
						launch_bolt(origin,end+cam.basis.x*j*.72-Vector3.UP*.43,18,true)
					message("HEX VOLLEY    /    X TO PARRY")
			else:
				beam(origin,end,BLUE if a.side>0 else RED,.036)
				damage(victim,amount)
			if mode!="play":return

func _process(dt):
	if mode=="journal":
		journal.tick(self,dt)
		return
	if village:
		haven.tick(self,dt)
		return
	ticks+=1
	dt=min(dt,.06)
	if mode=="play":
		if campaign and story.reveal(dt):
			canal.sync(detail_mode)
			hud.queue_redraw()
			return
		elapsed+=dt
		if campaign:story.sail.animate(self,dt)
		if tether>0. and dead<=0:beam(gun.global_position,hook_goal,GOLD,.025)
		counter=maxf(0.,counter-dt)
		counter_cd=maxf(0.,counter_cd-dt)
		streak_time=maxf(0.,streak_time-dt)
		volley-=dt
		money+=int(elapsed*3)-int((elapsed-dt)*3)
		banner-=dt
		kill_flash=maxf(0.,kill_flash-dt)
		if not expedition and not campaign and elapsed>=wave*10:send_wave()
		for i in 4:cooldown[i]=max(0.,cooldown[i]-dt*(1.+.18*story.duel.relics[2] if campaign and i==0 else 1.))
		shield=max(0.,shield-dt)
		boost=max(0.,boost-dt)
		hurt-=dt
		notice-=dt
		hit-=dt
		update_player(dt)
		lane_tick(dt)
		skill_tick(dt)
		if mode=="play":
			brains(dt)
			advance_bolts(dt)
	if mode=="over":
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		mode="summary"
	canal.sync(not expedition and detail_mode and mode=="play")
	hud.queue_redraw()
	if test and not practice:run_test()

var font=SystemFont.new()
var heading=SystemFont.new()

func label(t,x,y,size,color=CREAM,width=0,title=false):
	if attack_label=="A" and t is String and "Q" in t:t=key_pattern.sub(t,attack_label,true)
	var f=heading if title else font
	var align=HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT
	hud.draw_string(f,Vector2(x+1,y+2),str(t),align,width if width else -1,size,Color(0,0,0,.4))
	hud.draw_string(f,Vector2(x,y),str(t),align,width if width else -1,size,color)

func rect(x,y,w,h,c):hud.draw_rect(Rect2(x,y,w,h),c)

var glyphs
func plate(x,y,w,h,tint,edge=8.):
	var pts=PackedVector2Array([Vector2(x+edge,y),Vector2(x+w-edge,y),Vector2(x+w,y+edge),Vector2(x+w,y+h-edge),Vector2(x+w-edge,y+h),Vector2(x+edge,y+h),Vector2(x,y+h-edge),Vector2(x,y+edge)])
	hud.draw_colored_polygon(pts,tint)
	pts.append(pts[0])
	hud.draw_polyline(pts,Color("d9b17c81"),1.,true)

func ability_icon(c,id,col):
	var paths=[
		[[-14,-8,5,-8,5,4,-14,4,-14,-8],[5,-4,18,-4],[-4,4,-12,16],[-4,4,4,16]],
		[[-14,-13,-14,3,-8,12,8,12,14,3,14,-13],[8,-13,8,2,4,6,-4,6,-8,2,-8,-13]],
		[[-16,11,-16,1,-7,-6,-7,1,2,-6,2,1,11,-6,11,-15,16,-15,16,11,-16,11]],
		[[-16,-12,0,-6,0,12,-10,5,-16,-12],[16,-12,5,-8,5,9,12,4,16,-12]],
		[[0,-12,-15,0,0,12,0,-12],[15,-12,2,0,15,12,15,-12]],
		[[-14,-14,14,-14,-11,14,11,14,-14,-14]],
		[[0,15,0,-14],[-15,-7,0,4,15,-7],[-12,5,0,13,12,5]],
		[[-14,-6,-7,-13,0,-7,7,-13,14,-6,0,14,-14,-6]],
		[[0,16,-15,1,-12,-11,0,1,12,-11,15,1,0,16],[0,1,0,-16]],
		[[-9,9,-12,-3,-4,-11,8,-8,12,3,5,12,-9,9],[7,-9,13,-15,18,-12]],
		[[-14,11,0,-8,14,11],[-12,0,0,-16,12,0]],
		[[0,16,-11,8,-15,-6,-6,-1,2,-16,13,0,11,10,0,16],[0,16,0,3]],
		[[-16,12,-12,-9,-5,9,0,-16,6,9,12,-9,16,12,-16,12]],
		[[-17,-9,14,-9,6,-2,-10,-2],[-16,6,6,6,0,12,-11,12]],
		[[0,-17,0,17],[-15,-9,15,9],[-15,9,15,-9],[-6,-12,0,-7,6,-12],[-6,12,0,7,6,12]],
		[[-16,0,0,-11,16,0,0,11,-16,0],[-8,-15,8,15],[8,-15,-8,15]],
		[[-14,-12,0,0,-14,12],[0,-12,14,0,0,12]],
		[[-16,0,-8,-8,9,-9,16,0,9,9,-8,8,-16,0],[0,-16,0,16]],
		[[-15,7,0,-7,15,7],[-15,-4,0,-17,15,-4],[0,-7,0,16]],
		[[-10,16,-10,-15,14,-11,6,-5,14,1,-10,4]],
		[[-15,-13,-15,4,0,16,15,4,15,-13,0,-7,-15,-13],[0,-7,0,16]]]
	if id>=21:
		hud.draw_arc(c,14,0,TAU,32,col,2,true)
		for j in (id-19):
			var dir=Vector2.UP.rotated(j*TAU/(id-19))
			hud.draw_line(c+dir*6,c+dir*18,col,2,true)
		return
	for path in paths[id]:
		var points=PackedVector2Array()
		for n in range(0,path.size(),2):points.append(c+Vector2(path[n],path[n+1]))
		hud.draw_polyline(points,col,2.6,true)

func draw_hud():
	if mode=="village_map":
		haven.plan.draw(self)
		return
	if mode=="journal":
		journal.draw(self)
		return
	if village and mode=="play":
		haven.draw(self)
		return
	if campaign and mode=="chart":
		story.chart.draw(story)
		return
	if campaign and mode=="play" and not story.triumph.fragments.is_empty():
		if not clean_view:story.triumph.ui(self)
		return
	if campaign and story.cinema>0:
		story.title_card()
		return
	if hero==10 and mode=="play" and zoom>.7:
		var sight=Vector2(640,360)
		var red=Color("ff351c")
		hud.draw_arc(sight,17,0,TAU,64,red,1.3,true)
		hud.draw_circle(sight,1.55,red)
		for j in 4:
			var dir=Vector2.RIGHT.rotated(j*PI*.5)
			hud.draw_line(sight+dir*15,sight+dir*22,red,1.6,true)
	if clean_view and mode=="play":return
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
			label("C   Slide      R   Reload      V   Melee      B   Shop",70,373,16)
			label("Hold Space at a ledge to mantle. Dash in the air.",70,403,17)
			label("X   Parry bolts    /    R again in green   Charged shots",70,430,17)
			plate(702,228,448,254,INK)
			label("F8    Hide HUD",740,510,15,GOLD)
			label("HANDLING",733,266,21,GOLD)
			label("←  →     Mouse sensitivity       %.1f ×"%sens,733,307,18)
			label("↑   ↓      Vertical field of view    %d°"%int(wide),733,348,18)
			label("F6         Camera movement     "+("ON" if camera_roll else "OFF"),733,389,18)
			label("F7         Render preset              "+("DETAIL" if detail_mode else "SPEED"),733,430,18)
		rect(68,494,397,62,BLUE.lightened(.3) if Rect2(68,494,397,62).has_point(hud.get_local_mouse_position()) else BLUE)
		label("ENTER THE ROW" if mode=="select" else "RESUME",91,533,18,INK)
		label("→",402,534,25,INK)
		label("WASD / ZQSD   Move     SPACE ×2   Jump     SHIFT   Dash",70,595,14)
		label("LMB / Ctrl   Fire     RMB   Focus     ESC   Pause     F11   Fullscreen",70,622,14)
		return
	if hero in [2,7] and zoom>.8:
		var sight=Vector2(640,360)
		hud.draw_arc(sight,564,0,TAU,164,Color("080914eb"),520,true)
		hud.draw_arc(sight,305,0,TAU,128,GOLD,2,true)
		for j in 4:
			var dir=Vector2.RIGHT.rotated(j*PI/2)
			hud.draw_line(sight+dir*27,sight+dir*305,INK,2)
			for k in range(1,10):
				var center=sight+dir*30*k
				hud.draw_line(center-dir.orthogonal()*6,center+dir.orthogonal()*6,INK,2)
	for j in jet_max:
		rect(642-jet_max*17+j*34,405,30,3,INK)
		rect(642-jet_max*17+j*34,405,30*(1. if jets>j else fuel_clock/2.6 if jets==j else 0.),3,BLUE)
	lane_ui()
	skill_ui()
	if hurt>0 or shield>0:
		for i in 28:
			var c=RED if hurt>0 else BLUE
			c.a=.15*(1-i/28.)*(hurt/.27 if hurt>0 else .45)
			hud.draw_rect(Rect2(i*3,i*3,1280-i*6,720-i*6),c,false,3)
	var taken=[]
	for kind in [1,2,3,0]:
		for a in units:
			if a.kind!=kind or a.hp<=0 or a.side>0 or a.has('parts') or not a.node.visible:continue
			var d=cam.position.distance_to(pos(a))
			if kind>=2 and (target(-1)!=a or abs(cam.position.x)>10.4):continue
			if kind<2 and (d>26 or not clear_path(cam.position,pos(a))):continue
			var top=a.node.position+Vector3.UP*(6.9 if kind>=2 else a.y*(2.88 if kind==1 else 2.)+.28)
			if cam.is_position_behind(top):continue
			var p=cam.unproject_position(top)
			if p.y<168:p.y=168 if d>4.5 else (135 if notice<=0 else 163)
			var width=103 if kind else 52
			var area=Rect2(p.x-width/2-3,p.y-22,width+6,32)
			if kind>=2 and taken.any(func(r):return area.intersects(r)):
				p.y+=36
				area.position.y+=36
			if taken.any(func(r):return area.intersects(r)):continue
			taken.append(area)
			rect(p.x-width/2-2,p.y-2,width+4,9,INK)
			rect(p.x-width/2,p.y,width*a.hp/a.max,5,RED)
			if a.brand>0:label("◆",p.x+width*.5+3,p.y+6,18,COLORS[hero])
			if kind and not a.has("beast"):label(("HEX" if not a.ward else ("ORACLE" if a.ward<0 else "KILN")) if kind==1 else ("SPIRE" if kind==2 else "HEART")+" · %d m"%roundi(d),p.x-70,p.y-7,14,CREAM,140)
	for a in numbers.duplicate():
		var age=elapsed-a[2]
		if age>.57:numbers.erase(a)
		elif not cam.is_position_behind(a[0]):
			var q=cam.unproject_position(a[0])
			label(a[1],q.x+18+age*40,q.y-age*117,22 if a[3] else 16,GOLD if a[3] else CREAM)
	for j in (0 if hero==10 and zoom>.6 else 4):
		var axis=Vector2.RIGHT.rotated(j*PI/2+(PI/4 if hit>0 else 0))
		hud.draw_line(Vector2(640,360)+axis*5,Vector2(640,360)+axis*16,INK,5,true)
		hud.draw_line(Vector2(640,360)+axis*6,Vector2(640,360)+axis*14,RED if hit>0 else Color.WHITE,2.5,true)
	plate(417,16,446,52,INK,16.)
	if campaign:
		label(story.PLACES[story.chapter],420,47,14,GOLD,165)
		label("%02d   /   15"%mini(15,story.chapter*3+story.index+1),704,47,15,BLUE,142)
	if expedition:
		label("SKYLINE",427,48,16,BLUE,142)
		label("%d m   ALT"%roundi(cam.position.y),708,48,15,GOLD,138)
	for side in [1,-1]:
		var a=target(side)
		if a:
			var x=430 if side==1 else 698
			var col=BLUE if side==1 else RED
			label(("SPIRE   " if a.kind==2 else "HEART   ")+str(ceili(a.hp)),x,46,16,col,152)
			rect(x,55,152*a.hp/a.max,3,col)
	label("%d:%02d"%[int(elapsed/60),int(elapsed)%60],591,50,21,CREAM,98)
	if notice>0 and not (campaign and story.seen and story.boss.action in ["coil","rush","dive"]):
		var wide=font.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+32
		var tip_y=202 if campaign else 104
		rect(640-wide/2,tip_y,wide,29,INK)
		label(tip,340,tip_y+21,16,GOLD,600)
	if reload_time>0:
		plate(538,396,204,44,INK)
		label("RELOADING" if reload_attempt else "R   /   TIME RELOAD",538,415,13,CREAM,204)
		rect(551,423,178,6,Color("574758"))
		if not reload_attempt:rect(551+178*.63/1.28,423,178*.26/1.28,6,BLUE)
		rect(551+178*(1.-reload_time/1.28),420,3,12,GOLD)
	if counter>0:
		hud.draw_arc(Vector2(640,360),53,-PI*.5,TAU*counter/.38-PI*.5,48,BLUE,4,true)
	plate(1054,574,197,33,INK)
	label("G   "+("Grappin" if hook_cd<=0 else "%.1f s"%hook_cd),1054,596,13,GOLD if hook_cd<=0 else CREAM,98)
	rect(1152,582,1,16,Color("827562"))
	label("X   "+("Riposte" if counter_cd<=0 else "%.1f s"%counter_cd),1153,596,13,BLUE if counter_cd<=0 else CREAM,98)
	if primed>0:label(["BLAST","ARC","PIERCE"][hero%3]+"   x%d"%primed,1050,553,16,GOLD,202)
	if streak_time>0 and streak>1 and (not campaign or story.seen):
		label("CHAIN   x%d"%streak,1051,156,18,GOLD,201)
		rect(1091,164,120*streak_time/4.,3,GOLD)
	if shield>0 or boost>0:label("WARD  %.1f"%shield if shield>0 else "OVERDRIVE  %.1f"%boost,490,597,16,BLUE,300)
	plate(26,614,316,72,INK)
	portrait(hero,Rect2(32,620,60,60),true)
	plate(26,20,181,42,INK)
	label("◆  %d"%money,40,47,19,GOLD)
	label("B   ACHAT" if campaign else "B   SHOP",125,46,14,BLUE)
	if tokens>0:label("%d PTS"%tokens,31,187 if campaign else 96,14,GOLD)
	if banner>0:label("+%d CROWNS"%banked,30,207 if campaign else 123,15,GOLD)
	for i in bag.size():icon(bag[i],30+43*i,562,38)
	label(kit[0]+"   /   "+str(rank),106,646,17,CREAM)
	label(ceili(hp),246,647,26,BLUE,90)
	rect(106,657,220,12,Color("524359"))
	rect(106,657,220*hp/maximum,12,BLUE)
	for i in range(50,int(maximum),50):rect(106+220*i/maximum,657,2,12,INK)
	for i in 4:
		var x=482+104*i
		var amount=clampf([1.-cooldown[0]/2.15,1.-cooldown[1]/7,1.-cooldown[2]/12,charge/100][i],0.,1.)
		var key=["SHIFT","Q","E","F"][i]
		var active=i==3 and (spell_mode!="" or arts.ultimate>0)
		if active:amount=1.
		var col=GOLD if i==3 else COLORS[hero]
		var center=Vector2(x,646)
		var radius=37. if i==3 else 32.
		hud.draw_circle(center,radius+4,Color("100e21f5"),true,-1,true)
		hud.draw_arc(center,radius,0,TAU,64,Color("51485c"),3,true)
		hud.draw_arc(center,radius,-PI/2,-PI/2+TAU*amount,64,col,3,true)
		var tone=col if amount>=1 and not active else Color("ffffff3b")
		if hero>=3 and i:ability_icon(center,(hero-3)*3+i-1,tone)
		else:
			var sym=0 if not i else hero*3+i
			hud.draw_texture_rect_region(glyphs,Rect2(x-26,620,52,52),Rect2(128*sym,0,128,128),tone)
		if amount<1 or active:
			var txt="%d%%"%charge if i==3 else "%.1f"%cooldown[i]
			if active:txt="%.1f"%arts.ultimate if arts.ultimate>0 else ("%d%%"%mini(100,int(stored/3.9)) if spell_mode=="nova" else "×%d"%echoes)
			label(txt,x-34,652,18,CREAM,68)
		plate(x-24,673,48,21,Color("100e21"),4.)
		label(key,x-24,689,13,CREAM,48)
	plate(1054,617,197,69,INK)
	label(kit[1],1067,640,14,GOLD)
	label("%02d"%ammo,1067,674,32,RED if ammo<4 else CREAM)
	label("/  %02d"%capacity(),1118,673,16,CREAM)
	for i in 10:rect(1174+i*6,651,4,22,BLUE if ammo*10>capacity()*i else Color("51485c"))
	if dead>0:
		rect(0,0,1280,720,Color("120f2290"))
		label("RETURNING IN  %d"%ceili(dead),340,370,32,CREAM,600)

func run_test():
	if ticks in [4,12,80,110,115,81,104,120,125,129,140,147,166,169,170,208,213,225,232,233,269,290]:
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
			if a.kind==1 and not a.ward:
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
	if ticks==215:
		mode="select"
		hero=0
		kit=HEROES[0]
		play()
		cam.position=Vector3(0,1.55,-4)
		warp_camera()
		charge=100.
		power(3)
	if ticks==230:power(3)
	if ticks==250:
		mode="select"
		hero=2
		kit=HEROES[2]
		play()
		cam.position=Vector3(0,1.55,-3)
		warp_camera()
		charge=100.
		power(3)
	if ticks==264:power(3)
	if ticks==305:get_tree().quit()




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
const ROLES=["VANGUARD","DUELIST","MARKSMAN","ENGINEER","INFILTRATOR","BOTANIST","FIREBRAND","CONTROLLER","CLOCKMAKER","COMMANDER","RIFLEMAN"]
const COLORS=[Color("69e5d6"),Color("c49aff"),Color("ffbf70"),Color("e69459"),Color("92bbeb"),Color("afd987"),Color("ff995d"),Color("a6e2eb"),Color("eac279"),Color("e28180"),Color("e6c692")]
const LORE=["Former prizefighter. Now the last warden of the furnace.","A courier who learned to outrun her own ghost.","A disgraced bell keeper hunting the voice beneath the city.","A railway fitter who turns scrap into a firing line.","A former stage double with a stolen second life.","A field surgeon cultivating the city's last seeds.","A rescue captain who marks a way through the blaze.","A polar scout who turns open streets into cover.","A watchmaker who built a miniature solar system.","An exiled officer rebuilding her company in the ruins.","A rooftop scout who marks targets through a holographic sight."]
const MOVES=[
	["Cone blast. Jump first for up to +68%.","Block 81% and store power for Q.","Pull foes in. Shoot to heat, F to burst."],
	["Arc between 6 foes, leaving marks.","Drain marks to heal and recharge Q.","Rapid fire + 3 phase dashes with F."],
	["Area stun. Headshots prolong marks.","Healing circle with rapid reloads.","Aim + F for 3 strikes. Marks amplify."],
	["Auto turret tracks targets for 10s.","Mine pulls foes into turret range.","Deploy a rotating siege battery."],
	["Leave a decoy that draws enemy fire.","Return to your position and health 3s ago.","Stop enemy fire and movement in a dome."],
	["Root enemies in a patch of thorns.","Leech health from rooted enemies.","Grow a grove that heals allies and binds foes."],
	["Lob a bomb that leaves burning ground.","Rocket jump and slam on landing.","Send a wave of fire down the lane."],
	["Raise a wall to intercept enemy bolts.","Dash and leave a freezing trail.","Freeze a district. Shoot ice to shatter it."],
	["Orbiting weights strike nearby enemies.","Refresh dash and accelerate your weapon.","Orbit three moons and rain meteors."],
	["Call a scout to the central lane.","Plant a flag that repairs nearby allies.","Lead a reinforced assault with heavy troops."],["Mark visible foes. ADS hits gain 35%.","Refill magazine and both air boosts.","Aimed hits punch through the enemy line."]]
const TALENTS=[["+65 damage","+2 s ward","+150 damage"],["+55 damage","+45 drain","+4 s duration"],["+1 s stun","+90 healing","+175 damage"],["-30% cooldown","-30% cooldown","+40% duration"],["-30% cooldown","-30% cooldown","+40% duration"],["-30% cooldown","-30% cooldown","+40% duration"],["-30% cooldown","-30% cooldown","+40% duration"],["-30% cooldown","-30% cooldown","+40% duration"],["-30% cooldown","-30% cooldown","+40% duration"],["-30% cooldown","-30% cooldown","+40% duration"],["-30% cooldown","-30% cooldown","+40% duration"]]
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
	if village:haven.save(self)
	stop_shooting()
	mode="play"
	click_lock=Input.is_mouse_button_pressed(1)
	if not test:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func shop_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode==KEY_B or e.keycode==KEY_ESCAPE:close_market()
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		if Rect2(1045,523,154,56).has_point(e.position):
			if jet_max==3:recent="Flight kit equipped"
			elif money<450:recent="Need %d more crowns"%(450-money)
			else:
				money-=450
				jet_max=3
				jets=3
				recent="Third boost ready"
			return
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
	var size=roster.get_size()/Vector2(5,2)
	var src=Rect2(Vector2(i%5,i/5)*size+Vector2(2,2),size-Vector2(4,4))
	if i==10:src=Rect2(Vector2.ZERO,pilot.get_size())
	var ratio=dest.size.x/dest.size.y
	if ratio>src.size.x/src.size.y:
		src.position.y+=(src.size.y-src.size.x/ratio)*.28
		src.size.y=src.size.x/ratio
	else:
		src.position.x+=(src.size.x-src.size.y*ratio)*.5
		src.size.x=src.size.y*ratio
	hud.draw_texture_rect_region(pilot if i==10 else roster,dest,src)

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
			label(("✓ " if chosen else "")+([[("+4 s orbit" if hero==8 else "Call two scouts" if hero==9 else "+4 m range" if hero==7 else "+6 m range"),"Reset dash","Keep 32% charge"][i],TALENTS[hero][i]][1-branch]),x,559+45*i,14,col)
	rect(1045,523,154,56,GOLD if jet_max==2 else BLUE)
	label("BOOST III  /  450" if jet_max==2 else "BOOST III   ✓",1045,558,15,INK,154)
	rect(1045,592,154,56,BLUE)
	label("B   /   BACK",1045,627,16,INK,154)

func switch_sky():
	get_tree().set_meta("village",false)
	get_tree().set_meta("story",false)
	get_tree().set_meta("expedition",not expedition)
	get_tree().set_meta("grove",true)
	get_tree().set_meta("choice",[hero,level_setting])
	get_tree().reload_current_scene()

func change_map():
	get_tree().set_meta("village",false)
	get_tree().set_meta("story",false)
	get_tree().set_meta("expedition",false)
	get_tree().set_meta("grove",not wild)
	get_tree().set_meta("choice",[hero,level_setting])
	get_tree().reload_current_scene()

func cast_rect(i):return Rect2(491+126*(i%6)+(63 if i>=6 else 0),69+275*(i/6),118,260)

func roster_draw():
	rect(0,0,1280,720,Color("0c0f19"))
	var mouse=hud.get_local_mouse_position()
	var accent=COLORS[hero]
	for i in 11:
		var r=cast_rect(i)
		var selected=hero==i
		var over=r.has_point(mouse)
		portrait(i,Rect2(r.position,Vector2(118,198)))
		for j in 42:rect(r.position.x,r.position.y+156+j,118,1,Color(.047,.059,.098,j/41.))
		if not selected: hud.draw_rect(r,Color(0,0,0,.1 if over else .38))
		outline(r,COLORS[i] if selected or over else Color("393746"),2 if selected else 1)
		if selected:rect(r.position.x,r.position.y,118,4,accent)
		label(HEROES[i][0],r.position.x,r.position.y+218,18,CREAM,118,true)
		label(ROLES[i],r.position.x,r.position.y+243,11,COLORS[i],118)
		rect(r.position.x+5,r.position.y+8,23,23,INK)
		label("K" if i==10 else str((i+1)%10),r.position.x+5,r.position.y+25,13,CREAM,23)
	label("V E S P E R    /    "+(story.PLACES[story.chapter] if campaign else "SKYLINE" if expedition else "VERDANT HOLLOW" if wild else "AFTER RAIN"),51,77,14,GOLD)
	label(kit[0].capitalize(),45,169,85,CREAM,0,true)
	label(ROLES[hero]+"    /    "+str(kit[2])+" HP    /    "+kit[1].to_upper(),52,209,15,accent)
	hud.draw_multiline_string(game_font,Vector2(52,246),LORE[hero],HORIZONTAL_ALIGNMENT_LEFT,412,18,-1,CREAM)
	for i in 3:
		var y=319+72*i
		outline(Rect2(54,y,42,42),accent)
		label(["Q","E","F"][i],54,y+28,19,accent,42)
		label(kit[6+i],113,y+14,17,CREAM)
		label(MOVES[hero][i],113,y+38,14,Color("c1c3d0"))
	for j in 3:
		rect(52+j*136,523,126,29,Color("38414a") if j==level_setting else INK)
		label(["STORY","STANDARD","NIGHTMARE"][j],52+j*136,543,13,accent if j==level_setting else Color("a6a1a1"),126)
	var key=kit[0]+str(level_setting)+("_sky" if expedition else "_grove" if wild else "")
	label("PERSONAL BEST    /    "+(str(progress.get_value(key,"best",0))+" s" if progress.has_section(key) else "—")+"      •      %d WINS"%progress.get_value(key,"wins",0),52,692,12,GOLD)
	rect(52,559,400,62,accent.lightened(.16) if Rect2(52,559,400,62).has_point(mouse) else accent)
	label("CAMPAGNE   /   CHAPITRE %02d"%(story.chapter+1) if campaign else "ENTER SKYLINE" if expedition else "ENTER VERDANT HOLLOW" if wild else "ENTER CROSSROADS",73,598,18,INK)
	label("→",395,598,26,INK)
	rect(52,628,400,40,GOLD.lightened(.22) if SHOP_BUTTON.has_point(mouse) else GOLD)
	label("B   /   SHOP   ·   LE REFUGE",52,654,16,INK,400)
	plate(491,614,752,32,INK)
	label("M   /   CAMPAGNE       •       P   /   REPRENDRE       •       J   /   SKYLINE" if progress.has_section_key("story","checkpoint") else "M    /    CAMPAGNE      •      5 QUARTIERS     /     15 BOSS                  J    /    SKYLINE",491,635,14,GOLD,752)
	label("1 – 0 / K   Héros      Entrée   Jouer      Tab   Cartes",497,680,15,Color("b1adbc"))
	plate(1011,652,232,42,Color("31404a") if journal.BUTTON.has_point(mouse) else INK)
	label("N    /    BESTIAIRE",1011,679,16,GOLD,232)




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
	if expedition:return ridge.ROUTE[ridge.checkpoint].y
	if wild:return 0.
	return 2.49*clampf((19.5-abs(p.z))/6.,0.,1.) if abs(p.x)>7.32 and abs(p.x)<10.55 else 0.

func setup_lane():
	if expedition or campaign or village:return
	if not wild:tailor.district(self)
	for sign_x in [-1,1]:
		var orb=from_blender("Tithe" if sign_x<0 else "Chalice",self)
		orb.position=Vector3(sign_x*8.95,3.54,0)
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
		if abs(p.x-a.ward*ward_x)<3.42 and abs(p.z)<40:a.node.position=p
	a.stun=.62

var plasma_mat
func shock(a,b,c):
	if practice:return
	if not plasma_mat:
		plasma_mat=ShaderMaterial.new()
		plasma_mat.shader=load("res://plasma.gdshader")
	var ribbon=SurfaceTool.new()
	ribbon.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous=a
	var n=clampi(int(a.distance_to(b)*4.),6,24)
	for i in n:
		var next=a.lerp(b,(i+1.)/n)
		if i<n-1:next+=Vector3(randf_range(-.094,.094),randf_range(-.128,.128),randf_range(-.067,.067))
		stroke(ribbon,previous,next,.104)
		if i%6==3:
			var tip=next+Vector3(randf_range(-.36,.36),randf_range(-.27,.27),.14)
			stroke(ribbon,next,tip,.044)
			stroke(ribbon,tip,tip+(next-previous)*.85,.024)
		previous=next
	var arc=MeshInstance3D.new()
	arc.mesh=ribbon.commit()
	arc.material_override=plasma_mat
	arc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(arc)
	var tween=arc.create_tween()
	tween.tween_method(func(t):arc.set_instance_shader_parameter("strength",t),1.,0.,.26)
	tween.tween_callback(arc.queue_free)

func stroke(mesh,a,b,r):
	var span=(a-b).cross(cam.position-b).normalized()*r
	for v in [a-span,a+span,b+span,b+span,b-span,a-span]:
		mesh.set_uv(Vector2(.5+(.5 if (v-a).dot(span)>0 else -.5),0.))
		mesh.add_vertex(v)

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
	if campaign:
		melee=maxf(0.,melee-dt)
		story.tick(dt)
		return
	if expedition:
		melee=maxf(0.,melee-dt)
		ridge.tick(dt)
		return
	ward_tick(dt)
	if wild:grove.travel(dt)
	bell_tick(dt)
	melee=maxf(0,melee-dt)
	for i in 2:
		flags[i]=maxf(0,flags[i]-dt)
		var crystal=pickups[i][0]
		var halo=pickups[i][1]
		crystal.visible=flags[i]<=0
		halo.visible=crystal.visible
		crystal.rotation.y=.27*sin(elapsed*1.62)+(.54 if i==0 else -.54)
		crystal.position.y=(1.34 if wild else 3.59)+sin(elapsed*3.)*.085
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
			if a.ward or a.kind!=1 or a.side>0 or a.hp<=0 or a.stun>0 or pos(a).distance_to(cam.position)>21:continue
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
	if campaign:
		story.ui()
		return
	if expedition:
		ridge.ui()
		return
	hunt_ui()
	city_map()
	plate(1048,20,206,62,INK)
	label("NEXT   /   "+WAVE_NAMES[wave%4],1048,43,13,GOLD,206)
	rect(1060,57,180,4,Color("483a42"))
	rect(1060,57,180*clamp((elapsed-(wave-1)*10)/10.,0.,1.),4,BLUE)
	label("WAVE  %02d    ·    %d s"%[wave,ceili(10*wave-elapsed)],1048,76,12,CREAM,206)
	var objective=target(-1)
	if objective:
		var ally=escort(objective)!=null or holds[1]>0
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
		if pt.x<225 or pt.x>1215 or pt.y<140 or pt.y>510:continue
		rect(pt.x-62,pt.y-17,124,23,INK)
		label((["BANK +285","RESTORE"][i] if flags[i]<=0 else "%ds"%ceili(flags[i])),pt.x-62,pt.y,13,GOLD if not i else BLUE,124)
	if abs(cam.position.x)<10. and elapsed<1 and notice<=0 and spell_mode=="" and hurt<0 and fired==0:
		rect(417,530,446,29,INK)
		label("SPACE ×2   JUMP     /     C   SLIDE     /     HOLD SPACE   VAULT",417,550,14,CREAM,446)
	for i in 4:rect(106+55*i,675,51,3,BLUE if points>i else Color("52445b"))
	if melee>0:label("MELEE  %.1f"%melee,540,470,14,CREAM,200)
	if rank>=8:rect(106,675,220,3,GOLD)
	if level_setting==2:label("NIGHTMARE",1050,107,13,RED,200)

func punch():
	if melee>0:return
	melee=1.1
	if campaign and not motor.is_on_floor() and motor.position.y>2.:
		story.duel.plunge(self)
		return
	sfx(134,.17)
	recoil=1.9
	for a in units:
		if campaign and a.has("beast") and a.hp>0:
			var surface=monster_hit(a,cam.position,cam.position-cam.global_basis.z*3.3) if a.has("parts") else null
			var contact=surface if surface!=null else a.node.position+Vector3.UP*clampf(cam.position.y-a.node.position.y,.3,a.y*1.6)
			var delta=contact-cam.position
			if delta.length()>3.3+minf(a.y*.65,3.) or (delta.length()>1. and delta.normalized().dot(-cam.basis.z)<.33):continue
			if not clear_path(cam.position,contact):continue
			var point=surface if surface!=null else cam.position+delta*.62
			var previous_hp=a.hp
			damage(a,185 if a.kind else 145,true)
			if surface!=null:trophies.hit(self,a,(previous_hp-a.hp)*1.5,point)
			if not a.kind:a.stun=.82
			pulse(point,1.15,GOLD,.17)
			impulse+=Vector3(-.84,.53,.74)
			if not a.get("impaired",false) or story.duel.exposed<=0:story.duel.verdict(self,"FRAPPE",GOLD)
			sfx(82,.16)
		elif a.side<0 and a.kind<2 and a.hp>0 and pos(a).distance_to(cam.position)<3.65 and cam.position.direction_to(pos(a)).dot(-cam.basis.z)>.4:
			surge(a)
			damage(a,110,true)
			pulse(pos(a),1.55,GOLD,.14)

func archive(win):
	if test or practice:return
	var key=kit[0]+str(level_setting)+("_sky" if expedition else "_grove" if wild else "")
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
	m.roughness=.95
	m.metallic_specular=0.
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
	label(("VERDANT HOLLOW     /     " if wild else "CROSSROADS     /     ")+["STORY","STANDARD","NIGHTMARE"][level_setting],571,105,14,GOLD)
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

var rotor
var bracer
var clip
var wrist
var socket
var library={}

func field_material(m):
	var b=ShaderMaterial.new()
	b.resource_name=m.resource_name
	b.shader=preload("res://field.gdshader")
	var soft=m.metallic<.14
	var walnut="Walnut" in m.resource_name
	var fabric=art.maps("wood_table_001" if walnut else ("fabric_pattern_07" if "Cloth" in m.resource_name or "Satin" in m.resource_name else "brown_leather"))
	var steel=art.maps("metal_plate_02")
	b.set_shader_parameter("pigment",m.albedo_color)
	b.set_shader_parameter("metal",m.metallic)
	b.set_shader_parameter("fabric",float(soft))
	b.set_shader_parameter("timber",float("Walnut" in m.resource_name))
	b.set_shader_parameter("patina",steel[2])
	b.set_shader_parameter("grain",fabric[2])
	b.set_shader_parameter("relief",fabric[1] if soft or walnut else steel[1])
	if m.emission_enabled:b.set_shader_parameter("flame",m.emission*m.emission_energy_multiplier)
	return b

func from_blender(id,parent):
	if not library.has(id):
		var loader=GLTFDocument.new()
		var data=GLTFState.new()
		var err=loader.append_from_file("res://models/"+id+".glb",data)
		assert(err==OK)
		var root=loader.generate_scene(data)
		for piece in root.find_children("*","MeshInstance3D",true,false):
			for i in piece.mesh.get_surface_count():
				var m=piece.mesh.surface_get_material(i)
				if not m:continue
				if id.begins_with("Field") or id in ["Ranger","Runner","Marshal"]:
					piece.mesh.surface_set_material(i,field_material(m))
					continue
				if ("iron" in m.resource_name or "steel" in m.resource_name) and id in ["Oracle","Marshal","Kiln","Ranger","Runner","CableCar","Dynamos","Rook","Wisp","Vicar"]:
					m.albedo_texture=art.maps("metal_plate_02")[0]
					m.albedo_color=m.albedo_color.lightened(.21)
				if id in ["Oracle","Marshal","Kiln","Ranger","Runner"]:
					m.rim_enabled=true
					m.rim=.24
					m.rim_tint=.43
					if "silk" in m.resource_name or "Uniform" in m.resource_name:
						m.normal_enabled=true
						m.normal_texture=art.maps("brown_leather")[1]
						m.normal_scale=.45
						m.roughness=.74
						m.uv1_scale=Vector3.ONE*1.3
				if "leather" in m.resource_name or "calfskin" in m.resource_name or "velvet" in m.resource_name:
					art.surface(m,"brown_leather",Vector3.ONE,.94,.46)
					m.albedo_color=m.albedo_color.lightened(.18)
				elif m.metallic>.4:
					var tex=art.maps("metal_plate_02")
					m.normal_enabled=true
					m.normal_texture=tex[1]
					m.normal_scale=.19
					m.roughness_texture=tex[2]
					m.roughness=maxf(.56,m.roughness)
					m.metallic*=.83
					m.uv1_scale=Vector3.ONE*.43
				piece.mesh.surface_set_material(i,paint(m,id))
		var packed=PackedScene.new()
		packed.pack(root)
		root.free()
		library[id]=packed
	var instance=library[id].instantiate()
	parent.add_child(instance)
	return instance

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
	if expedition:return
	if wild:
		if village:haven.town.river.banks(self)
		else:solid(Vector3(0,-.5,0),Vector3(644,1,644) if campaign else Vector3(200,1,188))
		for p in cover:solid(p,Vector3(2.78,2.1,3.8))
		for k in [-1,1]:
			if campaign:
				solid(Vector3(320*k,25,0),Vector3(1,60,644))
				solid(Vector3(0,25,320*k),Vector3(644,60,1))
				continue
			solid(Vector3(98*k,6,0),Vector3(1,18,190))
			solid(Vector3(0,6,92*k),Vector3(200,18,1))
			if village:continue
			var circle=hoop(Vector3(ward_x*k,.08,0),dyes[0 if k<0 else 1])
			circle.scale=Vector3.ONE*4.4
			rings.append(circle)
			var temple=from_blender("Meridian" if k<0 else "Crucible",self)
			temple.position=Vector3(ward_x*k,0,-13)
			barrier(temple.position+Vector3.UP*5,Vector3(8,10,8))
			for z in [23,38]:
				var wall=solid(Vector3(0,2.4,k*z),Vector3(3.55,4.8,3.55))
				objective_bodies.append([wall,k,2 if z==23 else 3])
		return
	solid(Vector3(0,-.5,0),Vector3(74,1,100))
	crossroads()
	for location in cover:solid(location,Vector3(2.78,2.1,3.8))
	for k in [-1,1]:
		solid(Vector3(k*35,5,0),Vector3(.88,11,100))
		solid(Vector3(0,5,k*43),Vector3(74,11,1.4))
		solid(Vector3(k*8.92,1.245,0),Vector3(3.21,2.49,27))
		for j in [-1,1]:
			var angle=j*atan(2.49/6.)
			solid(Vector3(k*8.92,1.245,j*16.5)-Vector3.UP.rotated(Vector3.RIGHT,angle)*.18,Vector3(3.21,.36,6.496),angle)
		for z in range(-40,41,8):
			solid(Vector3(k*6.86,1.87,z+(2.97 if z in [-24,0,24] else 0)),Vector3(.17,3.74,.17))
		for z in [23,38]:
			var block=solid(Vector3(0,2.4,k*z),Vector3(3.55,4.8,3.55))
			objective_bodies.append([block,k,2 if z==23 else 3])

func warp_camera():
	reset_motion()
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

var jumps=1
var slide=0.
var slide_wait=0.
var slide_velocity=Vector3.ZERO
var low=0.
var cling=0.
var vault_time=0.
var vault_from=Vector3.ZERO
var vault_to=Vector3.ZERO
var spring=0.
var queued_slide=false
var air_dash=true
var can_climb=0.
var rush_fx=0.
var running_speed=0.
var bank_angle=0.
var aimed=0.
var takeoff=0.
var want_vault=0.
var mantle_speed=0.

func reset_motion():
	if campaign:
		story.duel.falling=false
		story.sail.reset()
	jets=jet_max
	fuel_clock=0.
	wall_memory=0.
	burst_time=0.
	tether=0.
	hook_pending=false
	glide=0.
	glide_side=0.
	spring_time=0.
	dash_queue=0.
	arm_offset=Vector2.ZERO
	camera_rise=0.
	stride_time=0.
	slide=0.
	slide_wait=0.
	low=0.
	vault_time=0.
	queued_slide=false
	air_dash=true
	jumps=1
	spring=0.
	rush_fx=0.
	can_climb=0.
	running_speed=0.
	bank_angle=0.
	cam.rotation.z=0.
	want_vault=0.

func try_mantle(wish):
	if wish.length()<.1 or vault_time>0:return false
	var p=motor.position
	for offset in [1.32,.82,.59]:
		var aim=p+wish*offset
		var ray=PhysicsRayQueryParameters3D.create(aim+Vector3.UP*2.64,aim+Vector3.UP*.11,1,[motor.get_rid()])
		var contact=get_world_3d().direct_space_state.intersect_ray(ray)
		if contact.is_empty() or contact.normal.y<.82:continue
		var ledge=contact.position
		var h=ledge.y-p.y
		if h<.24 or h>2.53:continue
		if abs(ledge.x)>34.5 or abs(ledge.z)>42.:continue
		var landing_pose=Transform3D(Basis.IDENTITY,ledge+Vector3.UP*.052)
		if motor.test_move(landing_pose,Vector3.UP*.06):continue
		vault_from=p
		vault_to=ledge+Vector3.UP*.045
		mantle_speed=clampf(max(running_speed,locomotion.length()),7.6,13.)
		vault_time=.34
		cling=0.
		slide=0.
		jump_buffer=0.
		dash=0.
		vy=0.
		sfx(115,.16)
		return true
	return false

const HOOK_RANGE=200.
func grapple():
	if tether>0.:
		tether=0.
		return
	if hook_cd>0:return
	var ray=PhysicsRayQueryParameters3D.create(cam.position,cam.position-cam.global_basis.z*HOOK_RANGE,1,[motor.get_rid()])
	var result=get_world_3d().direct_space_state.intersect_ray(ray)
	if campaign:
		var anchor=story.duel.grapple_target(story)
		if anchor!=Vector3.ZERO and (result.is_empty() or cam.position.distance_to(anchor)<cam.position.distance_to(result.position)):
			result={"position":anchor}
	if result.is_empty() or cam.position.distance_to(result.position)<3.:
		message("G    /    VISE UNE SURFACE À MOINS DE 200 M")
		return
	hook_goal=result.position
	tether=.68+cam.position.distance_to(hook_goal)/52.
	hook_cd=1.65
	message("GRAPPIN   /   %d m    ·    G pour lâcher"%roundi(cam.position.distance_to(hook_goal)))
	air_dash=true
	slide=0.
	sfx(240,.23)

func _physics_process(dt):
	if campaign and story.cinema>0:return
	if mode!="play" or dead>0 or not is_processing():return
	hook_cd=maxf(0.,hook_cd-dt)
	if hook_pending:
		hook_pending=false
		grapple()
	var grounded=motor.is_on_floor()
	wall_memory=maxf(0.,wall_memory-dt)
	burst_time=maxf(0.,burst_time-dt)
	if jets<jet_max:
		fuel_clock+=dt*(2.5 if grounded else 1.)
		if fuel_clock>=2.6:
			jets+=1
			fuel_clock=0.
	if grounded and spring_time<=0:
		for pad in lifts:
			if motor.position.distance_to(pad)<1.36:
				vy=15.85
				spring_time=.82
				slide=0.
				grounded=false
				jumps=1
				sfx(303,.14)
				break
	var wish=direction()
	if dash_queue>0:
		dash_queue=maxf(0.,dash_queue-dt)
		if not grounded and jets>0 and burst_time<=0:
			dash_queue=0.
			jets-=1
			burst_time=.32
			tether=0.
			dash=0.
			var thrust=wish if wish.length()>.1 else Vector3.FORWARD.rotated(Vector3.UP,cam.rotation.y)
			locomotion=(locomotion*.56+thrust*16.).limit_length(25.)
			vy=maxf(vy,8.5+maxf(0.,-cam.basis.z.y)*7.)
			arts.burst(motor.position,COLORS[hero],14,4.)
			sfx(240,.23)
		elif grounded and cooldown[0]<=.015:
			dash_queue=0.
			air_dash=grounded
			dash=.18
			slide=0.
			dash_dir=wish if wish.length()>.1 else Vector3.FORWARD.rotated(Vector3.UP,cam.rotation.y)
			cooldown[0]=1.36 if 6 in bag else 2.15
			sfx(240,.23)
	var crouched=Input.is_physical_key_pressed(KEY_C)
	var ahead=-cam.basis.z
	ahead.y=0.
	ahead=ahead.normalized()
	if grounded:
		jumps=1
		air_dash=true
		glide=.77
		grace=.112
	else:grace=maxf(0.,grace-dt)
	slide_wait=maxf(0.,slide_wait-dt)
	spring=maxf(0.,spring-dt)
	want_vault=maxf(0.,want_vault-dt)
	if want_vault<.25 and (not motor.is_on_wall() or wish.dot(motor.get_wall_normal())<-.26) and Input.is_physical_key_pressed(KEY_SPACE) and not grounded and vault_time<=0 and spring<=0:
		try_mantle(wish)
	last_foot=motor.position
	if vault_time>0:
		vault_time=maxf(0,vault_time-dt*(1.15+.04*mantle_speed))
		var t=1.-vault_time/.34
		var p=vault_from.lerp(vault_to,smoothstep(.32,1.,t))
		p.y=lerpf(vault_from.y,vault_to.y,smoothstep(0.,.59,t))+.1*sin(t*PI)
		motor.move_and_collide(p-motor.position)
		current_foot=motor.position
		locomotion=wish*mantle_speed
		if vault_time<=0:
			landing=.05
			want_vault=0.
			jumps=1
		return
	var speed=(1.34 if wild and abs(cam.position.x)>9. else 1.)*(9.4 if hero==1 else 8.25)*(1.2 if 6 in bag else 1.)*(1.-zoom*.32)
	if campaign and not story.seen and not story.cleared:
		speed*=1.+smoothstep(27.,65.,cam.position.distance_to(story.boss.home))*(1.1+story.atlas.found.size()*.12)
	if campaign and story.atlas.boost>0 and not story.seen:speed*=1.34
	var sliding=slide>0
	if (queued_slide or crouched) and grounded and slide_wait<=0 and dash<=0 and locomotion.length()>3.25:
		slide=.68
		slide_wait=1.15
		slide_velocity=locomotion.normalized()*maxf(13.9,locomotion.length())
		sliding=true
		sfx(87,.35)
	queued_slide=false
	if sliding:
		slide=maxf(0,slide-dt)
		var slide_speed=move_toward(slide_velocity.length(),speed*.78,dt*11.)
		if wish.dot(slide_velocity)<-2.:
			slide=0.
			slide_velocity*=.28
		elif wish.length_squared()>.1:
			slide_velocity=slide_velocity.normalized().lerp(wish,1.-exp(-dt*5.7)).normalized()
		locomotion=slide_velocity.normalized()*slide_speed if slide>0 else slide_velocity
		slide_velocity=locomotion
	elif grounded:
		var accel=113. if wish.length_squared()>.01 else 102.
		if locomotion.dot(wish)<0:accel=167.
		var speed_left=locomotion.length()-speed
		if speed_left>0 and wish.dot(locomotion)>speed*.8:
			accel=21.
		locomotion=locomotion.move_toward(wish*speed,accel*dt)
	elif wish.length_squared()>.1:
		var retained=maxf(speed,locomotion.length()-dt*.74)
		var force=55. if wish.dot(locomotion)>0 else 69.
		locomotion=locomotion.move_toward(wish*retained,dt*force)
	else:
		locomotion=locomotion.move_toward(Vector3.ZERO,dt*4.8)
	if jump_buffer>0:
		var wall=not grounded and motor.is_on_wall() and spring<=0 and (wall_memory<=0 or wall_axis.dot(motor.get_wall_normal())<.65)
		if grace>0 or wall or jumps>0:
			if wall:
				wall_axis=motor.get_wall_normal()
				wall_memory=1.35
				locomotion=locomotion.slide(wall_axis)*.94+wall_axis*11.
				jets=mini(jet_max,jets+1)
				jumps=1
				sfx(303,.14)
				spring=.36
				glide=0.
			elif grace<=0:
				jumps-=1
				locomotion=(locomotion+wish*4.2).limit_length(25.)
				sfx(303,.14)
			vy=12. if wall else (10.8 if sliding else 9.8)
			if sliding:locomotion+=wish*1.25
			jump_buffer=0
			grace=0
			slide=0.
			grounded=false
	jump_buffer=maxf(0.,jump_buffer-dt)
	low=move_toward(low,1. if slide>0 else 0.,dt*7.7)
	vy=maxf(-31.,vy-(21. if vy>0 else 26.)*dt)
	if not grounded and crouched and dash<=0 and tether<=0:
		vy=move_toward(vy,-18.,dt*55.)
		locomotion=locomotion.move_toward(Vector3.ZERO,dt*34.)
	var skate=0.
	if not grounded and glide>0. and spring<=0 and motor.is_on_wall() and Input.is_physical_key_pressed(KEY_SPACE) and dash<=0:
		var normal=motor.get_wall_normal()
		var tangent=wish.slide(normal)
		if abs(normal.y)<.13 and tangent.length()>.47 and wish.dot(normal)<-.06 and vy<4.2:
			glide-=dt
			skate=normal.dot(cam.basis.x)
			vy=maxf(vy,-1.05)
			locomotion=locomotion.lerp(tangent.normalized()*11.-normal*1.7,1.-exp(-dt*15.))
	glide_side=lerpf(glide_side,skate,1.-exp(-dt*9.))
	if campaign:
		story.sail.fly(self,dt,wish,Input.is_physical_key_pressed(KEY_SPACE),grounded,crouched or dash>0 or tether>0 or story.duel.falling or skate!=0.)
	var move=locomotion
	if dash>0:
		var ratio=dash/.18
		if wish.length()>.1 and wish.dot(dash_dir)>.0:dash_dir=dash_dir.lerp(wish,1.-exp(-dt*7.)).normalized()
		move=dash_dir*(12.+25.*sin(PI*(.1+.77*ratio)))
		dash=maxf(0.,dash-dt)
		if not grounded:vy=maxf(vy,-1.7)
		if dash<=0:locomotion=dash_dir*10.3
	if tether>0.:
		var pull=hook_goal-(motor.position+Vector3.UP*1.35)
		if dash>0 or pull.length()<1.55:
			tether=0.
		else:
			tether=maxf(0.,tether-dt)
			var tow=pull.normalized()*clampf(pull.length()*3.8,18.,62.)
			move=Vector3(tow.x,0,tow.z)
			locomotion=move*.48
			vy=tow.y+minf(2.,pull.length()*.14)
	if campaign and story.duel.falling:vy=-32.

	if village:move=haven.town.river.swim(move,dt,Input.is_physical_key_pressed(KEY_SPACE))
	motor.velocity=move+Vector3.UP*vy
	motor.move_and_slide()
	current_foot=motor.position
	if motor.is_on_wall():
		var normal=motor.get_wall_normal()
		if locomotion.dot(normal)<0:locomotion=locomotion.slide(normal)
	if motor.is_on_ceiling():vy=minf(vy,0.)
	if motor.is_on_floor():
		if campaign and story.duel.falling:story.duel.land(self)
		if vy< -4.5:
			landing=minf(.113,absf(vy)*.007)
			sfx(78,.09)
		vy=0.
		var step_size=current_foot.distance_to(last_foot)
		walk+=step_size*1.49
		stride+=step_size
		if stride>1.92:
			stride=0.
			if dash<=0 and slide<=0:sfx(64,.055)
	running_speed=Vector2(motor.get_real_velocity().x,motor.get_real_velocity().z).length()
	visual_step=move_toward(visual_step,clampf(running_speed/7.6,0.,1.) if motor.is_on_floor() and slide<=0 else 0.,dt*8.)
	rush_fx=lerpf(rush_fx,clampf((running_speed-6.)*.53,0.,6.),1.-exp(-dt*12.))
	bank_angle=lerpf(bank_angle,clamp(-cam.basis.x.dot(locomotion)*.00265,-.036,.036)-.045*low,1.-exp(-dt*10.))

func track_camera(dt):
	if (practice or test) and cam.position.distance_to(current_foot+Vector3.UP*(1.55-low*.65))>.6:
		warp_camera()
	landing=lerpf(landing,0.,1.-exp(-dt*17.))
	var foot=last_foot.lerp(current_foot,Engine.get_physics_interpolation_fraction())
	camera_rise=lerpf(camera_rise,clampf(vy*.008,-.09,.07),1.-exp(-dt*15.))
	cam.position=foot+Vector3.UP*(1.55-landing*.69-low*.54-camera_rise+.008*sin(2*walk)*visual_step*(1.-zoom)*float(camera_roll))
	cam.rotation.z=lerpf(cam.rotation.z,(bank_angle*.54+glide_side*.072+spring_arm.y*.22)*(1.-zoom) if camera_roll else 0.,1.-exp(-dt*15.))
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
	env.glow_intensity=.62
	env.glow_bloom=.012
	env.glow_hdr_threshold=1.18
	env.glow_strength=1.05
	env.ssr_enabled=false
	env.ssr_max_steps=72
	env.ssr_depth_tolerance=.38
	env.ssao_enabled=true
	env.ssao_radius=.74
	env.ssao_intensity=2.6
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=.98
	env.tonemap_white=4.
	env.fog_light_color=Color("656faf")
	env.fog_light_energy=.75
	env.fog_density=.012
	env.fog_sky_affect=.0
	env.ambient_light_energy=.52
	env.ambient_light_color=Color("8da1d1")
	for side in [-1,1]:
		for i in range(-5,6):
			var source=OmniLight3D.new()
			add_child(source)
			source.position=Vector3(side*6.86,3.7,i*8+(2.97 if i in [-3,0,3] else 0))
			var halo=Sprite3D.new()
			halo.texture=soft
			halo.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			halo.pixel_size=.026
			halo.position=Vector3(side*6.86,4.11,i*8+(2.97 if i in [-3,0,3] else 0))
			halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(halo)
			source.light_color=Color("ffb454")
			source.light_energy=6.9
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
	keylight.light_energy=.03
	keylight.omni_range=.64
	keylight.omni_attenuation=1.



func pose_guard(a,moving,dt):
	var rig=a.rig
	var local=a.node.basis.inverse()*(a.node.position-a.previous)/maxf(dt,.001)
	a.previous=a.node.position
	a.stride=a.stride.lerp(Vector2(local.x,local.z).limit_length(5.),1.-exp(-dt*17.))
	a.weight=move_toward(a.weight,minf(1.,a.stride.length()/2.9),dt*8.)
	a.phase+=dt*clampf(a.stride.length()*3.32,2.,15.)
	var gait=a.stride.normalized()
	a.flinch*=exp(-dt*9.)
	var w=a.weight
	var t=a.phase
	var breath=sin(elapsed*2.7+t*.2)
	var porcelain=a.ward<0
	var brute=a.ward>0
	if porcelain:w*=.31
	if brute:w*=.86
	var tilt=.064*breath
	for i in 2:
		var b="L" if i==0 else "R"
		var phase=t+i*PI
		var knee=.19+w*(.89*pow(maxf(0.,sin(phase)),2.)+.07)
		var upper=-.05-w*.52*gait.y*cos(phase)-knee*.4+(.16+a.brace if i else -.16-a.brace)*(1-w)
		rig.set_bone_pose_rotation(a.bones["Upper"+b],Quaternion(Vector3.BACK,.5*gait.x*w*cos(phase)+(.081 if i else -.081)*(.31 if porcelain else (1.43 if brute else .95)))*Quaternion(Vector3.RIGHT,upper))
		rig.set_bone_pose_rotation(a.bones["Shin"+b],Quaternion(Vector3.RIGHT,knee))
		if a.soles:
			var side=1. if i else -1.
			a.soles[i].position=Vector3((.227 if brute else .165)*side+.36*gait.x*w*cos(phase),.018,.034-.39*sin(upper)-.4*sin(knee+upper))
			a.soles[i].scale=Vector3.ONE*(1.-.41*w*maxf(0.,sin(phase)))
	rig.set_bone_pose_rotation(a.bones.Chest,Quaternion(Vector3.UP,sin(t)*.12*w+tilt+(.17+a.brace)*(1-w))*Quaternion(Vector3.BACK,-.106*a.stride.x/3.+.04*w*cos(t))*Quaternion(Vector3.RIGHT,.16*w-.34*a.flinch))
	rig.set_bone_pose_rotation(a.bones.Head,Quaternion(Vector3.UP,-sin(t)*.087*w-tilt-(.17+a.brace)*(1-w)))
	rig.set_bone_pose_rotation(a.bones.Cape,Quaternion(Vector3.RIGHT,(.33+sin(t*2)*.091)*w+.085+breath*.039))
	a.action*=exp(-dt*14.*a.rhythm)
	rig.set_bone_pose_rotation(a.bones.Aim,Quaternion(Vector3.UP,-(.17+a.brace)*(1-w))*Quaternion(Vector3.RIGHT,-a.action*.18*a.rhythm-.08*w+.024*breath))
	if porcelain:
		rig.set_bone_pose_rotation(a.bones.Cape,Quaternion(Vector3.UP,.14*sin(elapsed*2.1))*Quaternion(Vector3.RIGHT,.15+.17*w+breath*.076))
	if porcelain:
		rig.set_bone_pose_rotation(a.bones.Aim,Quaternion(Vector3.UP,-.13-.038*breath)*Quaternion(Vector3.RIGHT,.12-a.action*.15))
	if brute:
		rig.set_bone_pose_rotation(a.bones.Aim,Quaternion(Vector3.RIGHT,.129-a.action*.287)*Quaternion(Vector3.UP,-.12))
	rig.position.y=(.095+.059*breath if porcelain else .011*breath)+.049*w*absf(sin(t))-.055*a.flinch

func seal(p,c,index=0.):
	var node=MeshInstance3D.new()
	node.mesh=PlaneMesh.new()
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://sigil.gdshader")
	mat.set_shader_parameter("tint",c)
	mat.set_shader_parameter("variant",index)
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.position=p
	return node

func pillar(point,tint,radius):
	if practice:return
	var pillar_root=Node3D.new()
	add_child(pillar_root)
	pillar_root.position=point
	for i in 4:
		var ray=MeshInstance3D.new()
		var shell=CylinderMesh.new()
		shell.height=12
		shell.top_radius=radius*[.09,.24,.68,1.][i]
		shell.bottom_radius=radius*[.118,.34,.93,1.31][i]
		ray.mesh=shell
		ray.position.y=5.96
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		var color=tint.lightened(.42 if i==0 else .03)
		color.a=[.86,.34,.15,.062][i]
		m.albedo_color=color
		ray.material_override=m
		ray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pillar_root.add_child(ray)
	var glow=OmniLight3D.new()
	pillar_root.add_child(glow)
	glow.position.y=1.5
	glow.omni_range=7.6
	glow.light_color=tint
	glow.light_energy=11.2
	var tw=pillar_root.create_tween().set_parallel(true)
	tw.tween_property(pillar_root,"scale",Vector3(.003,1.,.003),.43).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(glow,"light_energy",0.,.46)
	tw.chain().tween_callback(pillar_root.queue_free)
	var sparks=GPUParticles3D.new()
	var proc=ParticleProcessMaterial.new()
	proc.direction=Vector3.UP
	proc.spread=56.
	proc.initial_velocity_min=3.
	proc.initial_velocity_max=10.
	proc.gravity=Vector3(0,-11,0)
	proc.scale_min=.45
	proc.scale_max=1.5
	sparks.process_material=proc
	var mesh=BoxMesh.new()
	mesh.size=Vector3(.031,.153,.031)
	var flash=StandardMaterial3D.new()
	flash.albedo_color=tint
	flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material=flash
	sparks.draw_pass_1=mesh
	sparks.lifetime=.68
	sparks.amount=76
	sparks.one_shot=true
	sparks.explosiveness=.98
	sparks.finished.connect(sparks.queue_free)
	add_child(sparks)
	sparks.position=point
	sparks.emitting=true


var shadow_img
var shade_mat
var boot_mat
func contact(parent,size,depth,local_height):
	var mark=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(size,depth)
	mark.mesh=plane
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.material_override=shade_mat
	parent.add_child(mark)
	mark.position.y=local_height
	return mark

func drifting_leaves():
	var leaves=GPUParticles3D.new()
	var wind=ParticleProcessMaterial.new()
	wind.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	wind.emission_box_extents=Vector3(10,2,44)
	wind.direction=Vector3(.63,-1.,.2)
	wind.gravity=Vector3(0,-.045,0)
	wind.spread=26
	wind.initial_velocity_min=.85
	wind.initial_velocity_max=1.35
	wind.angle_min=-180
	wind.angle_max=180
	wind.angular_velocity_min=-155
	wind.angular_velocity_max=140
	wind.turbulence_enabled=true
	wind.turbulence_noise_strength=1.3
	wind.turbulence_noise_speed=Vector3(.4,.1,.25)
	leaves.process_material=wind
	leaves.amount=360
	leaves.lifetime=11
	leaves.preprocess=9
	leaves.position=Vector3(-3,8,0)
	leaves.visibility_aabb=AABB(Vector3(-16,-14,-50),Vector3(38,20,100))
	leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var leaf=QuadMesh.new()
	leaf.size=Vector2(.095,.16)
	var foil=ShaderMaterial.new()
	foil.shader=preload("res://leaf.gdshader")
	leaf.material=foil
	leaves.draw_pass_1=leaf
	add_child(leaves)

func street_atmosphere():
	drifting_leaves()
	var img=Image.create(96,96,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var r=Vector2(x-48,y-48).length()/48.
			img.set_pixel(x,y,Color(.009,.007,.02,.89*(1.-smoothstep(.15,.98,r))))
	shadow_img=ImageTexture.create_from_image(img)
	shade_mat=StandardMaterial3D.new()
	shade_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shade_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shade_mat.albedo_texture=shadow_img
	shade_mat.render_priority=4
	boot_mat=shade_mat.duplicate()
	boot_mat.render_priority=6
	var dust=GPUParticles3D.new()
	var behavior=ParticleProcessMaterial.new()
	behavior.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	behavior.emission_box_extents=Vector3(10,4,43)
	behavior.direction=Vector3(.45,1,.28)
	behavior.spread=44
	behavior.gravity=Vector3(.07,.04,.02)
	behavior.initial_velocity_min=.19
	behavior.initial_velocity_max=.44
	behavior.scale_min=.45
	behavior.scale_max=1.6
	dust.process_material=behavior
	dust.position.y=3.
	var glow=QuadMesh.new()
	glow.size=Vector2(.025,.025)
	var material=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_color=GOLD
	glow.material=material
	dust.draw_pass_1=glow
	dust.lifetime=6.
	dust.preprocess=3.
	dust.amount=335
	dust.visibility_aabb=AABB(Vector3(-12,-7,-45),Vector3(24,18,90))
	dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)
	if wild:return
	var title=SystemFont.new()
	title.font_names=PackedStringArray(["Georgia"])
	title.font_weight=800
	for entry in [[-1,4,"BANK",GOLD],[1,-5,"CLUB",Color("67eadf")],[-1,-28,"OPERA",Color("fa9e73")],[1,24,"HOTEL",BLUE]]:
		var sign_root=Node3D.new()
		add_child(sign_root)
		sign_root.position=Vector3(entry[0]*8.73,7.7,entry[1])
		var col=entry[3]
		detail(sign_root,Vector3.ZERO,Vector3(1.71,5.75,.41),Color("23172a"))
		for k in [-1,1]:
			detail(sign_root,Vector3(.78*k,0,0),Vector3(.064,5.88,.5),col,0,0,true)
			detail(sign_root,Vector3(0,2.77*k,0),Vector3(1.82,.094,.49),GOLD)
			detail(sign_root,Vector3(0,3.04*k,0),Vector3(.45,.45,.44),col,PI/4,0,true)
			detail(sign_root,Vector3(entry[0]*1.48,k*2.35,0),Vector3(1.49,.129,.16),Color("211922"))
			var text3=Label3D.new()
			text3.font=title
			text3.font_size=126
			text3.outline_size=4
			text3.pixel_size=.0073
			text3.line_spacing=-12
			text3.text="\n".join(entry[2].split(""))
			text3.modulate=col
			text3.position=Vector3(0,0,k*.255)
			text3.rotation.y=0 if k==1 else PI
			sign_root.add_child(text3)
		var cast=OmniLight3D.new()
		cast.position=Vector3(.78*entry[0],0,0)
		sign_root.add_child(cast)
		cast.light_color=col
		cast.light_energy=3.
		cast.omni_range=6.



func weathering():
	var dice=RandomNumberGenerator.new()
	dice.seed=55
	var piles=SurfaceTool.new()
	piles.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cluster in 158:
		var sign_x=-1 if cluster%2==0 else 1
		var base=Vector3(dice.randf_range(1.33,5.83)*sign_x,.013,dice.randf_range(-42,42))
		if cluster>=94:base.x+=sign_x*26.
		for j in dice.randi_range(5,24):
			var p=base+Vector3(dice.randfn(0,.41),dice.randf_range(.0,.017),dice.randfn(0,.72))
			var ax=Vector3.RIGHT.rotated(Vector3.UP,dice.randf_range(0,TAU))*dice.randf_range(.033,.107)
			var bx=ax.rotated(Vector3.UP,PI/2)*.54
			var tint=[Color("b7662a"),Color("e9ab4e"),Color("843632"),Color("b88a4d")][dice.randi()%4]
			for v in [p-ax,p+bx,p+ax+Vector3.UP*.024,p-ax,p+ax+Vector3.UP*.024,p-bx]:
				piles.set_color(tint)
				piles.add_vertex(v)
	piles.generate_normals()
	var scatter=MeshInstance3D.new()
	scatter.mesh=piles.commit()
	var leaf=StandardMaterial3D.new()
	leaf.vertex_color_use_as_albedo=true
	leaf.vertex_color_is_srgb=true
	leaf.roughness=.91
	leaf.cull_mode=BaseMaterial3D.CULL_DISABLED
	scatter.material_override=leaf
	add_child(scatter)
	var paper=acquire("broadsheet")
	var news=StandardMaterial3D.new()
	news.albedo_texture=paper
	news.albedo_color=Color("dfd0ab")
	for i in 35:
		var page=MeshInstance3D.new()
		page.mesh=PlaneMesh.new()
		page.mesh.size=Vector2(.33,.46)
		page.position=Vector3(dice.randf_range(-5.4,5.4),.011+.0004*i,dice.randf_range(-39.,39.))
		page.rotation.y=dice.randf_range(-PI,PI)
		page.material_override=news
		add_child(page)
	var mist=Image.create(96,96,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var r=Vector2(x-48,y-48).length()/48.
			mist.set_pixel(x,y,Color(.87,.75,.73,.11*(1.-smoothstep(.0,.97,r))))
	var cloud=ImageTexture.create_from_image(mist)
	for p in [Vector3(-3.74,.01,9.3),Vector3(4.4,.01,-5.7),Vector3(-4.3,.01,-18.7),Vector3(3.82,.01,21.),Vector3(30.7,.01,7.8),Vector3(23.,.01,-8.),Vector3(24.,.01,18.)]:
		detail(self,p,Vector3(.82,.015,1.04),Color("181423"))
		for j in range(-5,6):detail(self,p+Vector3(0,.013,j*.089),Vector3(.81,.021,.039),Color("654744"))
		var steam=GPUParticles3D.new()
		var behavior=ParticleProcessMaterial.new()
		behavior.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		behavior.emission_box_extents=Vector3(.17,.04,.28)
		behavior.gravity=Vector3(.28,.11,0.)
		behavior.direction=Vector3.UP
		behavior.spread=22.
		behavior.initial_velocity_min=.51
		behavior.initial_velocity_max=.93
		var ramp=Gradient.new()
		ramp.colors=PackedColorArray([Color.WHITE,Color("ffffff00")])
		behavior.color_ramp=GradientTexture1D.new()
		behavior.color_ramp.gradient=ramp
		steam.position=p
		steam.process_material=behavior
		steam.lifetime=2.2
		steam.preprocess=2.2
		steam.amount=28
		steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var quad=QuadMesh.new()
		quad.size=Vector2(1.18,1.28)
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.vertex_color_use_as_albedo=true
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		m.albedo_texture=cloud
		quad.material=m
		steam.draw_pass_1=quad
		add_child(steam)

func tune():
	if finish_pass:finish_pass.set_shader_parameter("shafts",detail_mode and not expedition)
	cam.environment.volumetric_fog_enabled=wild and detail_mode
	cam.environment.ssr_enabled=detail_mode and (campaign or not wild)
	cam.environment.glow_enabled=detail_mode
	cam.environment.ssao_enabled=detail_mode
	get_viewport().msaa_3d=Viewport.MSAA_4X if detail_mode else Viewport.MSAA_2X
	get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED
	for light in get_children():
		if light is DirectionalLight3D and light.shadow_enabled:
			light.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if detail_mode and wild else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			light.directional_shadow_max_distance=(96 if wild else 36) if detail_mode else 23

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
		decorate(center,k,col)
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
				for m in 2:jump_lights.append(hoop(at,col))
				detail(self,at,Vector3(1.66,.065,1.66),Color("302738"),0,1)
				for m in [-1,1]:
					var chevron=detail(self,at+Vector3(.213*m,.054,0),Vector3(.62,.018,.13),col,0,0,true)
					chevron.rotation.y=-m*.64
		for z in range(-32,33,8):
			var lamp=OmniLight3D.new()
			add_child(lamp)
			lamp.position=Vector3(center+sin(z)*3.,4.7,z)
			lamp.light_color=col
			lamp.light_energy=7.
			lamp.omni_range=10.
			lamp.distance_fade_enabled=true
			lamp.distance_fade_begin=22
			lamp.distance_fade_length=8
		for j in [-1,1]:
			var p=Vector3(center+6.05*j,2.26,12.*j)
			barrier(p,Vector3(2.94,4.52,10.))
			var gallery=detail(self,p,Vector3(2.94,4.52,10.),Color("392a42"))
			for q in [-1,1]:
				var sx=p+Vector3(0,0,q*5.018)
				if j==q:arcade_piece("Shutter",sx,0. if q>0 else PI,32.).scale.y=.84
				else:print_sheet(sx,0. if q>0 else PI,3 if k<0 else 2,2.52,2.44)
				for m in [-1,1]:
					detail(self,sx+Vector3(m*1.3,0,0),Vector3(.095,2.57,.14),Color("825531"))
					detail(self,sx+Vector3(0,1.26*m,0),Vector3(2.7,.1,.132),Color("825531"))
			for m in [-1,1]:
				detail(self,p+Vector3(0,2.31*m,0),Vector3(3.12,.15,10.22),Color("4e4143"))
			var wall=gallery.material_override
			art.surface(wall,"brick_wall_001",Vector3(3.4,2.4,1.),.86,.42)
			wall.albedo_color=Color("a9a0a9")
			gallery.material_override=paint(wall,"City")
			for h in [1.32,4.32,4.48]:detail(self,p+Vector3(0,h-2.26,0),Vector3(3.04,.061,10.1),col,0,0,true)
			for z in range(-4,5,2):
				detail(self,p+Vector3(-j*1.5,.51,z),Vector3(.1,2.31,1.03),Color("221c32"))
				for n in [-1,0,1]:
					detail(self,p+Vector3(-j*1.56,.51,z+.22*n),Vector3(.034,1.81-abs(n)*.45,.055),col,0,0,true)
				detail(self,p+Vector3(-j*1.61,.51,z),Vector3(.12,.401,.401),Color("90632f"),0,0,false).rotation.x=.785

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

var jump_lights=[]
func ward_tick(dt):
	for i in jump_lights.size():
		var lamp=jump_lights[i]
		var phase=fmod(elapsed*1.14+i*.5,1.)
		lamp.position.y=.065+phase*.75
		lamp.scale=Vector3.ONE*(1.15-phase*.6)
		lamp.visible=phase<.94 and lamp.position.distance_squared_to(cam.position)<360.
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
				if not claimed[i] and claimed[1-i]:
					money+=500
					message("BOTH WARDS CLAIMED    /    +500")
				claimed[i]=true
				pulse(point,6.,BLUE)
				sfx(824,.4)
		else:control[i]=maxf(0.,control[i]-dt*.65)

func city_map():
	if wild:
		plate(26,104,151,170,INK)
		var center=Vector2(101,188)
		hud.draw_circle(center+Vector2(-29,19),14,Color("277685"))
		if grove.attuned<7.:
			hud.draw_circle(center+Vector2(-29,19),4,GOLD)
			if grove.attuned>0:
				plate(505,185,270,43,INK)
				label("DODGE   /   LAKE TRIAL   %.1f s"%(7.-grove.attuned),505,205,15,GOLD,270)
				rect(516,215,248*grove.attuned/7.,4,BLUE)
			elif abs(cam.position.x)<48.:
				plate(26,281,151,35,INK)
				label("LAKE    /    +85 LIFE",26,304,13,GOLD,151)
		hud.draw_line(center-Vector2(0,31),center+Vector2(0,31),Color("645457"),6)
		for p in grove.gates:hud.draw_circle(center+Vector2(p.x,p.z)*.69,3,GOLD)
		for i in 2:
			var at=center+Vector2(signs[i]*46,0)
			hud.draw_circle(at,8,BLUE if holds[i]>0 else dyes[i])
			label("M" if not i else "C",at.x-10,at.y+4,12,INK,20)
			if abs(cam.position.x-signs[i]*ward_x)<10:
				plate(26,281,151,35,INK)
				label(("SECURED  %ds"%ceili(holds[i]) if holds[i]>0 else "HOLD  %d%%"%int(control[i]*50)) if guards[i].hp<=0 else "DEFEAT GUARD",26,304,14,GOLD,151)
		for a in units:
			if a.hp>0:hud.draw_circle(center+Vector2(a.node.position.x,a.node.position.z)*.69,3 if a.kind else 1.4,BLUE if a.side>0 else RED)
		var here=center+Vector2(cam.position.x,cam.position.z)*.69
		hud.draw_circle(here,4,Color.WHITE)
		hud.draw_line(here,here+Vector2.UP.rotated(-cam.rotation.y)*10,Color.WHITE,2)
		label("RINGS   /   PORTALS",26,258,12,GOLD,151)
		return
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
		if abs(cam.position.x-signs[i]*ward_x)<8. and holds[i]<=0:
			var txt="DEFEAT "+("ORACLE" if not i else "KILN") if guards[i].hp>0 else ("STAND IN THE RING" if control[i]<=0 else "CAPTURING   %d%%"%int(control[i]*50))
			plate(26,281,168,55,INK)
			label(names[i],26,301,15,c,168)
			label(txt,26,323,13,CREAM,168)
	var here=mid+Vector2(cam.position.x,cam.position.z)*1.71
	var facing=Vector2.UP.rotated(-cam.rotation.y)
	hud.draw_circle(here,6,INK)
	hud.draw_colored_polygon(PackedVector2Array([here+facing*9,here+facing.rotated(2.36)*6,here+facing.rotated(-2.36)*6]),Color.WHITE)


func decorate(center,k,col):
	var stage=SurfaceTool.new()
	stage.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in [-29,-10,10,29]:
		var apex=Vector3(center,6.6,z)
		for j in range(-9,10):
			var u=float(j)/9.
			var p=apex+Vector3(u*7.65,1.85*u*u,u*1.24)
			var next=u+.111
			var q=apex+Vector3(next*7.65,1.85*next*next,next*1.24)
			if j<9:
				for v in [p,q,q+Vector3.UP*.035,q+Vector3.UP*.035,p+Vector3.UP*.035,p]:
					stage.set_color(Color("322438"))
					stage.add_vertex(v)
			if j%2==0:continue
			var l=p-Vector3(.34,0,.06)
			var r=p+Vector3(.34,0,.06)
			var end=p+Vector3(0,-1.17 if j%3 else -.77,.14)
			for v in [l,r,end]:
				stage.set_color(col if j%3 else GOLD)
				stage.add_vertex(v)
			for v in [l.lerp(end,.16),r.lerp(end,.16),end.lerp(p,.37)]:
				stage.set_color(Color("291b38") if k<0 else Color("632530"))
				stage.add_vertex(v+Vector3(0,0,.012))
	for j in [-1,1]:
		for z in range(-34,35,3):
			var p=Vector3(center+3.55*j,.016,z)
			for v in [Vector3(-.045,0,-.8),Vector3(.045,0,-.8),Vector3(.045,0,.8),Vector3(.045,0,.8),Vector3(-.045,0,.8),Vector3(-.045,0,-.8)]:
				stage.set_color(col.darkened(.35))
				stage.add_vertex(v+p)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo=true
	m.vertex_color_is_srgb=true
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	var deco=MeshInstance3D.new()
	deco.mesh=stage.commit()
	deco.material_override=m
	add_child(deco)
	for r in [2.4,2.52,4.24]:
		var band=hoop(Vector3(center,.04,0),col.darkened(.35))
		band.scale=Vector3.ONE*r
	for j in 12:
		var ang=TAU*j/12.
		var dir=Vector3(sin(ang),0,cos(ang))
		var rune=detail(self,Vector3(center,.042,0)+dir*3.35,Vector3(.11,.014,1. if j%3==0 else .39),col,0,0,true)
		rune.rotation.y=ang
	for j in range(-3,4):
		var spot=Vector3(center+5.73*k,5.6+j*.125,12*k+j*1.21)
		if k>0:
			detail(self,spot,Vector3(.62,2.+j*.22,.62),Color("553532"),0,1)
			detail(self,spot+Vector3.UP*(.88+j*.11),Vector3(.61,.116,.61),col,0,1,true)
		else:
			var wheel=hoop(spot,col)
			wheel.rotation.x=PI/2
			wheel.rotation.y=PI/2
			wheel.scale=Vector3.ONE*(.64+.13*cos(j))
			detail(self,spot,Vector3(.26,.26,.26),GOLD,0,2,true)


var atlas
var sign_library=[]
func arcade_piece(id,p,rot,far):
	var mesh=from_blender(id,self)
	mesh.rotation.y=rot
	mesh.position=p
	for part in mesh.find_children("*","MeshInstance3D",true,false):
		part.visibility_range_end=far
		part.visibility_range_end_margin=3.0
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh

func print_sheet(p,rot,idx,w,h):
	var plate_mesh=MeshInstance3D.new()
	var quad=QuadMesh.new()
	quad.size=Vector2(w,h)
	plate_mesh.mesh=quad
	plate_mesh.material_override=sign_library[idx]
	plate_mesh.position=p
	plate_mesh.rotation.y=rot
	plate_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(plate_mesh)

func arcades():
	atlas=acquire("nocturne")
	for i in 6:
		var paper=StandardMaterial3D.new()
		paper.albedo_texture=atlas
		paper.uv1_scale=Vector3(.493,.327,1.)
		paper.uv1_offset=Vector3(.0035+.5*(i%2),.0032+floor(i*.5)/3.,0)
		paper.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		paper.emission_enabled=true
		paper.emission_texture=atlas
		paper.emission=Color.BLACK
		paper.emission_energy_multiplier=.51 if i in [0,1,5] else .26
		paper.roughness=1.
		paper.metallic_specular=0.
		sign_library.append(paper)
	for k in [-1,1]:
		for z in range(-40,41,8):
			arcade_piece("Argand",Vector3(k*6.86,0,z+(2.97 if z in [-24,0,24] else 0)),0.,54.)
		for street in 3:
			var face=-k if street!=1 else k
			var x=[10.52,19.5,34.49][street]*k
			var rot=face*PI/2.
			for j in range(-5,6):
				if j%3==0 and street!=2:continue
				var z=8.*j
				var code=posmod(j*7+k*3+street,5)
				var door=Vector3(x,1.622,z)
				if code==3 or code==0:
					arcade_piece("Catwalk",door+Vector3.UP*4.29,rot,43.)
					if code==0:print_sheet(door+Vector3(face*.18,5.86,.23),rot,4,4.87,3.2)
					continue
				arcade_piece("Pavilion",door,rot,37.)
				print_sheet(door+Vector3(face*.02,0,0),rot,5,2.38,2.97)
				for m in [-1,1]:
					var item=posmod(j*2+street+k+(1 if m>0 else 0),5)
					var display=door+Vector3(face*.03,.01,2.453*m)
					if (code==2 and m<0) or (code==4 and m>0):
						arcade_piece("Shutter",display,rot,32.)
					else:
						print_sheet(display,rot,item,2.546,2.95)
				if code in [1]:
					arcade_piece("Scallop",door+Vector3.UP*2.942,rot,37.)
				if code in [2]:
					arcade_piece("Catwalk",door+Vector3.UP*4.29,rot,42.)
				if code in [2,3]:
					var clock=door+Vector3(face*.97,3.54,3.37)
					for side in [-1,1]:arcade_piece("Lantern",clock,PI if side<0 else 0.,36.)
					detail(self,clock+Vector3(-face*.53,1.07,0),Vector3(1.31,.064,.076),Color("322439"))
				if code in [4]:
					print_sheet(door+Vector3(face*.27,6.17,.23),rot,2 if code==4 else 4,5.51,3.63)
		for gate in [-24,0,24]:
			for side in [-1,1]:
				var p=Vector3(k*15.,2.15,gate+3.91*side)
				print_sheet(p,PI if side>0 else 0.,2+posmod(int(gate/24)+side+k,3),4.75,3.13)
				for j in [-1,1]:
					detail(self,p+Vector3.UP*1.59*j,Vector3(4.96,.104,.15),Color("a67248"))
					detail(self,p+Vector3.RIGHT*2.42*j,Vector3(.103,3.27,.15),Color("a67248"))

var paper_cache={}
func paint(m,id):
	if paper_cache.has(m):return paper_cache[m]
	var brush=ShaderMaterial.new()
	brush.resource_name=m.resource_name
	brush.shader=preload("res://gouache.gdshader")
	brush.set_shader_parameter("pigment",m.albedo_color)
	if m.emission_enabled:
		brush.set_shader_parameter("flame",m.emission*m.emission_energy_multiplier)
	if m.albedo_texture:brush.set_shader_parameter("canvas",m.albedo_texture)
	brush.set_shader_parameter("fibers",art.maps("metal_plate_02" if m.metallic>.29 else "brown_leather")[2])
	brush.set_shader_parameter("repeat_uv",Vector2(m.uv1_scale.x,m.uv1_scale.y))
	if m.normal_enabled:
		brush.set_shader_parameter("relief",m.normal_texture)
		brush.set_shader_parameter("bump",m.normal_scale*.66)
	brush.set_shader_parameter("metal",m.metallic)
	brush.set_shader_parameter("focus",1. if id.begins_with("Field") or id in ["Oracle","Marshal","Kiln","Ranger","Runner","Rook","Wisp","Vicar"] else .0)
	brush.set_shader_parameter("scale",2.3 if id.begins_with("Field") else 4. if id=="City" else (.48 if id in ["Oracle","Kiln","Watch","Hex","Lancer"] else 1.))
	paper_cache[m]=brush
	return brush

var clean_view=false
var finish_pass
func etch():
	var overlay=MeshInstance3D.new()
	var screen=QuadMesh.new()
	screen.size=Vector2(2,2)
	overlay.mesh=screen
	overlay.layers=2
	overlay.extra_cull_margin=4096.
	overlay.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink=ShaderMaterial.new()
	ink.shader=preload("res://engraving.gdshader")
	finish_pass=ink
	ink.set_shader_parameter("forest",wild)
	ink.set_shader_parameter("realm",story.chapter+1 if campaign else 0)
	ink.set_shader_parameter("shafts",detail_mode and not expedition)
	ink.render_priority=-127
	overlay.material_override=ink
	cam.add_child(overlay)
