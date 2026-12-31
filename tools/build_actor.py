"""Blender 4.3, original parametric model. +Y faces the camera."""
import bpy as b, math
from pathlib import Path
b.ops.object.select_all(action='SELECT')
b.ops.object.delete()
def paint(col):
    mat=b.data.materials.get(col) or b.data.materials.new(col)
    mat.diffuse_color=[(c/255)**2.2 for c in bytes.fromhex(col)]+[1]
    o=b.context.object
    o.data.materials.append(mat)
    for poly in o.data.polygons: poly.use_smooth=True
    return o
def loft(rows,col):
    verts=[];faces=[];n=24
    for i,(h,w,d,y) in enumerate(rows):
        for j in range(n):
            a=j*math.pi*2/n
            verts.append((math.cos(a)*w,y+math.sin(a)*d,h))
            k=i*n+j;t=i*n+(j+1)%n
            if i: faces.append((k-n,t-n,t,k))
    faces.extend([tuple(reversed(range(n))),tuple(range(len(verts)-n,len(verts)))])
    m=b.data.meshes.new('Contour')
    m.from_pydata(verts,[],faces)
    o=b.data.objects.new('Contour',m)
    b.context.collection.objects.link(o)
    b.context.view_layer.objects.active=o
    return paint(col)
def oval(x,y,z,w,d,h,col,tilt=0):
    b.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8,location=(x,y,z))
    o=paint(col);o.scale=(w,d,h);o.rotation_euler.y=tilt
def merge(name):
    b.ops.object.select_all(action='SELECT')
    b.ops.object.join()
    o=b.context.object;o.name=name
    b.ops.object.origin_set(type='ORIGIN_CURSOR')
    o.hide_set(True)
    return o
loft([(.85,.223,.138,0),(.91,.238,.145,0),(1,.211,.131,0),(1.08,.205,.134,0),(1.26,.241,.157,.007),(1.36,.273,.158,0),(1.418,.295,.124,0),(1.463,.204,.11,0),(1.49,.108,.095,0)],'395273')
jacket=merge('Jacket')
skin='bb8467';hair='302326'
loft([(1.536,.025,.036,.046),(1.548,.06,.074,.039),(1.58,.083,.099,.022),(1.624,.093,.112,.012),(1.664,.103,.116,.004),(1.704,.105,.12,0),(1.754,.097,.108,-.005),(1.79,.073,.09,-.009),(1.814,.025,.04,-.01)],skin)
loft([(1.703,.106,.12,-.012),(1.75,.113,.136,-.012),(1.799,.097,.118,-.019),(1.832,.064,.074,-.024),(1.838,.016,.025,-.03)],hair)
for i in [-1,1]:
    oval(i*.099,-.002,1.649,.019,.024,.034,skin)
    oval(i*.098,-.03,1.71,.013,.062,.055,hair)
    oval(i*.042,.109,1.665,.021,.008,.008,'e9d7bf')
    oval(i*.042,.117,1.665,.006,.003,.006,'332827')
    oval(i*.042,.113,1.685,.028,.006,.005,hair,i*.12)
    oval(i*.033,.096,1.76,.066,.04,.038,hair,i*.35)
oval(0,.12,1.644,.015,.024,.031,skin)
oval(0,.122,1.599,.03,.005,.005,'814f46')
head=merge('Head')
oval(0,0,1.5,.075,.077,.105,skin)
loft([(1.435,.148,.115,0),(1.505,.11,.1,0)],'202a37')
oval(0,.154,1.277,.006,.012,.127,'b89c70')
loft([(.887,.24,.15,0),(.941,.233,.147,0)],'232932')
for i in [-1,1]:
    oval(i*.115,.137,1.323,.065,.009,.012,'283542')
    oval(i*.157,.122,.962,.04,.028,.071,'333e49')
trim=merge('Trim')
for o in [trim,head,jacket]: o.hide_set(False)
b.ops.export_scene.gltf(filepath=str(Path(__file__).resolve().parents[1]/'assets/models/field_actor.glb'),export_format='GLB')
