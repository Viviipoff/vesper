extends RefCounted

var templates={}
var textures={}
var mats={}
var meshes={}

func read_art():
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://art.json"))
	for id in data.materials:
		var v=data.materials[id]
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(v[0])
		if v[1]:
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		if v[2]>=0:
			var key=int(v[2])
			if not textures.has(key):
				var image=Image.load_from_file("res://%d.png"%key)
				image.generate_mipmaps()
				textures[key]=ImageTexture.create_from_image(image)
			mat.albedo_texture=textures[key]
			mat.uv1_scale=Vector3(v[3],v[4],1)
			mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if v[5]:
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		if v[0]=="c28849":
			mat.metallic=.24
			mat.roughness=.38
		if id=="11":
			surface(mat,"cobblestone_floor_03",Vector3(6,28,1),.27,.29)
			mat.albedo_color=Color("6b7198")
			mat.metallic=.08
		elif id=="12":
			surface(mat,"worn_asphalt",Vector3(1.25,27.5,1),.39,.35)
			mat.albedo_color=Color("998caa")
		elif v[2]==10:
			surface(mat,"brick_wall_001",Vector3(2.2,v[4]*1.64,1),.82,.77)
			mat.albedo_color=mat.albedo_color.lightened(.34)
		if id in ["9","10"]:
			mat.emission_enabled=true
			mat.emission_texture=mat.albedo_texture
			mat.emission=Color("ffbe77")
			mat.emission_energy_multiplier=.72
		if id in ["11","12"]:
			var wet=ShaderMaterial.new()
			wet.shader=preload("res://rainstone.gdshader")
			wet.set_shader_parameter("stone",mat.albedo_texture)
			wet.set_shader_parameter("grain",mat.roughness_texture)
			wet.set_shader_parameter("relief",mat.normal_texture)
			wet.set_shader_parameter("tiling",Vector2(mat.uv1_scale.x,mat.uv1_scale.y))
			wet.set_shader_parameter("tint",mat.albedo_color)
			mats[id]=wet
		else:mats[id]=mat
	for id in data.meshes:
		var g=data.meshes[id]
		var a=[]
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX]=PackedFloat32Array(g[0]).to_byte_array().to_vector3_array()
		a[Mesh.ARRAY_NORMAL]=PackedFloat32Array(g[1]).to_byte_array().to_vector3_array()
		for j in range(1,g[2].size(),2):g[2][j]=1-g[2][j]
		a[Mesh.ARRAY_TEX_UV]=PackedFloat32Array(g[2]).to_byte_array().to_vector2_array()
		g[3].reverse()
		a[Mesh.ARRAY_INDEX]=PackedInt32Array(g[3])
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		meshes[id]=mesh
	for id in data.models:
		var batches={}
		for entry in data.models[id]:
			var k=entry[0]+"_"+entry[1]
			if not batches.has(k):batches[k]=[]
			var m=entry[2]
			batches[k].append(Transform3D(Vector3(m[0],m[1],m[2]),Vector3(m[4],m[5],m[6]),Vector3(m[8],m[9],m[10]),Vector3(m[12],m[13],m[14])))
		templates[id]=[]
		for k in batches:
			var ids=k.split("_")
			var mm=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.mesh=meshes[ids[0]]
			mm.instance_count=batches[k].size()
			for j in mm.instance_count:mm.set_instance_transform(j,batches[k][j])
			templates[id].append([mm,mats[ids[1]]])

func model(id,parent):
	var root=Node3D.new()
	parent.add_child(root)
	for b in templates[id]:
		var part=MultiMeshInstance3D.new()
		part.multimesh=b[0]
		part.material_override=b[1]
		if b[1] is BaseMaterial3D and b[1].transparency!=0:part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(part)
	return root

var hides={}
func beast_hide(species):
	if not hides.has(species):
		var image=Image.load_from_file("res://surfaces/hide_%02d.png"%species)
		image.generate_mipmaps()
		hides[species]=ImageTexture.create_from_image(image)
	return hides[species]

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
