"""Original Echoes assets v0.69. Run blender -b -P tools/build_field.py."""
import bpy as b, random, math
from pathlib import Path
from mathutils import Vector
out=Path(__file__).resolve().parents[1]/'assets/models'
random.seed(42)
def clear():
    b.ops.object.select_all(action='SELECT')
    b.ops.object.delete()
def mesh(rgb):
    obj=b.context.object
    mat=b.data.materials.get(rgb) or b.data.materials.new(rgb)
    mat.diffuse_color=[(v/255)**2.2 for v in bytes.fromhex(rgb)]+[1]
    obj.data.materials.append(mat)
    return obj
def pad(p,d,c,r=.01):
    b.ops.mesh.primitive_cube_add(size=1,location=p)
    obj=mesh(c)
    obj.scale=d
    b.ops.object.transform_apply(location=False,rotation=False,scale=True)
    bevel=obj.modifiers.new('piping','BEVEL')
    bevel.width=r
    bevel.segments=3
    b.ops.object.modifier_apply(modifier=bevel.name)
def save(name):
    b.ops.object.select_all(action='SELECT')
    b.ops.object.join()
    b.context.scene.cursor.location=(0,0,0)
    b.ops.object.origin_set(type='ORIGIN_CURSOR')
    b.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB')
clear()
pad((0,-.17,1.23),(.39,.19,.48),'24303a',.055)
pad((0,-.266,1.17),(.32,.076,.24),'495967',.036)
pad((0,-.27,1.38),(.34,.045,.11),'334451',.018)
for side in (-1,1):
    pad((side*.133,-.295,1.25),(.035,.024,.34),'19242e')
    pad((side*.133,-.31,1.29),(.049,.02,.051),'bea578')
    pad((side*.18,0,1.42),(.053,.28,.094),'19242e',.024)
for i in range(3):
    pad((-.05+i*.05,-.307,1.17),(.026,.011,.038+i*.028),'6fe2df',.004)
save('courier')
clear()
def branch(a,z,r):
    v=Vector(z)-Vector(a)
    b.ops.mesh.primitive_cone_add(vertices=9,radius1=r,radius2=r*.49,depth=v.length,location=Vector(a)+v*.5,rotation=v.to_track_quat('Z','Y').to_euler())
    mesh('574732')
branch((0,0,0),(0,0,3.6),.18)
for i in range(17):
    angle=i*2.4
    rad=1.12-i*.052
    x,y=math.cos(angle)*rad,math.sin(angle)*rad
    z=2.6+i*.116
    branch((0,0,min(3.4,z-1.2)),(x,y,z),.064)
    b.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.82,location=(x,y,z))
    obj=mesh(random.choice(['34583b','47693b','567c42'] if i<10 else ['759050','87a054']))
    for vert in obj.data.vertices:
        vert.co*=random.uniform(.75,1.18)
save('linden')

# Sedan trim. Blender +Y is the nose, metres relative to axle centre.
clear()
for x in [-.345,.345]:
    pad((x,-.13,1.25),(.48,.14,.40),'392e2b',.063)
    pad((x,-.05,1.25),(.31,.047,.26),'966646',.021)
    pad((x,-.13,1.49),(.277,.124,.137),'543d30',.05)
    pad((x,-.61,1.28),(.28,.12,.125),'543d30',.042)
    for offset in [-.19,.19]:
        pad((x+offset,-.07,1.24),(.038,.055,.29),'c39c72',.015)
pad((0,-.61,1.155),(1.22,.13,.16),'392e2b',.045)
pad((0,.54,1.15),(1.27,.23,.137),'1d262d',.048)
pad((0,.419,1.17),(1.22,.013,.016),'c39c72',.006)
pad((0,.395,1.235),(.232,.045,.152),'1d262d',.019)
pad((0,.369,1.235),(.208,.009,.125),'3f8493',.004)
pad((0,0,1.13),(.185,.71,.12),'322d2a',.04)
b.ops.mesh.primitive_torus_add(major_radius=.142,minor_radius=.016,major_segments=32,minor_segments=8,location=(-.345,.29,1.243),rotation=(1.17,0,0))
mesh('171c22')
pad((-.345,.29,1.243),(.28,.032,.035),'171c22')
pad((-.345,.29,1.243),(.10,.06,.09),'47474b',.02)
save('cabin')
