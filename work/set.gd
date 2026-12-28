var shadow_img
var shade_mat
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

func street_atmosphere():
	var img=Image.create(96,96,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var r=Vector2(x-48,y-48).length()/48.
			img.set_pixel(x,y,Color(.02,.015,.04,.73*(1.-smoothstep(.15,.98,r))))
	shadow_img=ImageTexture.create_from_image(img)
	shade_mat=StandardMaterial3D.new()
	shade_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shade_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shade_mat.albedo_texture=shadow_img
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

