import bpy
import math
import os
from mathutils import Vector

OUT = os.path.join(os.getcwd(), "godot", "generated")
os.makedirs(OUT, exist_ok=True)

def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)

def material(name, color, metallic=0.0, roughness=0.72):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1.0)
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1.0)
    bs.inputs["Metallic"].default_value = metallic
    bs.inputs["Roughness"].default_value = roughness
    return m

WOOD = material("Dark aged oak", (0.19, 0.095, 0.052), 0.0, 0.48)
WOOD_EDGE = material("Worn oak edges", (0.31, 0.17, 0.095), 0.0, 0.58)
METAL = material("Blackened steel", (0.075, 0.085, 0.09), 0.72, 0.34)
BRASS = material("Old brass", (0.48, 0.31, 0.12), 0.78, 0.3)
LEATHER = material("Dark leather", (0.105, 0.045, 0.035), 0.0, 0.78)
PAPER = material("Yellowed paper", (0.66, 0.57, 0.39), 0.0, 0.92)

def cube(name, loc, scale, mat, bevel=0.025):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.object
    o.name = name
    o.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if mat:
        o.data.materials.append(mat)
    if bevel:
        mod = o.modifiers.new("Soft worn edges", "BEVEL")
        mod.width = bevel
        mod.segments = 3
        mod2 = o.modifiers.new("Weighted corner normals", "WEIGHTED_NORMAL")
    return o

def cylinder(name, loc, radius, depth, mat, rotation=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=radius, depth=depth, location=loc, rotation=rotation or (0,0,0))
    o = bpy.context.object
    o.name = name
    if mat:
        o.data.materials.append(mat)
    mod = o.modifiers.new("Rounded edges", "BEVEL")
    mod.width = 0.012
    mod.segments = 2
    o.modifiers.new("Weighted normals", "WEIGHTED_NORMAL")
    return o

def export_asset(filename):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, filename), export_format="GLB",
                              use_selection=True, export_apply=True)
    clear_scene()

def make_desk():
    # Real assembled school desk with thick top, apron, legs, drawer and brass pull.
    cube("Desk top", (0,0,0.78), (1.42,0.88,0.12), WOOD, 0.045)
    cube("Desk front apron", (0,0.37,0.59), (1.25,0.10,0.30), WOOD_EDGE)
    cube("Desk drawer face", (0,0.43,0.65), (0.52,0.035,0.17), WOOD, 0.018)
    cube("Drawer pull plate", (0,0.455,0.65), (0.14,0.018,0.035), BRASS, 0.008)
    cylinder("Drawer pull", (0,0.48,0.65), 0.025, 0.045, BRASS, (math.pi/2,0,0))
    for x in (-0.59,0.59):
        for y in (-0.32,0.32):
            cube("Steel desk leg", (x,y,0.37), (0.065,0.065,0.74), METAL, 0.012)
            cube("Foot cap", (x,y,0.035), (0.075,0.075,0.07), METAL, 0.01)
    export_asset("school_desk.glb")

def make_chair():
    cube("Wooden seat", (0,0,0.47), (0.78,0.72,0.11), WOOD, 0.04)
    cube("Chair back frame", (0,-0.29,0.91), (0.78,0.09,0.88), WOOD_EDGE, 0.035)
    cube("Back inset", (0,-0.345,0.93), (0.59,0.025,0.62), WOOD, 0.025)
    for x in (-0.31,0.31):
        for y in (-0.27,0.27):
            cube("Chair leg", (x,y,0.235), (0.055,0.055,0.47), METAL, 0.012)
    cube("Lower crossbar", (0,0.18,0.22), (0.62,0.045,0.055), METAL, 0.01)
    export_asset("school_chair.glb")

def make_cabinet():
    cube("Cabinet carcass", (0,0,1.0), (1.25,0.48,2.0), WOOD, 0.035)
    cube("Cabinet dark back", (0,0.25,1.0), (1.13,0.025,1.86), LEATHER, 0.008)
    for z in (0.42,0.88,1.34,1.78):
        cube("Cabinet shelf", (0,0, z), (1.15,0.43,0.055), WOOD_EDGE, 0.012)
    for x in (-0.60,0.60):
        cube("Cabinet side trim", (x,-0.255,1.0), (0.055,0.035,2.0), WOOD_EDGE, 0.01)
    for i in range(10):
        x = -0.46 + (i%5)*0.22
        z = 0.62 + (i//5)*0.83
        h = 0.25 + (i%3)*0.045
        book = cube("Old archive book", (x,-0.07,z), (0.14,0.26,h), [LEATHER,WOOD_EDGE,WOOD][i%3], 0.012)
        book.rotation_euler[1] = (i%3-1)*0.035
    export_asset("archive_cabinet.glb")

def make_notebook():
    cube("Leather notebook cover", (0,0,0.05), (1.42,1.08,0.10), LEATHER, 0.035)
    cube("Yellowed page block", (0,0,0.112), (1.31,0.99,0.035), PAPER, 0.012)
    cube("Notebook spine", (0,0.0,0.13), (0.07,1.0,0.045), WOOD_EDGE, 0.012)
    for x in (-0.61,0.61):
        for y in (-0.45,0.45):
            cube("Brass corner", (x,y,0.14), (0.075,0.075,0.018), BRASS, 0.008)
    export_asset("mystery_notebook.glb")

make_desk()
make_chair()
make_cabinet()
make_notebook()
print("BLACK INK: generated 4 Blender GLB assets in", OUT)
