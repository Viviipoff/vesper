from pathlib import Path
out=Path('../outputs/VesperGodot')
s=Path('paint1.txt').read_text('utf8')
s=s.replace("float vertical=dot(n,normalize(vec3(-.25,.84,.21)));","""float visibility=mix(.26,1.05,smoothstep(.02,.94,COLOR.r));
 vec3 world_n=normalize(mat3(INV_VIEW_MATRIX)*n);
 float vertical=dot(world_n,normalize(vec3(-.58,.81,.31)));""")
s=s.replace('base*=mix(.9,1.14,plane);','''float face=smoothstep(-.69,.88,vertical);
 vec3 shadow=vec3(.39,.46,.64);
 vec3 sun=vec3(1.37,1.22,1.03);
 base*=mix(shadow,sun,.65*face+.35*plane)*visibility;
 float cloth=(.5+.5*world_n.y)*visibility;
 float mark=smoothstep(.51,.69,vertical+dry*.15);
 base+=vec3(.072,.06,.044)*metal*mark*visibility;''')
s=s.replace('vec3 bounce=vec3(.022,.026,.046)*(.28+.69*focus);','''vec3 bounce=mix(vec3(.006,.006,.014),vec3(.048,.059,.093),cloth*cloth)*(.23+.65*focus);
 bounce+=vec3(.045,.03,.016)*smoothstep(.59,.87,vertical)*visibility*focus;
 bounce+=vec3(.031,.052,.086)*smoothstep(.52,.92,dot(n,normalize(vec3(.83,.43,-.23))))*focus*visibility;
 ''').replace('base*(.11+.18*focus)','base*(.12+.09*focus)').replace('base*inkline','base*inkline*1.12').replace('ATTENUATION,.66)*.72','ATTENUATION,.86)*.89').replace('float band=.20','float band=.24')
s=s.replace('float paint=clamp(.65*broad+.35*dry,0.,1.);','float paint=clamp(.65*broad+.35*dry,0.,1.);').replace('ink*=.80+.42*paint','ink*=.56+.83*paint')
(out/'gouache.gdshader').write_text(s,'utf8')
s=Path('etch1.txt').read_text('utf8').replace('strength=.63','strength=.44').replace('color-blur)*.26','color-blur)*.16')
(out/'engraving.gdshader').write_text(s,'utf8')
s=(out/'gouache.gdshader').read_text('utf8')
s=s.replace('float dry=texture(fibers,brush_uv*vec2(2.1,4.7)).g;', 'float dry=texture(fibers,brush_uv*vec2(2.1,4.7)).r;')
s=s.replace('float patina=metal*smoothstep(.53,.69,broad)*.28;', '''float aged=metal*smoothstep(.0,.123,ink.r-ink.b);
 float patina=aged*(.10+.56*(1.-visibility))*smoothstep(.56,.85,broad);
 base=mix(base,vec3(tone)*vec3(1.11,1.,.81),aged*.38);
 base*=1.-metal*.205;
 base*=mix(.78,1.08,smoothstep(.24,.81,paint));''')
s=s.replace('ink*=.56+.83*paint','ink*=.54+.82*paint').replace('vec3(.51,.91,1.14)+vec3(.004,.012,.014)','vec3(.27,.75,.98)+vec3(.006,.026,.026)')
s=s.replace('float mark=smoothstep(.51,.69,vertical+dry*.15);','float mark=smoothstep(.64,.87,vertical+dry*.19);')
s=s.replace('vec3(.072,.06,.044)*metal*mark','vec3(.081,.077,.058)*metal*mark')
s=s.replace('bounce+=vec3(.045,.03,.016)','''bounce+=vec3(.053,.054,.072)*focus*visibility*(.16+.84*smoothstep(-.26,.84,dot(n,normalize(vec3(-.84,.55,.09)))));
 bounce+=vec3(.045,.03,.016)''')
s=s.replace('bounce*(1.-min(1.,tone*5.))','bounce*(1.-smoothstep(.004,.145,tone))')
s=s.replace('vec3(.006,.006,.014)','vec3(.004,.004,.012)')
s=s.replace('NORMAL_MAP_DEPTH=bump;', 'NORMAL_MAP_DEPTH=bump;')
(out/'gouache.gdshader').write_text(s,'utf8')
s=(out/'main.gd').read_text('utf8')
s=s.replace('art.maps("worn_asphalt")[2]', 'art.maps("metal_plate_02")[2]').replace('keylight.light_energy=.079','keylight.light_energy=.03')
s=s.replace('Vector3(.048,.048,.42)','Vector3(.048,.048,.42)').replace('Color(.02,.015,.04,.73*','Color(.009,.007,.02,.89*')
s=s.replace('art.maps("metal_plate_02")[2])','art.maps("metal_plate_02" if m.metallic>.29 else "brown_leather")[2])')
s=s.replace('8. if id=="City" else 1.', '4. if id=="City" else (.48 if id in ["Oracle","Kiln","Watch","Hex","Lancer"] else 1.)')
s=s.replace('p.y=168 if d>4.5 else (135 if notice<=0 else 163)','p.y=168 if d>4.5 else (135 if notice<=0 else 163)')
s=s.replace('m.normal_scale*.55','m.normal_scale*.66')
s=s.replace('halo.pixel_size=.032','halo.pixel_size=.026')
s=s.replace('paper.emission_energy_multiplier=.64','paper.emission_energy_multiplier=.51')
s=s.replace('font.font_weight=650','font.font_weight=650\n	font.oversampling=1.5')
(out/'main.gd').write_text(s,'utf8')
