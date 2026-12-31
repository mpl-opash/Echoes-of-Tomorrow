"""Original Nova five-spoke alloy, Blender 4.3. Local +Z exports to Godot +Y."""
from pathlib import Path
from math import pi, sin, cos
import bpy
bpy.ops.wm.read_factory_settings(use_empty=True)
alloy = bpy.data.materials.new('Satin alloy')
alloy.diffuse_color = (.53,.57,.60,1)
alloy.metallic = .8
alloy.roughness = .28
bpy.ops.mesh.primitive_torus_add(major_segments=32,minor_segments=8,major_radius=.213,minor_radius=.016)
bpy.ops.mesh.primitive_cylinder_add(vertices=20,radius=.06,depth=.035)
for i in range(5):
    a=2*pi*i/5
    bpy.ops.mesh.primitive_cube_add(size=1,location=(.125*cos(a),.125*sin(a),0))
    spoke=bpy.context.object
    spoke.dimensions=(.168,.039,.024)
    spoke.rotation_euler.z=a
bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active=bpy.context.scene.objects[0]
bpy.ops.object.join()
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
obj=bpy.context.object
obj.name='Alloy'
obj.data.materials.append(alloy)
edge=obj.modifiers.new('Edge','BEVEL')
edge.width=.004
edge.segments=2
bpy.ops.export_scene.gltf(filepath=str(Path(__file__).resolve().parents[1]/'assets/models/alloy.glb'),export_apply=True)
