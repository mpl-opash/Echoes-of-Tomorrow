"""Generate original low-poly vehicle shell, in metres, Y up, front -Z."""
from pathlib import Path
import numpy as np
import trimesh
out=Path(__file__).resolve().parents[1]/'assets/models'
out.mkdir(parents=True,exist_ok=True)
scene=trimesh.Scene()
def shell(name, sections, color):
    vertices=[]
    for z,w,lo,hi in sections:
        vertices.extend([(-w,lo,z),(w,lo,z),(w,hi-.10,z),(w*.83,hi,z),(-w*.83,hi,z),(-w,hi-.10,z)])
    faces=[]
    for i in range(len(sections)-1):
        for j in range(6):
            a=i*6+j;b=i*6+(j+1)%6;c=b+6;d=a+6
            faces.extend([(a,b,c),(a,c,d)])
    for j in range(1,5):
        faces.extend([(0,j+1,j),((len(sections)-1)*6,(len(sections)-1)*6+j,(len(sections)-1)*6+j+1)])
    mesh=trimesh.Trimesh(vertices=vertices,faces=faces,process=True)
    trimesh.repair.fix_normals(mesh)
    mesh.visual.face_colors=color
    scene.add_geometry(mesh,geom_name=name,node_name=name)
shell('Paint', [(-1.72,.73,.43,.85),(-1.40,.90,.37,1.03),(-.65,.91,.37,1.10),(.75,.91,.37,1.10),(1.48,.86,.39,1.00),(1.72,.73,.45,.84)], [62,105,130,255])
shell('Glass',[(-.78,.72,1.04,1.16),(-.30,.70,1.04,1.62),(.58,.69,1.04,1.62),(1.03,.72,1.04,1.16)],[42,63,77,255])
shell('Roof',[(-.32,.60,1.60,1.68),(.59,.60,1.60,1.68)],[62,105,130,255])
scene.export(out/'sedan.glb')
loaded=trimesh.load(out/'sedan.glb',force='scene')
assert len(loaded.geometry)==3
assert all(np.isfinite(m.vertices).all() and m.is_watertight for m in loaded.geometry.values())
print('Verified GLB:',sum(len(m.faces) for m in loaded.geometry.values()),'triangles')
