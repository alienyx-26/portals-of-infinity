"""Prepara um modelo gerado no Tripo para o jogo (pipeline do doc 08).

Uso (Terminal, na pasta do projeto):
  blender --background --python tools/blender/prepare_character.py -- ENTRADA.glb SAIDA.glb [--altura 1.8] [--tris 30000]

O que faz, em ordem:
  1. Importa o arquivo (.glb/.gltf/.fbx/.obj) numa cena vazia.
  2. Junta as malhas, aplica rotação/escala e recalcula as normais.
  3. Coloca a origem nos pés, centraliza no chão e escala para a altura pedida (metros).
  4. Reduz os triângulos até o limite (Decimate), se passar dele.
  5. Exporta .glb pronto para o Mixamo/Godot e imprime um relatório.
Não mexe no arquivo de entrada.
"""
import sys
import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(argv) < 2:
    print("USO: blender --background --python prepare_character.py -- ENTRADA SAIDA [--altura 1.8] [--tris 30000]")
    sys.exit(1)
src, dst = argv[0], argv[1]
height = float(argv[argv.index("--altura") + 1]) if "--altura" in argv else 1.8
max_tris = int(argv[argv.index("--tris") + 1]) if "--tris" in argv else 30000

bpy.ops.wm.read_factory_settings(use_empty=True)
ext = src.lower().rsplit(".", 1)[-1]
if ext in ("glb", "gltf"):
    bpy.ops.import_scene.gltf(filepath=src)
elif ext == "fbx":
    bpy.ops.import_scene.fbx(filepath=src)
elif ext == "obj":
    bpy.ops.wm.obj_import(filepath=src)
else:
    print("ERRO: formato não suportado:", ext)
    sys.exit(1)

meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not meshes:
    print("ERRO: nenhuma malha encontrada no arquivo")
    sys.exit(1)


def tri_count(objs):
    total = 0
    for o in objs:
        for p in o.data.polygons:
            total += len(p.vertices) - 2
    return total


tris_before = tri_count(meshes)

# 1-2. Juntar, aplicar transformações e normais
bpy.ops.object.select_all(action="DESELECT")
for o in meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
for o in meshes:
    o.parent = None if o.parent and o.parent.type != "MESH" else o.parent
if len(meshes) > 1:
    bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=0.0001)
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.object.mode_set(mode="OBJECT")
for o in list(bpy.context.scene.objects):   # remove vazios/armatures do Tripo (o Mixamo cria o esqueleto)
    if o != obj and o.type != "MESH":
        bpy.data.objects.remove(o, do_unlink=True)

# 3. Escala para a altura e origem nos pés
from mathutils import Vector
corners = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
min_z = min(c.z for c in corners)
max_z = max(c.z for c in corners)
cur_h = max_z - min_z
if cur_h <= 0:
    print("ERRO: modelo sem altura")
    sys.exit(1)
s = height / cur_h
obj.scale = (s, s, s)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
corners = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
cx = sum(c.x for c in corners) / 8.0
cy = sum(c.y for c in corners) / 8.0
min_z = min(c.z for c in corners)
bpy.context.scene.cursor.location = (cx, cy, min_z)
bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
obj.location = (0, 0, 0)

# 4. Reduzir triângulos se necessário
tris_mid = tri_count([obj])
if tris_mid > max_tris:
    mod = obj.modifiers.new("Decimate", "DECIMATE")
    mod.ratio = max_tris / tris_mid
    bpy.ops.object.modifier_apply(modifier=mod.name)
tris_after = tri_count([obj])

# 5. Exportar
bpy.ops.export_scene.gltf(filepath=dst, export_format="GLB", use_selection=False, export_apply=True)
dims = obj.dimensions
print("=" * 60)
print("RELATÓRIO prepare_character")
print(f"  entrada:     {src}")
print(f"  saída:       {dst}")
print(f"  triângulos:  {tris_before} -> {tris_after} (limite {max_tris})")
print(f"  tamanho (m): largura {dims.x:.2f}  profundidade {dims.y:.2f}  altura {dims.z:.2f}")
print(f"  materiais:   {len(obj.data.materials)}")
print("RESULTADO: OK")
print("=" * 60)
