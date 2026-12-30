extends RefCounted

var shapes=[]
var groups=[]
var rng=RandomNumberGenerator.new()

func setup(seed_value,alpine=false):
	rng.seed=seed_value
	for variant in 6:
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var count=48 if alpine else 13+variant
		var lean=rng.randf_range(-.21,.21)
		var ridges=[]
		for j in count:ridges.append(rng.randf_range(.8,1.18))
		for y in 8:
			var v=y/7.
			var level=-.54+v*1.04
			var width=[.35,.49,.53,.52,.49,.43,.31,.0][y]
			for i in count:
				var a=i*TAU/count+v*.21
				var shape=width*ridges[i]*(1.+.085*sin(i*3.1+y*1.7))
				var p=Vector3(cos(a)*shape+lean*level,level+width*.13*sin(i*4.3+y),sin(a)*shape)
				if alpine:
					var slope=pow(1.-v,1.34)
					var rib=.83+.19*cos(a*7.+variant+v)+.09*sin(a*12.-v*3.)
					var r=slope*rib*ridges[i]*.62
					p=Vector3(r*cos(a)+lean*v,v-.06+sin(PI*v)*(.044*sin(a*9.+v)+.07*cos(a*4.)),r*sin(a))
				st.add_vertex(p)
				if y>0:
					var here=y*count+i
					var near=y*count+(i+1)%count
					for idx in [here-count,near-count,here]:st.add_index(idx)
					if y<7:
						for idx in [here,near-count,near]:st.add_index(idx)
		st.generate_normals()
		shapes.append(st.commit())
		groups.append([])

func place(p,size,yaw,tilt):
	var idx=rng.randi_range(0,5)
	var basis=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,tilt)*Basis.from_scale(size)
	groups[idx].append(Transform3D(basis,p))

func flush(s,b):
	var material=ShaderMaterial.new()
	material.shader=preload("res://cliff.gdshader")
	material.set_shader_parameter("biome",s.chapter)
	material.set_shader_parameter("relief",s.g.art.maps("cobblestone_floor_03")[1])
	material.set_shader_parameter("stone",s.g.art.maps("cobblestone_floor_03")[0])
	material.set_shader_parameter("grain",s.g.art.maps("brown_leather")[0])
	for i in groups.size():
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=shapes[i]
		mm.instance_count=groups[i].size()
		for j in groups[i].size():mm.set_instance_transform(j,groups[i][j])
		var layer=MultiMeshInstance3D.new()
		layer.multimesh=mm
		layer.material_override=material
		s.g.add_child(layer)
