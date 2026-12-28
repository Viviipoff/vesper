from pathlib import Path
out=Path('../outputs/VesperGodot')
s=Path("v50.gd").read_text('utf8')
def rep(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
def cut(a,b,c):
 global s
 i=s.index(a);s=s[:i]+c+s[s.index(b,i):]
rep('Nocturne 5.0','Gouache 6.0')
rep('N O C T U R N E    5 . 0','G O U A C H E    6 . 0')
rep('	art.model("street",self)','''	var buildings=art.model("street",self)
	for piece in buildings.get_children():
		var mat=piece.material_override
		if not mat.transparency and not mat.emission_enabled and mat.shading_mode!=BaseMaterial3D.SHADING_MODE_UNSHADED:
			piece.material_override=paint(mat,"City")''')
rep('	cam.near=.025','''	cam.near=.025
	etch()''')
rep('			for i in piece.mesh.get_surface_count():','			for i in piece.mesh.get_surface_count():')
rep('		var packed=PackedScene.new()', '''				piece.mesh.surface_set_material(i,paint(m,id))
		var packed=PackedScene.new()''')
cut('					dyed.albedo_color=','					skin.set_surface_override_material','''					dyed.set_shader_parameter("pigment",Color("127388"))
					if "Signal" in material.resource_name:
						dyed.set_shader_parameter("flame",BLUE)
						dyed.set_shader_parameter("pigment",BLUE)
''')
rep('env.ssr_enabled=true','env.ssr_enabled=false')
rep('cam.environment.ssr_enabled=detail_mode','cam.environment.ssr_enabled=false')
rep('env.ssao_radius=.92','env.ssao_radius=.74')
rep('env.ssao_intensity=2.1','env.ssao_intensity=2.6')
rep('env.tonemap_exposure=1.06','env.tonemap_exposure=.98')
rep('env.fog_light_color=Color("805789")','env.fog_light_color=Color("636683")')
rep('env.fog_density=.008','env.fog_density=.0095')
rep('env.ambient_light_color=Color("8da3e5")','env.ambient_light_color=Color("8da1d1")')
rep('source.light_energy=8.5','source.light_energy=6.9')
rep('lamp.light_energy=11.2','lamp.light_energy=7.')
rep('light.light_color=Color("ffb065") if not i else Color("bbcaff")','light.light_color=Color("ffdaa2") if not i else Color("9cb5ec")')
rep('light.light_energy=.78 if not i else .41','light.light_energy=1.03 if not i else .36')
rep('Viewport.MSAA_2X if detail_mode else Viewport.MSAA_DISABLED','Viewport.MSAA_4X if detail_mode else Viewport.MSAA_2X')
rep('Viewport.SCREEN_SPACE_AA_DISABLED if detail_mode else Viewport.SCREEN_SPACE_AA_FXAA','Viewport.SCREEN_SPACE_AA_DISABLED')
rep('m.roughness=.38','m.roughness=.95\n	m.metallic_specular=0.')
rep('paper.roughness=.73','paper.roughness=1.\n		paper.metallic_specular=0.')
rep('wall.albedo_color=Color("a9a0a9")','wall.albedo_color=Color("a9a0a9")\n			gallery.material_override=paint(wall,"City")')
s+="""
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
	brush.set_shader_parameter("fibers",art.maps("worn_asphalt")[2])
	brush.set_shader_parameter("repeat_uv",Vector2(m.uv1_scale.x,m.uv1_scale.y))
	if m.normal_enabled:
		brush.set_shader_parameter("relief",m.normal_texture)
		brush.set_shader_parameter("bump",m.normal_scale*.55)
	brush.set_shader_parameter("metal",m.metallic)
	brush.set_shader_parameter("focus",1. if id in ["Oracle","Hex","Kiln","Watch","Lancer","Rook","Wisp","Vicar"] else .0)
	brush.set_shader_parameter("scale",8. if id=="City" else 1.)
	paper_cache[m]=brush
	return brush

func etch():
	var overlay=MeshInstance3D.new()
	var screen=QuadMesh.new()
	screen.size=Vector2(2,2)
	overlay.mesh=screen
	overlay.extra_cull_margin=4096.
	overlay.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink=ShaderMaterial.new()
	ink.shader=preload("res://engraving.gdshader")
	ink.render_priority=-127
	overlay.material_override=ink
	cam.add_child(overlay)
"""
(out/'main.gd').write_text(s,'utf8')
conf=Path('project50.txt').read_text('utf8').replace('window/stretch/mode=', 'window/size/window_width_override=1920\nwindow/size/window_height_override=1080\nwindow/stretch/mode=')
(out/'project.godot').write_text(conf,'utf8')

