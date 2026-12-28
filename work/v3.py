from pathlib import Path
out=Path('../outputs/VesperGodot')
base=Path('v20')
def load(n):return (base/n).read_text(encoding="utf-8-sig")
def write(n,s):(out/n).write_text(s,encoding="utf8")
art=load("art.gd")
i=art.index('		if id=="11":')
j=art.index('		if id in ["9"',i)
art=art[:i]+'''		if id=="11":
			surface(mat,"cobblestone_floor_03",Vector3(6,28,1),.51,.64)
			mat.albedo_color=Color("8588a8")
			mat.metallic=.08
		elif id=="12":
			surface(mat,"worn_asphalt",Vector3(1.25,27.5,1),.74,.4)
			mat.albedo_color=Color("998caa")
		elif v[2]==10:
			surface(mat,"brick_wall_001",Vector3(2.2,v[4]*1.64,1),.82,.77)
			mat.albedo_color=mat.albedo_color.lightened(.34)
''' +art[j:]
art+="""
func maps(key):
	if not textures.has(key):
		var data=[]
		for t in ["Diffuse","nor_gl","Rough"]:
			var im=Image.load_from_file("res://surfaces/%s_%s.jpg"%[key,t])
			im.generate_mipmaps()
			data.append(ImageTexture.create_from_image(im))
		textures[key]=data
	return textures[key]

func surface(mat,key,tiling,rough,relief):
	var tex=maps(key)
	mat.uv1_scale=tiling
	mat.albedo_texture=tex[0]
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.normal_enabled=true
	mat.normal_texture=tex[1]
	mat.normal_scale=relief
	mat.roughness=rough
	mat.roughness_texture=tex[2]
	mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
"""
write('art.gd',art)
s=load("main.gd")
def rep(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
def cut(a,b,t):
 global s
 i=s.index(a);s=s[:i]+t+s[s.index(b,i):]
rep('Afterdark 2.0','Foundry 3.0')
rep('A F T E R D A R K    2 . 0','F O U N D R Y    3 . 0')
write("main.gd",s)
rep('gun=tailor.weapon(cam,hero)\n	gun.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF','''gun=from_blender(["Rook","Wisp","Vicar"][hero],cam)
	rotor=gun.find_child("Cycler*",true,false)
	bracer=gun.find_child("Bracer*",true,false)
	clip=gun.find_child("Cartridge*",true,false)
	wrist=bracer.position
	socket=clip.position
	spin=0
	turn=0''')
rep('fired+=1','fired+=1\n\tturn+=PI*.25')
rep('var tilt=sin(reload_time/1.28*PI)','''var cycle=clampf(1.-reload_time/1.28,0.,1.)
	var tilt=sin(cycle*PI)
	spin=lerpf(spin,turn,1-exp(-27.*dt))
	rotor.rotation.z=spin
	var grasp=smoothstep(.04,.31,cycle)-smoothstep(.76,.985,cycle)
	var pull=smoothstep(.29,.52,cycle)-smoothstep(.6,.79,cycle)
	clip.position=socket+Vector3(-.052,-.235,.055)*pull
	clip.rotation.z=-.34*pull
	bracer.position=wrist.lerp(clip.position+Vector3(-.022,-.025,0),grasp)+Vector3(-.036,0,0)*sin(PI*grasp)
	bracer.rotation.z=-.29*grasp
	bracer.rotation.y=-.12*grasp''')
rep('-.19*tilt','-.026*tilt')
rep('.62*tilt','-.64*tilt')
rep('var motor=','''var rotor
var bracer
var clip
var wrist
var socket
var spin=0.
var turn=0.
var library={}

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
				if "leather" in m.resource_name or "calfskin" in m.resource_name or "velvet" in m.resource_name:
					art.surface(m,"brown_leather",Vector3.ONE,.94,.46)
					m.albedo_color=m.albedo_color.lightened(.18)
				elif m.metallic>.4:
					var tex=art.maps("metal_plate_02")
					m.normal_enabled=true
					m.normal_texture=tex[1]
					m.normal_scale=.19
					m.roughness_texture=tex[2]
					m.roughness=maxf(.46,m.roughness)
					m.uv1_scale=Vector3.ONE*.43
		var packed=PackedScene.new()
		packed.pack(root)
		root.free()
		library[id]=packed
	var instance=library[id].instantiate()
	parent.add_child(instance)
	return instance

var motor=''')
rep('if ticks in [4,12,80','if ticks in [4,12,80,110,115')
write("main.gd",s)
cut('	var group=tailor.soldier','	node.position=Vector3(x,0,z)','''	var node=tailor.heart(self,side) if kind==3 else (art.model("unit%d_%d"%[side,kind],self) if kind==2 else from_blender("Hex" if kind else "Watch",self))
''')
cut('		a.legs=group','		if kind:node.scale','''		var sk=node.find_children("*","Skeleton3D",true,false)[0]
		a.rig=sk
		a.weight=0.
		a.action=0.
		a.bones={}
		for j in sk.get_bone_count():a.bones[sk.get_bone_name(j)]=j
		if side==1:
			var skin=node.find_children("*","MeshInstance3D",true,false)[0]
			for i in skin.mesh.get_surface_count():
				var material=skin.mesh.surface_get_material(i)
				if "Uniform" in material.resource_name or "Signal" in material.resource_name:
					var dyed=material.duplicate()
					dyed.albedo_color=Color("116476")
					if "Signal" in material.resource_name:
						dyed.emission=BLUE
						dyed.albedo_color=BLUE
					skin.set_surface_override_material(i,dyed)
''')
rep('a.body.position.y=.028*abs(sin(a.phase)) if moving else .009*sin(elapsed*3+a.phase)','pose_guard(a,moving,dt)')
cut('			for j in 2:\n				a.legs','			if a.side>0:', '')
rep('a.cd=[1.22','if a.kind<2:a.action=1.\n\t\t\ta.cd=[1.22')
s+="""
func pose_guard(a,moving,dt):
	var rig=a.rig
	a.weight=move_toward(a.weight,1. if moving else 0.,dt*6.2)
	var w=a.weight
	var t=a.phase
	var breath=sin(elapsed*2.7+t*.2)
	var tilt=.042*breath
	for i in 2:
		var b="L" if i==0 else "R"
		var phase=t+i*PI
		var knee=.12+w*(.89*pow(maxf(0.,sin(phase)),2.)+.07)
		var upper=-.11-w*.475*cos(phase)-knee*.4
		rig.set_bone_pose_rotation(a.bones["Upper"+b],Quaternion(Vector3.RIGHT,upper))
		rig.set_bone_pose_rotation(a.bones["Shin"+b],Quaternion(Vector3.RIGHT,knee))
	rig.set_bone_pose_rotation(a.bones.Chest,Quaternion(Vector3.UP,sin(t)*.12*w+tilt)*Quaternion(Vector3.RIGHT,.095*w))
	rig.set_bone_pose_rotation(a.bones.Head,Quaternion(Vector3.UP,-sin(t)*.087*w-tilt))
	rig.set_bone_pose_rotation(a.bones.Cape,Quaternion(Vector3.RIGHT,(.33+sin(t*2)*.091)*w+.085+breath*.039))
	a.action*=exp(-dt*13.)
	rig.set_bone_pose_rotation(a.bones.Aim,Quaternion(Vector3.RIGHT,-a.action*.2-.08*w+.024*breath))
	rig.position.y=.011*breath+.021*w*absf(sin(t))
"""
write("main.gd",s)
cut('func _physics_process(dt):','func stop_shooting():',Path('freerun.gd').read_text()+'\n')
cut('func power(index):','func fire():',Path('arts.gd').read_text()+'\n')
rep('func warp_camera():','func warp_camera():\n\treset_motion()')
rep('func reset():','func reset():\n\treset_spells()')
rep('var a={"node":node','var a={"brand":0.,"node":node')
rep('KEY_SPACE:\n\t\t\t\tjump_buffer=.13','KEY_SPACE:\n\t\t\t\tjump_buffer=.14\n\t\t\t\twant_vault=.32\n\t\t\tKEY_C:queued_slide=true')
rep('if cooldown[0]<=0:\n					dash=.18','if cooldown[0]<=0 and (air_dash or motor.is_on_floor()):\n\t\t\t\t\tair_dash=motor.is_on_floor()\n\t\t\t\t\tdash=.18')
rep('if boost<=0:charge=', 'if spell_mode=="nova":stored+=d\n\t\tif spell_mode=="":charge=')
rep('hurt=.27','hurt=.27\n\t\tif shield>0 and hero==0:priority=minf(42.,priority+d*.81)')
rep('damage(victim,kit[4]*','''if victim.brand>0 and critical and hero==2:
			victim.brand=minf(8.,victim.brand+1.6)
			cooldown[1]=maxf(0.,cooldown[1]-1.)
		damage(victim,(1.35 if not hero and victim.brand>0 else 1.)*kit[4]*''')
rep('lane_tick(dt)\n		if mode','lane_tick(dt)\n\t\tskill_tick(dt)\n\t\tif mode')
rep('lane_ui()\n	if hurt','lane_ui()\n\tskill_ui()\n\tif hurt')
rep('if kind:label("HEX"','if a.brand>0:label("◆",p.x+width*.5+3,p.y+6,18,COLORS[hero])\n\t\t\tif kind:label("HEX"')
rep('+.006*sin(walk)', '+.006*sin(walk)')
rep('+.27*strike','+.27*strike+.42*sin(vault_time/.34*PI)+low*.18')
rep('-.173*strike','-.173*strike-.075*sin(vault_time/.34*PI)')
rep('+dash*45','+dash*39+rush_fx*(1.-zoom)')
rep('Blast enemies back within 13 m.', 'Cone blast. Jump first for up to +68%.')
rep('Gain 81% damage reduction for 5 s.', 'Block 81% and store power for Q.')
rep('Detonate a 24 m ring of fire.', 'Pull foes in. Shoot to heat, F to burst.')
rep('Chain lightning through enemies in 17 m.', 'Arc between 6 foes, leaving marks.')
rep('Drain nearby enemies and gain a ward.', 'Drain marks to heal and recharge Q.')
rep('7 s of rapid fire with infinite ammo.', 'Rapid fire + 3 phase dashes with F.')
rep('Stun foes in 21 m for 1.65 s.', 'Area stun. Headshots prolong marks.')
rep('Heal yourself and nearby sentinels.', 'Healing circle with rapid reloads.')
rep('Rain solar fire in a 24 m radius.', 'Aim + F for 3 strikes. Marks amplify.')
rep('LMB / CTRL   FIRE      /      B   SHOP      /      V   MELEE','SPACE ×2   JUMP     /     C   SLIDE     /     HOLD SPACE   VAULT')
rep('if a.kind:\n				var lane_x','if a.kind and spell_mode!="nova":\n\t\t\t\tvar lane_x')
rep('var moving=nearest>', 'var moving=nearest>')
rep('if moving:\n				a.node.position.z','if moving and (spell_mode!="nova" or a.side>0 or a.node.position.distance_to(spell_spot)>7):\n\t\t\t\ta.node.position.z')
rep('a.phase+=dt*10','a.phase+=dt*9.7')
rep('var knee=.12+', 'var knee=.19+')
rep('var upper=-.11-w*.475*cos(phase)-knee*.4','var upper=-.05-w*.475*cos(phase)-knee*.4+(.16 if i else -.16)*(1-w)')
rep('Quaternion(Vector3.UP,sin(t)*.12*w+tilt)','Quaternion(Vector3.UP,sin(t)*.12*w+tilt+.17*(1-w))')
rep('Quaternion(Vector3.RIGHT,-a.action*.2-.08*w+.024*breath)','Quaternion(Vector3.UP,-.17*(1-w))*Quaternion(Vector3.RIGHT,-a.action*.2-.08*w+.024*breath)')
rep('Quaternion(Vector3.UP,-sin(t)*.087*w-tilt)','Quaternion(Vector3.UP,-sin(t)*.087*w-tilt-.17*(1-w))')
write('main.gd',s)

rep('build_collision()\n	var env=','''for b in cover:
		var building=from_blender("CableCar" if (b.z==0 or (b.x>0)==(b.z>0)) else "Dynamos",self)
		building.position=Vector3(b.x,0,b.z)
	for id in [95,170,270,330]:
		var clip_name={95:"rifle",170:"shot",270:"arc",330:"slide"}[id]
		sounds[id]=AudioStreamWAV.load_from_file("res://"+clip_name+".wav")
	build_collision()
	var env=''')
rep('audio.volume_db=-17 if freq in [64,78] else -4','''audio.volume_db=-17 if freq in [64,78] else (-7 if freq in [95,170,270,330] else -4)
	if freq in [95,170,270]:audio.pitch_scale=randf_range(.96,1.05)''')
rep('if ticks==215:get_tree().quit()', '''if ticks==215:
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
	if ticks==305:get_tree().quit()''')
rep('170,208,213','170,208,213,225,232,233,269,290')
rep('RANK %d   /   B   OPEN THE EXCHANGE','RANK %d   /   B   OPEN THE EXCHANGE')
rep('if a.kind:\n', 'if a.kind:\n') if False else None
write('main.gd',s)
s+='\n'+Path('vfx.gd').read_text(encoding="utf-8-sig")
s=s.replace('Ã—','×').replace('Â·','·')
rep('spell_node=hoop(spell_spot,GOLD)','spell_node=seal(spell_spot,Color("ff7533"))')
rep('var zone=hoop(anchor,BLUE)','var zone=seal(anchor,BLUE)')
rep('spell_node=hoop(destination(32),GOLD)','spell_node=seal(destination(32),GOLD,1.)')
rep('var ring=hoop(p,RED)','var ring=seal(p,RED,1.)')
rep('beam(anchor+Vector3.UP*20,anchor,GOLD,.86)','pillar(anchor,GOLD,.95)')
rep('beam(spell_spot,spell_spot+Vector3.UP*16,GOLD,1.2)','''for i in 12:
		var r=TAU*i/12
		var point=spell_spot+Vector3(cos(r),0,sin(r))*(2.5+power_scale*2.7)
		beam(spell_spot+Vector3.UP*.15,point+Vector3.UP*.29,Color("ff7a33"),.079)
		if i%4==0:pillar(point,Color("ff5627"),.32)
	pulse(spell_spot,6.+2.*power_scale,Color("ff9258"),.63)''')
rep('265.+power_scale*265.', '92.+power_scale*476.')
rep('spell_node.scale=Vector3.ONE*(6.+clampf(stored/195.,0.,2.))','''spell_node.material_override.set_shader_parameter("charge",minf(1.,stored/390.))
			spell_node.scale=Vector3.ONE*(6.+clampf(stored/195.,0.,2.))
			if spell_next<=0:
				spell_next=.17
				for i in 8:
					var spin_angle=TAU*i/8+elapsed*2.4
					var p=spell_spot+Vector3(sin(spin_angle),.095,cos(spin_angle))*5.83
					var q=spell_spot+Vector3(sin(spin_angle+.52),.055,cos(spin_angle+.52))*3.65
					beam(p,q,Color("ff9c46"),.027)''')
rep('if elapsed<4 and notice<=0:', 'if elapsed<3 and notice<=0 and spell_mode=="" and hurt<0 and fired==0:')
rep('if amount<1:key="F  %d%%"%charge if i==3 else "%.1f"%cooldown[i]', '''if amount<1:key="F  %d%%"%charge if i==3 else "%.1f"%cooldown[i]
		if i==3 and spell_mode!="":
			key="F  %d%%"%mini(100,int(stored/3.9)) if spell_mode=="nova" else "F  x%d"%echoes''')
rep('var want_vault=0.', 'var want_vault=0.\nvar mantle_speed=0.')
cut('	for b in cover:\n		var top=2.105','	return false\n\nfunc _physics_process', '''	for offset in [1.32,.82,.59]:
		var aim=p+wish*offset
		var ray=PhysicsRayQueryParameters3D.create(aim+Vector3.UP*2.64,aim+Vector3.UP*.11,1,[motor.get_rid()])
		var contact=get_world_3d().direct_space_state.intersect_ray(ray)
		if contact.is_empty() or contact.normal.y<.82:continue
		var ledge=contact.position
		var h=ledge.y-p.y
		if h<.24 or h>2.53:continue
		if abs(ledge.x)>10.16 or abs(ledge.z)>42.:continue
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
''')
rep('if (jump_buffer>0 or want_vault>0 or (Input.is_physical_key_pressed(KEY_SPACE) and not grounded)) and vault_time<=0:', 'if want_vault<.215 and Input.is_physical_key_pressed(KEY_SPACE) and not grounded and vault_time<=0 and spring<=0:')
rep('vault_time=maxf(0,vault_time-dt)','vault_time=maxf(0,vault_time-dt*(1.15+.04*mantle_speed))')
rep('locomotion=wish*6.4','locomotion=wish*mantle_speed')
rep('if jump_buffer>0:', 'if jump_buffer>0:')
rep('if a.kind<2:a.action=1.', 'if a.kind<2:a.action=1.')
rep('var tilt=.042*breath','var tilt=.064*breath')
rep('if mode=="select":\n		roster_draw()', 'if mode=="select":\n		roster_draw()')
rep('if a.kind>=2 and (target', 'if a.kind>=2 and (target') if 'if a.kind>=2 and (target' in s else None
write('main.gd',s)
s+='\n'+Path('set.gd').read_text(encoding="utf-8-sig")
rep('setup_lane()\n	progress.load','setup_lane()\n\tstreet_atmosphere()\n\tprogress.load')
rep('building.position=Vector3(b.x,0,b.z)','''building.position=Vector3(b.x,0,b.z)
		contact(building,5.,6.4,.046)
		if building.name.begins_with("CableCar"):
			for j in [-1,1]:
				var lamp=OmniLight3D.new()
				building.add_child(lamp)
				lamp.light_color=Color("ffb975")
				lamp.light_energy=1.44
				lamp.omni_range=3.35
				lamp.position=Vector3(0,.82,j*2.15)''')
rep('a.rig=sk','a.rig=sk\n\t\tcontact(node,1.35,1.06,.049)')
rep('var tilt=.064*breath','var tilt=.064*breath')
rep('if priority>0 and not hero:', 'if priority>0 and not hero:')
rep('if skill','if skill') if False else None
rep('var moving=nearest>(13 if a.kind else [10,7,17,4][a.role])', '''var moving=nearest>(13 if a.kind else [10,7,17,4][a.role])
			if a.side<0 and not a.kind and not moving and a.stun<=0:
				var lane_offset=sin(elapsed*1.94+a.lane*2.)*(.46 if a.role!=3 else .85)
				a.node.position.x=move_toward(a.node.position.x,clampf(a.lane+lane_offset,-3.22,3.22),dt*.84)''')
rep('var n=int(duration*22050)','var n=int(duration*22050)')
rep('if not hero else','if not hero else')
rep('WASD   Move     SPACE   Jump     SHIFT   Dash     R   Reload','WASD / ZQSD   Move     SPACE ×2   Jump     SHIFT   Dash')
rep('B    Buy relics and improve your abilities','C   Slide      R   Reload      V   Melee      B   Shop')
rep('Advance within 18 m of the objective.', 'Hold Space at a ledge to mantle. Dash in the air.')
rep('Bring friendly sentinels to weaken its armor.', 'Escort sentinels to weaken armor. Fight within 18 m.')
s=s.replace('WASD / ZQSD   Move     SPACE Ã—2','WASD / ZQSD   Move     SPACE x2')
write("main.gd",s)
