"""Run inside Blender: blender -b model.blend -P tools/export_blender.py -- output.glb"""
import bpy
import sys
from pathlib import Path
args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
if len(args)!=1: raise SystemExit('Specify one output .glb path')
output=Path(args[0]).resolve()
if output.suffix.lower() != '.glb': raise SystemExit('Output must be .glb')
output.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(output), export_format='GLB', export_animations=True)
