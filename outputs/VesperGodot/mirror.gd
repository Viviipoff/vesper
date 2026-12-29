extends SubViewport

var eye=Camera3D.new()
var source:Camera3D
var mirrors=[]

func setup(camera,street):
	source=camera
	size=Vector2i(960,540)
	use_hdr_2d=true
	render_target_update_mode=UPDATE_ALWAYS
	eye.cull_mask=1
	eye.environment=camera.environment.duplicate()
	eye.environment.ssr_enabled=false
	eye.environment.volumetric_fog_enabled=false
	eye.environment.ssao_enabled=false
	eye.environment.glow_enabled=false
	eye.environment.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	eye.environment.tonemap_exposure=1.
	add_child(eye)
	if street is MeshInstance3D:
		street.material_override.set_shader_parameter("canal",get_texture())
		mirrors.append(street.material_override)
		return
	for part in street.get_children():
		var mat=part.material_override
		if mat is ShaderMaterial and mat.shader==preload("res://rainstone.gdshader"):
			part.layers=2
			mat.set_shader_parameter("canal",get_texture())
			mirrors.append(mat)

func sync(active):
	render_target_update_mode=UPDATE_ALWAYS if active else UPDATE_DISABLED
	for mat in mirrors:mat.set_shader_parameter("live",active)
	if not active:return
	var axis=Vector3(1,-1,1)
	eye.position=source.global_position*axis
	eye.basis=Basis(source.global_basis.x*axis,-source.global_basis.y*axis,source.global_basis.z*axis)
	eye.fov=source.fov
	eye.near=.04
	eye.far=170.
