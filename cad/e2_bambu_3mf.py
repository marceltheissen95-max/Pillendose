"""Bambu-Studio-Projekte (A1, 0,4er Düse, PETG) für die E2 mit fertigen Platten und Einstellungen je Teil.
   python3 cad/e2_bambu_3mf.py <entpacktes Bambu-Projekt als Vorlage> <Zielordner>
Einstellungen: Arachne-Wände, weil Ringwände (1,2 mm) und Rippen (0,86 mm) damit ohne langsame Lückenfüllung voll werden; 3 Wände für
Motorpfosten, Haken und Zahnrad (bei den dünnen Teilen ohne Mehrzeit). 0,28 mm nur, wo es Zeit bringt und nichts gleiten oder kämmen muss."""
import sys, os, json, zipfile, uuid, trimesh
TPL, O = sys.argv[1], sys.argv[2]; S = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'stl-e2')
PROZESS = {'layer_height': '0.2', 'wall_generator': 'arachne', 'wall_loops': '3', 'brim_type': 'no_brim'}      # Abweichungen vom Standardprofil
GROB = {'layer_height': '0.28', 'top_shell_layers': '4'}
VOLL = {'sparse_infill_density': '100%'}
TEIL = {'sockel': {}, 'platte': {}, 'auffang': {}, 'treiber': {}, 'deckel': VOLL, 'ritzel': VOLL, 'clip': {**VOLL, 'brim_type': 'outer_only', 'brim_width': '4'},
        'schale': GROB, 'ring-1': GROB, 'ring-2': GROB, 'ring-3': GROB}
NAME = {'sockel': 'Sockel', 'platte': 'Bedienfeld', 'auffang': 'Auffangschale', 'treiber': 'Treiberring', 'deckel': 'Deckel', 'ritzel': 'Ritzel', 'clip': 'Mitnehmer',
        'schale': 'Schale', 'ring-1': 'Ring_1', 'ring-2': 'Ring_2', 'ring-3': 'Ring_3'}
def mesh(n):
    m = trimesh.load(f'{S}/{n}.stl'); m.merge_vertices(); b = m.bounds
    m.apply_translation([-(b[0][0] + b[1][0])/2, -(b[0][1] + b[1][1])/2, -b[0][2]]); return m
def build(out, titel, platten):
    F = {}; items = []; comps = []; objs = []; plates = []; rels = []; n = 0; U = lambda: str(uuid.uuid4()); spalten = 2 if len(platten) <= 4 else 3
    for pi, (pname, teile) in enumerate(platten):
        ox, oy = 128 + pi % spalten*307.2, 128 - pi//spalten*307.2; inst = []; box = []
        for t, x, y in teile:
            n += 1; mid, oid = 2*n - 1, 2*n; m = mesh(t); w, h = m.extents[:2]/2; r = float(TEIL[t].get('brim_width', 0))
            assert max(abs(x) + w, abs(y) + h) + r < 126, (pname, t, 'ragt über das Bett')
            for q in box: assert abs(x - q[0]) > w + q[2] + 3 or abs(y - q[1]) > h + q[3] + 3, (pname, t, 'zu nah')
            box.append((x, y, w + r, h + r))
            v = ''.join(f'<vertex x="{a:.5f}" y="{b:.5f}" z="{c:.5f}"/>' for a, b, c in m.vertices); f = ''.join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in m.faces)
            F[f'3D/Objects/object_{n}.model'] = f'<?xml version="1.0" encoding="UTF-8"?>\n<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" requiredextensions="p">\n <metadata name="BambuStudio:3mfVersion">1</metadata>\n <resources>\n  <object id="{mid}" p:UUID="{U()}" type="model"><mesh><vertices>{v}</vertices><triangles>{f}</triangles></mesh></object>\n </resources>\n <build/>\n</model>\n'
            rels.append(f' <Relationship Target="/3D/Objects/object_{n}.model" Id="rel-{n}" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>')
            comps.append(f'  <object id="{oid}" p:UUID="{U()}" type="model"><components><component p:path="/3D/Objects/object_{n}.model" objectid="{mid}" p:UUID="{U()}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/></components></object>')
            items.append(f'  <item objectid="{oid}" p:UUID="{U()}" transform="1 0 0 0 1 0 0 0 1 {ox + x:.4f} {oy + y:.4f} 0" printable="1"/>')
            ex = ''.join(f'\n    <metadata key="{k}" value="{w_}" />' for k, w_ in TEIL[t].items())
            objs.append(f'''  <object id="{oid}">
    <metadata key="name" value="{NAME[t]}" />
    <metadata key="extruder" value="1" />{ex}
    <metadata face_count="{len(m.faces)}" />
    <part id="{mid}" subtype="normal_part" uuid="{U()}">
      <metadata key="name" value="{NAME[t]}" />
      <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1" />
      <mesh_stat face_count="{len(m.faces)}" edges_fixed="0" degenerate_facets="0" facets_removed="0" facets_reversed="0" backwards_edges="0" />
    </part>
  </object>''')
            inst.append(f'<model_instance><metadata key="object_id" value="{oid}" /><metadata key="instance_id" value="0" /><metadata key="identify_id" value="{999 + n}" /></model_instance>')
        plates.append(f'<plate><metadata key="plater_id" value="{pi + 1}" /><metadata key="plater_name" value="{pname}" /><metadata key="locked" value="false" /><metadata key="filament_map_mode" value="Auto For Flush" /><metadata key="gcode_file" value="" /><metadata key="thumbnail_file" value="" /><metadata key="thumbnail_no_light_file" value="" /><metadata key="top_file" value="" /><metadata key="pick_file" value="" />{"".join(inst)}</plate>')
    kopf = open(f'{TPL}/3D/3dmodel.model').read(); kopf = kopf[:kopf.index(' <resources>')].replace('<metadata name="Title"></metadata>', f'<metadata name="Title">{titel}</metadata>')
    F['3D/3dmodel.model'] = kopf + ' <resources>\n' + '\n'.join(comps) + f'\n </resources>\n <build p:UUID="{U()}">\n' + '\n'.join(items) + '\n </build>\n</model>\n'
    R = '<?xml version="1.0" encoding="UTF-8"?>\n<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n'
    F['3D/_rels/3dmodel.model.rels'] = R + '\n'.join(rels) + '\n</Relationships>'
    F['_rels/.rels'] = R + ' <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>\n</Relationships>'
    F['Metadata/model_settings.config'] = '<?xml version="1.0" encoding="UTF-8"?>\n<config>\n' + '\n'.join(objs) + '\n  ' + ''.join(plates) + '<assemble>\n  </assemble>\n</config>\n'
    ps = json.load(open(f'{TPL}/Metadata/project_settings.config')); neu = {k: v for k, v in PROZESS.items() if str(ps[k]) != v}; ps.update(PROZESS)
    ps['different_settings_to_system'] = [';'.join(sorted(neu)), '', '']; ps['filament_colour'] = ['#808080']
    F['Metadata/project_settings.config'] = json.dumps(ps, indent=4)
    for k in ('Metadata/slice_info.config', '[Content_Types].xml'): F[k] = open(f'{TPL}/{k}').read()
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
        for k, v in F.items(): z.writestr(k, v)
    print(out, os.path.getsize(out)//1024, 'KB, geändert:', ps['different_settings_to_system'][0])
os.makedirs(O, exist_ok=True)
build(f'{O}/E2_1_Grundgeraet_mit_Ring_1.3mf', 'Pillendose E2, Grundgerät mit Ring 1', [
    ('1 Kleinteile', [('treiber', -65, 55), ('auffang', 22, 70), ('platte', 82, 70), ('ritzel', -20, -30), ('ritzel', 5, -30), ('clip', 30, -30), ('clip', 50, -30), ('clip', 70, -30)]),
    ('2 Sockel', [('sockel', 0, 0)]), ('3 Schale', [('schale', 0, 0)]), ('4 Ring 1', [('ring-1', 0, 0)]), ('5 Deckel', [('deckel', 0, 0)])])
build(f'{O}/E2_2_Erweiterung_Ring_2_und_3.3mf', 'Pillendose E2, Erweiterung mit Ring 2 und 3', [
    ('1 Schale fuer Ring 2', [('schale', 0, 0)]), ('2 Ring 2', [('ring-2', 0, 0)]), ('3 Schale fuer Ring 3', [('schale', 0, 0)]), ('4 Ring 3', [('ring-3', 0, 0)])])
