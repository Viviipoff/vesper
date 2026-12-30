extends RefCounted

func build(s):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		for i in 9:
			var u=i/8.
			var chord=.23*(1.-u*u)+.007
			for edge in [-1,1]:
				st.set_uv(Vector2(u,float(edge+1)*.5))
				st.add_vertex(Vector3(.21*u*u+chord*edge,.21*sin(PI*u),side*u*1.17))
			if i:
				var k=i*2+(18 if side==1 else 0)
				for idx in [k-2,k-1,k,k,k-1,k+1]:st.add_index(idx)
	var mesh=st.commit()
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://gulls.gdshader")
	for site in s.ROUTES[1]:
		var group=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh
		mm.instance_count=13
		for i in 13:mm.set_instance_transform(i,Transform3D.IDENTITY)
		group.position=site
		group.multimesh=mm
		group.custom_aabb=AABB(Vector3(-80,10,-80),Vector3(160,28,160))
		group.material_override=mat
		group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.g.add_child(group)