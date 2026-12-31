"""Original lightweight character torso and head, Y up, front -Z."""
from pathlib import Path
import trimesh
import numpy as np
out=Path(__file__).resolve().parents[1]/'assets/models/character.glb'
s=trimesh.Scene()
def part(name, center, size, color, detail=2):
    m=trimesh.creation.icosphere(subdivisions=detail)
    m.apply_scale(np.array(size)/2)
    m.apply_translation(center)
    m.visual.face_colors=color
    s.add_geometry(m,geom_name=name,node_name=name)
part('Jacket',(0,1.20,0),(.53,.65,.32),(65,90,110,255))
part('JacketCollar',(0,1.48,0),(.29,.14,.25),(65,90,110,255),1)
part('Neck',(0,1.49,0),(.13,.20,.14),(189,150,122,255),1)
part('Face',(0,1.66,0),(.28,.34,.27),(189,150,122,255))
part('Hair',(0,1.78,.025),(.30,.16,.29),(51,43,40,255),1)
part('Nose',(0,1.65,-.132),(.055,.075,.065),(189,150,122,255),1)
for side in [-1,1]:
    part('Ear'+str(side),(side*.139,1.65,0),(.045,.085,.055),(189,150,122,255),1)
    part('Eye'+str(side),(side*.055,1.69,-.124),(.044,.025,.022),(40,35,33,255),1)
part('Mouth',(0,1.59,-.123),(.07,.014,.015),(115,76,65,255),1)
s.export(out)
r=trimesh.load(out,force='scene')
assert len(r.geometry)==11
assert all(m.is_watertight and np.isfinite(m.vertices).all() for m in r.geometry.values())
print(sum(len(m.faces) for m in r.geometry.values()),'triangles verified')
