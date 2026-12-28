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

