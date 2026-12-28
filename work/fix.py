from pathlib import Path
out=Path('../outputs/VesperGodot')
s=Path('baseline/main.gd').read_text(encoding="utf-8-sig")
def rep(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
def cut(a,b,t):
 global s
 i=s.index(a);s=s[:i]+t+s[s.index(b,i):]
s+='\n'+Path('motor.gd').read_text(encoding='utf-8-sig')
rep('var env=Environment.new()', 'build_collision()\n\tvar env=Environment.new()')
rep('func reset():','func reset():\n\tfor pair in objective_bodies:pair[0].collision_layer=1')
rep('cam.position=Vector3(0,1.55,16)','cam.position=Vector3(0,1.55,16)\n\t\twarp_camera()')
rep('cam.position=Vector3(0,1.55,29)','cam.position=Vector3(0,1.55,29)\n\t\t\twarp_camera()')
rep('if cam.position.y<=surface(cam.position)+1.56:vy=7.6','jump_buffer=.13')
rep('dash=.175','dash=.18')
cut('func free_at(p):','func pos(a):','')
cut('	var movement=dir*dt','	if 7 in bag:', '	if is_processing():track_camera(dt)\n')
rep('walk+=dt*dir.length()*10','var bob=visual_step*(1.-zoom*.84)')
rep('.007*sin(walk)', '.006*sin(walk)*bob+sway.x')
rep('.005*cos(walk*2)', '.004*cos(walk*2)*bob+sway.y-.26*landing')
rep('func _input(e):','''func _input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed:
			trigger=false
			click_lock=false
		elif mode=="play" and dead<=0:
			click_lock=false
			trigger=true
			pending_shot=.15
			return''')
rep('func pause():','func pause():\n\tstop_shooting()')
rep('mode="market"\n','mode="market"\n		stop_shooting()\n')
rep('func close_market():','func close_market():\n\tstop_shooting()')
rep('dead=4.', 'stop_shooting()\n\t\t\tdead=4.')
rep('if not click_lock and Input.is_mouse_button_pressed(1) and reload_time<=0 and cooldown[3]<=0:fire()', 'attempt_shot(dt)')
rep('cam.rotation.y-=e.relative.x*k','sway=(sway+e.screen_relative*.00018).limit_length(.014)\n\t\tcam.rotation.y-=e.screen_relative.x*k')
rep('e.relative.y*k','e.screen_relative.y*k')
rep('a.node.hide()\n	if not test:', '''a.node.hide()
	if a.kind>=2:
		for pair in objective_bodies:
			if pair[1]==a.side and pair[2]==a.kind:pair[0].collision_layer=0
	if not test:''')
rep('if pos(a).distance_to(cam.position)>18:\n				message("PUSH WITH YOUR SENTINELS")\n				return','if pos(a).distance_to(cam.position)>18:\n\t\t\t\td*=.23')
rep('cooldown[3]=.16','cooldown[3]=0.')
rep('audio.stream=sounds[freq]', 'audio.stream=sounds[freq]\n\taudio.volume_db=-17 if freq in [64,78] else -4')
rep('		if a.side>0 or a.hp<=0:continue\n		var distance=(pos(a)-o).dot(dir)', '		if a.side>0 or a.hp<=0:continue\n		var distance=(pos(a)-o).dot(dir)')
cut('		var distance=(pos(a)-o).dot(dir)','	beam(gun.to_global', '''		var h=[1.78,2.77,6.1,6.6][a.kind]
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
''')
rep('if e is InputEventKey and e.pressed and not e.echo:\n		if e.keycode==KEY_F11:', '''if e is InputEventKey and e.physical_keycode==KEY_CTRL and not e.echo and mode=="play":
		trigger=e.pressed
		if e.pressed:pending_shot=.15
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:''')
rep('LMB   Fire     RMB   Focus     ESC   Pause     F11   Fullscreen','LMB / Ctrl   Fire     RMB   Focus     ESC   Pause     F11   Fullscreen')
def save():(out/'main.gd').write_text(s,encoding="utf-8")
save()

s+='\n'+Path('lights.gd').read_text(encoding="utf-8-sig")
cut('	var moon=MeshInstance3D.new()', '	add_child(cam)', '	dusk(env)\n')
rep('light.light_energy=1.04 if not i else .32', 'light.light_energy=.78 if not i else .41')
rep('Color("ffcf98") if not i else Color("ffdcc0")', 'Color("ffb065") if not i else Color("bbcaff")')
rep('muzzle.light_energy=.24','muzzle.light_energy=.085')
rep('muzzle.light_energy=.23','muzzle.light_energy=.085')
rep('V E S P E R    /    T H E   B E L L   W A R','V E S P E R    /    A F T E R D A R K    2 . 0')
save()
p=out/'project.godot'
p.write_text(p.read_text(encoding="utf-8-sig").replace('gl_compatibility','forward_plus'),encoding='utf8')
art=Path('baseline/art.gd').read_text(encoding='utf-8-sig')
art=art.replace('		mats[id]=mat','''		if id=="11":
			mat.roughness=.235
			mat.metallic=.23
			mat.normal_enabled=true
			var relief=mat.albedo_texture.get_image()
			relief.bump_map_to_normal_map(1.65)
			relief.generate_mipmaps()
			mat.normal_texture=ImageTexture.create_from_image(relief)
			mat.normal_scale=.6
		if id=="12":
			mat.roughness=.38
			mat.albedo_color=Color("343448")
		if id in ["9","10"]:
			mat.emission_enabled=true
			mat.emission_texture=mat.albedo_texture
			mat.emission=Color("ffbe77")
			mat.emission_energy_multiplier=.72
		mats[id]=mat''')
(out/'art.gd').write_text(art,encoding="utf8")
rep('var sky_shader=Shader.new()', '''var image=Image.create(128,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var r=Vector2(x-64,y-64).length()/64.
			image.set_pixel(x,y,Color(1.,.51,.19,pow(maxf(0.,1.-r),3.)*.52))
	var soft=ImageTexture.create_from_image(image)
	var sky_shader=Shader.new()''')
rep('source.position=Vector3(side*6.86,3.7,i*8)','''source.position=Vector3(side*6.86,3.7,i*8)
			var halo=Sprite3D.new()
			halo.texture=soft
			halo.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			halo.pixel_size=.032
			halo.position=Vector3(side*6.86,4.11,i*8)
			halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(halo)''')
rep('source.light_energy=5.1','source.light_energy=8.5')
rep('env.glow_intensity=.74','env.glow_intensity=.89')
rep('env.glow_bloom=.058','env.glow_bloom=.044')
rep('env.fog_density=.011','env.fog_density=.008')
rep('if victim:\n		var old=victim.hp','''if victim:
		var old=victim.hp''')
rep('if old>victim.hp:\n			connects+=1','''if old>victim.hp:
			if not practice:
				var point=o+dir*length
				var flash=COLORS[hero] if not critical else GOLD
				for j in 6:
					var v=Vector3(randf_range(-1.,1.),randf_range(-1.,1.),randf_range(-1.,1.)).normalized()
					beam(point+v*.035,point+v*randf_range(.1,.32),flash,.023)
				sfx(1240 if critical else 867,.048)
			connects+=1''')
rep('beam(gun.to_global(Vector3(0,0,-.74)),o+dir*length,GOLD,.009)','''var muzzle_pos=gun.to_global(Vector3(0,0,-.91 if hero==2 else -.71))
	if zoom<.8 or hero!=2:
		beam(muzzle_pos,o+dir*length,COLORS[hero],.0045)
		for j in 4:
			beam(muzzle_pos,muzzle_pos+dir*.091+Vector3(randf_range(-.023,.023),randf_range(-.023,.023),0),GOLD,.009)
	else:
		beam(o+dir*.6-Vector3.UP*.1,o+dir*length,GOLD,.003)''')
rep('if a.hp<=0 or mode!="play":return','if a.hp<=0 or mode!="play":return')
rep('if mode!="play" and','if mode!="play" and') if False else None
rep('var pending_shot=0.', 'var pending_shot=0.')
rep('B   SHOP     /     V   MELEE     /     SIDE RAMPS   PICKUPS', 'LMB / CTRL   FIRE      /      B   SHOP      /      V   MELEE')
save()
p=out/'atelier.gd'
a=Path('baseline/atelier.gd').read_text(encoding="utf-8-sig").replace('else -.393*sign(i)','else .393*sign(i)')
a=a.replace('var ball=SphereMesh.new()', '''var enamel=ShaderMaterial.new()
	enamel.shader=preload("res://enamel.gdshader")
	materials[0]=enamel
	materials[1].emission_enabled=true
	materials[1].emission=Color(.19,.095,.026)
	var ball=SphereMesh.new()''').replace('rod.radial_segments=12','rod.radial_segments=24')
p.write_text(a,encoding='utf8')

rep('env.glow_enabled=true','env.glow_enabled=false')
rep('light.light_angular_distance=4.2','light.light_angular_distance=.68')
rep('if ticks>12 and ticks<80:cam.position.z-=.143','if ticks>12 and ticks<80:\n\t\tcam.position.z-=.143\n\t\twarp_camera()')
rep('if is_processing():track_camera(dt)','if is_processing():track_camera(dt)')
rep('if mode!="play" and','if mode!="play" and') if False else None
rep('var k=.002*','var k=.00166*')
rep('if a.side>0 or a.hp<=0:continue\n		var h=', 'if a.side>0 or a.hp<=0:continue\n		var h=')
rep('if not click_lock and (trigger or pending_shot>0)','if not click_lock and (trigger or pending_shot>0)')
rep('func stop_shooting():','func stop_shooting():')
save()
