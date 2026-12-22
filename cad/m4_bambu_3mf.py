import sys, os, json, zipfile, uuid, struct, numpy as np, trimesh
TPL=sys.argv[1] if len(sys.argv)>1 else '/tmp/bz/s'  # entpacktes Bambu-Projekt als Vorlage
def load(p):
    m=trimesh.load(p); m.merge_vertices()
    b=m.bounds; c=[(b[0][0]+b[1][0])/2,(b[0][1]+b[1][1])/2,b[0][2]]
    m.apply_translation([-c[0],-c[1],-c[2]]); return m
def obj_model(oid, m):
    v='\n'.join(f'     <vertex x="{x:.5f}" y="{y:.5f}" z="{z:.5f}"/>' for x,y,z in m.vertices)
    t='\n'.join(f'     <triangle v1="{a}" v2="{b}" v3="{c}"/>' for a,b,c in m.faces)
    return f'''<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" requiredextensions="p">
 <metadata name="BambuStudio:3mfVersion">1</metadata>
 <resources>
  <object id="{oid}" p:UUID="{uuid.uuid4()}" type="model">
   <mesh>
    <vertices>
{v}
    </vertices>
    <triangles>
{t}
    </triangles>
   </mesh>
  </object>
 </resources>
 <build/>
</model>
'''
def build(out, plates, colour, ftype_settings=None):
    # plates: list of (name, [(file, label, dx, dy, rotz)])
    files={}; items=[]; comps=[]; ms_objs=[]; ms_plates=[]; rels=[]
    n=0; ident=1000
    for pi,(pname, parts) in enumerate(plates):
        col, row = pi % 2, pi // 2
        ox, oy = 128 + col*307.2, 128 - row*307.2
        insts=[]
        for f,label,dx,dy,rz in parts:
            n+=1; mesh_id=2*n-1; obj_id=2*n
            m=load(f)
            if rz: m.apply_transform(trimesh.transformations.rotation_matrix(np.radians(rz),[0,0,1]))
            files[f'3D/Objects/object_{n}.model']=obj_model(mesh_id,m)
            rels.append(f' <Relationship Target="/3D/Objects/object_{n}.model" Id="rel-{n}" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>')
            comps.append(f'''  <object id="{obj_id}" p:UUID="{uuid.uuid4()}" type="model">
   <components>
    <component p:path="/3D/Objects/object_{n}.model" objectid="{mesh_id}" p:UUID="{uuid.uuid4()}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>
   </components>
  </object>''')
            items.append(f'  <item objectid="{obj_id}" p:UUID="{uuid.uuid4()}" transform="1 0 0 0 1 0 0 0 1 {ox+dx:.4f} {oy+dy:.4f} 0" printable="1"/>')
            extra = '\n    <metadata key="sparse_infill_density" value="100%" />' if 'Deckel' in label or 'Ritzel' in label else ''   # klarer Deckel: voll gefüllt
            if VAR=='e1' and any(k in label for k in ('Sockel','Trog','Faecherring','Napf','Turm','Schale')): extra+='\n    <metadata key="layer_height" value="0.28" />'   # große Teile gröber: -2 h
            ms_objs.append(f'''  <object id="{obj_id}">
    <metadata key="name" value="{label}" />
    <metadata key="extruder" value="1" />{extra}
    <metadata face_count="{len(m.faces)}" />
    <part id="{mesh_id}" subtype="normal_part" uuid="{uuid.uuid4()}">
      <metadata key="name" value="{label}" />
      <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1" />
      <mesh_stat face_count="{len(m.faces)}" edges_fixed="0" degenerate_facets="0" facets_removed="0" facets_reversed="0" backwards_edges="0" />
    </part>
  </object>''')
            insts.append(f'<model_instance><metadata key="object_id" value="{obj_id}" /><metadata key="instance_id" value="0" /><metadata key="identify_id" value="{ident}" /></model_instance>'); ident+=1
        ms_plates.append(f'<plate><metadata key="plater_id" value="{pi+1}" /><metadata key="plater_name" value="{pname}" /><metadata key="locked" value="false" /><metadata key="filament_map_mode" value="Auto For Flush" /><metadata key="gcode_file" value="" /><metadata key="thumbnail_file" value="" /><metadata key="thumbnail_no_light_file" value="" /><metadata key="top_file" value="" /><metadata key="pick_file" value="" />{"".join(insts)}</plate>')
    top=open(f'{TPL}/3D/3dmodel.model').read()
    head=top[:top.index(' <resources>')]
    files['3D/3dmodel.model']=head+' <resources>\n'+'\n'.join(comps)+'\n </resources>\n <build p:UUID="'+str(uuid.uuid4())+'">\n'+'\n'.join(items)+'\n </build>\n</model>\n'
    files['3D/_rels/3dmodel.model.rels']='<?xml version="1.0" encoding="UTF-8"?>\n<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n'+'\n'.join(rels)+'\n</Relationships>'
    files['Metadata/model_settings.config']='<?xml version="1.0" encoding="UTF-8"?>\n<config>\n'+'\n'.join(ms_objs)+'\n  '+''.join(ms_plates)+'<assemble>\n  </assemble>\n</config>\n'
    ps=json.load(open(f'{TPL}/Metadata/project_settings.config'))
    ps['filament_colour']=[colour]
    files['Metadata/project_settings.config']=json.dumps(ps,indent=4)
    files['Metadata/slice_info.config']=open(f'{TPL}/Metadata/slice_info.config').read()
    files['[Content_Types].xml']=open(f'{TPL}/[Content_Types].xml').read()
    files['_rels/.rels']='<?xml version="1.0" encoding="UTF-8"?>\n<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>\n</Relationships>'
    with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED) as z:
        for k,v in files.items(): z.writestr(k,v)
    print(out, os.path.getsize(out))
VAR=os.environ.get('M4VAR','m4')   # m4, m4s (schmal) oder e1 (elektrisch)
S=os.path.join(os.path.dirname(os.path.abspath(__file__)),'stl-'+VAR)+'/'
O=sys.argv[2] if len(sys.argv)>2 else '/tmp/gen/out/'; os.makedirs(O,exist_ok=True)
# Alles in einer Datei, Farben egal: 5 Platten (E1: 4), kleine Teile in den offenen Mitten der Ringteile
if VAR=='e1':
 build(O+'Pillendose_E1_alle_Teile.3mf',[
 ('1 Sockel + Ausgabeschale + Ritzel',[(S+'sockel.stl','01_Sockel',-40,36,0),(S+'tray.stl','10_Ausgabeschale',-80,-90,0),(S+'ritzel.stl','06_Ritzel',0,-90,0)]),
 ('2 Trog + Bedienplatte',[(S+'trog.stl','02_Trog',0,0,0),(S+'boxcover.stl','07_Bedienplatte',0,1,0)]),
 ('3 Faecherring + Turm + Napf',[(S+'carousel.stl','03_Faecherring',-43,43,0),(S+'turm.stl','05_Turm',-43,43,0),(S+'napf.stl','04_Napf',64,-64,0)]),
 ('4 Deckel + Steuerbox',[(S+'lid.stl','09_Deckel',-40,40,0),(S+'box.stl','08_Steuerbox',66,-66,0)]),
 ],'#808080')
else:
 build(O+('Pillendose_M4_alle_Teile.3mf' if VAR=='m4' else 'Pillendose_M4s_alle_Teile.3mf'),[
  ('1 Sockel',[(S+'sockel.stl','01_Sockel',0,0,0)]),
  ('2 Trog + Rastbolzen',[(S+'trog.stl','02_Trog',0,0,0),(S+'plunger.stl','06_Rastbolzen',0,0.45,0)]),
  ('3 Faecherring + Taste',[(S+'carousel.stl','03_Faecherring',0,0,0),(S+'slider.stl','07_Taste',0,0,0)]),
  ('4 Deckel + Ausgabeschale (Deckel 0,20 mm)',[(S+'lid.stl','04_Deckel',0,0,0),(S+'tray.stl','08_Ausgabeschale',0,0,0)]),
  ('5 Napf + Steuerbox + Bedienplatte + Schaltrad',[(S+'napf.stl','11_Napf',-64,64,0),(S+'box.stl','09_Steuerbox',64,64,0),(S+'boxcover.stl','10_Bedienplatte',-64,-64,0),(S+'wheel.stl','05_Schaltrad',64,-64,0)]),
  ('6 Blindkappe (nur mechanische Version)',[(S+'cap.stl','12_Blindkappe',0,0,0)]),
 ],'#808080')
