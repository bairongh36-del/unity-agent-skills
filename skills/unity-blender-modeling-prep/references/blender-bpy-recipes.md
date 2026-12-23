# Recetas Python (`bpy`) para Blender 4.2+ (MCP o CLI)

> Ejecútalos mediante la herramienta `execute_blender_code` de **Blender MCP** o por consola con:
> `blender --background escena.blend --python cleanup_ai_mesh.py -- --target-height 1.2 --target-tris 4000`

---

## 1. Limpieza completa de mallas IA (`cleanup_ai_mesh.py`)

```python
import bpy
from mathutils import Vector


def cleanup_mesh_object(obj, target_height_m=1.2, target_tris=4000, merge_dist=0.0005):
    if obj is None or obj.type != "MESH":
        raise ValueError("El objeto seleccionado debe ser de tipo MESH.")

    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj

    # 1. Aplicar escala y rotación previas
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)

    # 2. Soldar vértices duplicados y recalcular normales hacia afuera
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=merge_dist)
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")

    # 3. Escalar a la altura real deseada en metros
    bbox_world = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
    min_z = min(v.z for v in bbox_world)
    max_z = max(v.z for v in bbox_world)
    current_height = max_z - min_z
    if target_height_m and current_height > 1e-5:
        factor = target_height_m / current_height
        obj.scale *= factor
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

    # 4. Decimate si supera el presupuesto de triángulos
    depsgraph = bpy.context.evaluated_depsgraph_get()
    eval_obj = obj.evaluated_get(depsgraph)
    mesh_eval = eval_obj.to_mesh()
    current_tris = sum(max(1, len(p.vertices) - 2) for p in mesh_eval.polygons)
    eval_obj.to_mesh_clear()

    if target_tris and current_tris > target_tris:
        ratio = max(0.05, min(1.0, float(target_tris) / float(current_tris)))
        mod = obj.modifiers.new(name="CleanupDecimate", type="DECIMATE")
        mod.ratio = ratio
        mod.use_collapse_triangulate = False
        bpy.ops.object.modifier_apply(modifier=mod.name)

    # 5. Mover pivote al centro X/Y de la base (min Z) y apoyar en (0, 0, 0)
    bbox_world = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
    center_x = (min(v.x for v in bbox_world) + max(v.x for v in bbox_world)) * 0.5
    center_y = (min(v.y for v in bbox_world) + max(v.y for v in bbox_world)) * 0.5
    min_z = min(v.z for v in bbox_world)

    bpy.context.scene.cursor.location = Vector((center_x, center_y, min_z))
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    obj.location = Vector((0.0, 0.0, 0.0))

    print(f"[Cleanup] '{obj.name}' listo: {len(obj.data.polygons)} polígonos, altura={target_height_m} m")


# Ejemplo de uso directo en Blender MCP:
# cleanup_mesh_object(bpy.context.active_object, target_height_m=1.0, target_tris=4500)
```

---

## 2. Generador automático de `LOD0/LOD1/LOD2` y `_Collider` (`generate_lods_and_collider.py`)

```python
import bpy


def duplicate_object(src, new_name, collection):
    copy = src.copy()
    copy.data = src.data.copy()
    copy.name = new_name
    collection.objects.link(copy)
    return copy


def generate_lods_and_collider(base_obj, ratios=(1.0, 0.45, 0.18), create_convex_collider=True):
    if base_obj is None or base_obj.type != "MESH":
        raise ValueError("Se requiere una malla base válida.")

    base_name = base_obj.name.replace("_LOD0", "")
    collection = bpy.data.collections.new(f"Export_{base_name}")
    bpy.context.scene.collection.children.link(collection)

    created = []
    for idx, ratio in enumerate(ratios):
        lod_name = f"{base_name}_LOD{idx}"
        lod_obj = duplicate_object(base_obj, lod_name, collection)
        if ratio < 0.999:
            bpy.ops.object.select_all(action="DESELECT")
            lod_obj.select_set(True)
            bpy.context.view_layer.objects.active = lod_obj
            mod = lod_obj.modifiers.new(name=f"LOD{idx}Decimate", type="DECIMATE")
            mod.ratio = max(0.05, ratio)
            bpy.ops.object.modifier_apply(modifier=mod.name)
        created.append(lod_obj)

    if create_convex_collider:
        col_obj = duplicate_object(base_obj, f"{base_name}_Collider", collection)
        col_obj.data.materials.clear()
        bpy.ops.object.select_all(action="DESELECT")
        col_obj.select_set(True)
        bpy.context.view_layer.objects.active = col_obj

        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.convex_hull()
        bpy.ops.object.mode_set(mode="OBJECT")

        dec = col_obj.modifiers.new(name="ColliderDecimate", type="DECIMATE")
        dec.ratio = 0.25
        bpy.ops.object.modifier_apply(modifier=dec.name)
        created.append(col_obj)

    print(f"[LODs] Creados en colección '{collection.name}': {[o.name for o in created]}")
    return collection, created
```

> **Convención Unity**: al importar un FBX que contiene `Prop_LOD0`, `Prop_LOD1` y `Prop_LOD2`, Unity genera un **`LODGroup`** automáticamente. Usa el `AssetPostprocessor` de `unity-3d-import-pipeline` para convertir `Prop_Collider` en un `MeshCollider` convexo invisible.

---

## 3. Kit modular de arquitectura en grilla métrica (`create_modular_room_kit.py`)

```python
import bpy


def ensure_collection(name):
    col = bpy.data.collections.get(name)
    if col is None:
        col = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(col)
    return col


def add_box(name, size_xyz, location_xyz, col):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location_xyz)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = size_xyz
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    col.objects.link(obj)
    return obj


def create_modular_kit(tile_size=4.0, wall_height=3.5, wall_thickness=0.35):
    col = ensure_collection("ModularKit_4m")
    # Suelo 4x4m con cara superior en Z=0
    add_box("Mod_Floor_4x4", (tile_size, tile_size, 0.2), (0.0, 0.0, -0.1), col)
    # Muro recto 4m x 3.5m apoyado en Z=0
    add_box("Mod_Wall_4m", (tile_size, wall_thickness, wall_height), (0.0, tile_size * 0.5, wall_height * 0.5), col)
    # Pilar esquina 0.5x0.5m
    add_box("Mod_Pillar_Corner", (0.5, 0.5, wall_height), (tile_size * 0.5, tile_size * 0.5, wall_height * 0.5), col)
    print(f"[ModularKit] Piezas base creadas en '{col.name}' (grilla {tile_size} m).")
```
