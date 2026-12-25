import bpy as b, math, random, os
from mathutils import Vector

s = b.context.scene
b.ops.object.select_all(action="SELECT")
b.ops.object.delete()
s.render.engine = "CYCLES"
s.cycles.samples = 48
s.cycles.use_denoising = False
s.cycles.max_bounces = 10
s.render.resolution_x = s.render.resolution_y = 640
s.render.resolution_percentage = 100
s.world.use_nodes = True
s.world.node_tree.nodes.get("Background").inputs[0].default_value = (
    0.015,
    0.009,
    0.035,
    1,
)


def mat(name, color, metal, trans, em):
    m = b.data.materials.new(name)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    for k, v in [
        ("Base Color", (*color, 1)),
        ("Metallic", metal),
        ("Roughness", 0.065),
        ("Transmission Weight", trans),
        ("IOR", 1.65),
        ("Emission Color", (*color, 1)),
        ("Emission Strength", em),
    ]:
        p.inputs[k].default_value = v
    return m


def lamp(x, y, z, w, h, power):
    b.ops.object.light_add(type="AREA", location=(x, y, z))
    o = b.context.object
    o.rotation_euler = (-o.location).to_track_quat("-Z", "Y").to_euler()
    o.data.shape = "RECTANGLE"
    o.data.size = w
    o.data.size_y = h
    o.data.energy = power


lamp(-3, 2, 2, 4, 0.25, 450)
lamp(2, -3, 1, 0.35, 5, 350)
lamp(3, 4, -2, 4, 1, 500)
lamp(-2, -3, -3, 3, 2, 180)
b.ops.object.camera_add(location=(0, 0, 5))
s.camera = b.context.object
s.camera.data.type = "ORTHO"
s.camera.data.ortho_scale = 1.99
b.ops.mesh.primitive_cube_add()
o = b.context.object
mod = o.modifiers.new("cut", "BEVEL")
mod.width = 0.21
mod.segments = 2
o.data.materials.append(mat("amber", (1, 0.62, 0.125), 0.04, 0.98, 0))
random.seed(7)
for i in range(44):
    b.ops.mesh.primitive_ico_sphere_add(
        subdivisions=1,
        radius=random.uniform(0.07, 0.46),
        location=[random.uniform(-0.58, 0.58) for _ in range(3)],
    )
    q = b.context.object
    q.rotation_euler = [random.random() * 5 for _ in range(3)]
    q.scale = (1, 0.7, 0.4)
    q.data.materials.append(mat("inclusion", (1, 0.34, 0.012), 0.83, 0.1, 0.09))
for i in range(95):
    b.ops.mesh.primitive_ico_sphere_add(
        subdivisions=1,
        radius=random.uniform(0.002, 0.014),
        location=[random.uniform(-0.84, 0.84) for _ in range(3)],
    )
    b.context.object.data.materials.append(
        mat("spark", (1, 0.58, 0.12), 0, 0, random.uniform(1, 15))
    )
s.view_settings.view_transform = "AgX"
s.view_settings.look = "AgX - Medium High Contrast"
s.render.filepath = os.path.join(os.getcwd(), "jewel.png")
b.ops.wm.save_as_mainfile(filepath=os.path.join(os.getcwd(), "Crystal.blend"))
b.ops.render.render(write_still=True)
