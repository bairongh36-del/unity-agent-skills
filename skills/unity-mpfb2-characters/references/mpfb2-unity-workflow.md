# Flujo MPFB 2 → FBX → Unity 6 (Realista / Hiperrealista)

---

## 1. Configuración exacta en Blender (MPFB 2)

| Etapa | Ajuste recomendado | Por qué |
| --- | --- | --- |
| **Versión Blender** | Blender **4.2 LTS** o superior | MPFB 2 se distribuye como Blender Extension oficial |
| **Assets base** | `makehuman_system_assets` (+ packs CC0 de skins, hair, clothes, `Visemes 01/02`, `Faceunits 01`) | MPFB 2 incluye solo un subconjunto mínimo por defecto |
| **Material model** | **`GameEngine`** (desmarcar *Material Instances*) | Evita nodos procedurales de Cycles que no se exportan a Unity |
| **Rig principal** | **`GameEngine` rig** (o **`Mixamo` rig con extensiones Unity**) | Mapeo 100% compatible con Unity Mecanim `Humanoid` |
| **Geometría export** | **Export Copy** (conservando master `.blend`) | Aplica shapekeys, quita helpers y limpia *mask modifiers* |
| **NPCs / Móvil** | **Proxy** de menor densidad (ej. ~8k–15k tris) | Elimina el basemesh solo en la copia exportada |

---

## 2. Script `bpy` de inspección y exportación segura (`inspect_and_export_mpfb2.py`)

> Ejecútalo mediante **Blender MCP** o CLI **después** de haber creado y seleccionado la jerarquía del *Export Copy*. Como los nombres exactos de operadores `bpy.ops.mpfb` varían entre versiones menores (`2.0.11`–`2.0.18+`), el script inspecciona primero sin romper la escena.

```python
import os
import bpy


def list_mpfb_operators():
    if not hasattr(bpy.ops, "mpfb"):
        print("[MPFB2] La extensión MPFB 2 no está instalada/habilitada en este Blender.")
        return []
    ops = [name for name in dir(bpy.ops.mpfb) if not name.startswith("_")]
    print(f"[MPFB2] {len(ops)} operadores detectados (ejemplos): {ops[:20]}")
    return ops


def validate_character_selection(selected_objs):
    armatures = [o for o in selected_objs if o.type == "ARMATURE"]
    meshes = [o for o in selected_objs if o.type == "MESH"]
    total_tris = 0

    for m in meshes:
        total_tris += sum(max(1, len(p.vertices) - 2) for p in m.data.polygons)
        mask_mods = [mod.name for mod in m.modifiers if mod.type == "MASK"]
        if mask_mods:
            print(f"[WARN] '{m.name}' aún tiene Mask modifiers sin aplicar: {mask_mods}")
        if m.data.shape_keys and len(m.data.shape_keys.key_blocks) > 1:
            print(f"[INFO] '{m.name}' conserva {len(m.data.shape_keys.key_blocks)} shape keys (útil para faciales/visemes).")

    print(f"[MPFB2] Armatures: {len(armatures)}, Mallas: {len(meshes)}, Triángulos totales: {total_tris}")
    return len(armatures) >= 1 and len(meshes) >= 1


def export_selected_mpfb2_fbx(output_fbx_path, embed_textures=True):
    selected = list(bpy.context.selected_objects)
    if not validate_character_selection(selected):
        print("[ERROR] Selecciona primero la jerarquía completa del Export Copy (Armature + mallas).")
        return False

    os.makedirs(os.path.dirname(output_fbx_path), exist_ok=True)
    bpy.ops.export_scene.fbx(
        filepath=output_fbx_path,
        use_selection=True,
        object_types={"ARMATURE", "MESH"},
        apply_unit_scale=True,
        apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="-Z",
        axis_up="Y",
        bake_space_transform=False,
        add_leaf_bones=False,
        use_armature_deform_only=True,
        mesh_smooth_type="FACE",
        path_mode="COPY",
        embed_textures=embed_textures,
        bake_anim=False,
    )
    print(f"[MPFB2] FBX exportado correctamente en: {output_fbx_path}")
    return True


# Ejemplo:
# list_mpfb_operators()
# export_selected_mpfb2_fbx("C:/ProyectoUnity/ArtSource/Exports/Hero_MPFB2.fbx", embed_textures=True)
```

---

## 3. Configuración de materiales en Unity 6 (URP vs HDRP)

| Parte del cuerpo | **Unity 6 URP** (equilibrio rendimiento/calidad) | **Unity 6 HDRP** (hiperrealismo PC/consola) |
| --- | --- | --- |
| **Piel** | `URP/Lit`, `Smoothness = 0.25–0.40`, `Normal Map` activo, sin metal (`0.0`) | `HDRP/Lit` con `Material Type: Subsurface Scattering` + **Diffusion Profile** cálido de piel |
| **Ojos (esclera/iris)** | `URP/Lit`, `Smoothness = 0.85–0.95` (brillo húmedo) | `HDRP/Lit` o Shader Graph de refracción corneal + `Clear Coat` |
| **Cabello / Cejas / Pestañas** | `URP/Lit` con `Surface Type: Opaque` + **`Alpha Clipping = ON`** (`Threshold ~0.35–0.5`, `Render Face: Both`) | `HDRP/Hair` o `HDRP/Lit` `Alpha Clipping` + `Double Sided` + `Transmission` |
| **Ropa** | `URP/Lit`, `Smoothness = 0.05–0.20` (tela mate), `Double Sided` si es capa fina | `HDRP/Fabric` (Cotton/Wool/Silk) o `HDRP/Lit` |
| **Dientes / Lengua** | `URP/Lit`, `Smoothness = 0.55–0.70` | `HDRP/Lit` con SSS ligero y `Smoothness = 0.65` |

---

## 4. Checklist de Humanoid Rigging en Unity 6

1. Selecciona el FBX en `Assets/_Project/Art/Models/Characters/`.
2. Pestaña **Materials**: `Location: Use External Materials` o `Extract Textures...` + `Extract Materials...` en subcarpetas limpias.
3. Pestaña **Rig**: `Animation Type = Humanoid` → `Avatar Definition = Create From This Model` → `Apply`.
4. Pulsa **Configure...**: verifica que **todos** los huesos principales (Hips, Spine, Chest, Head, Left/Right Shoulder–Arm–Hand, Left/Right Leg–Foot) estén en verde y la postura sea **T-Pose** limpia (`Pose → Enforce T-Pose` si hace falta).
5. Pestaña **Model**: confirma `Scale Factor = 1`, `Convert Units = ON`, y `Blend Shapes = ON` (si exportaste visemes faciales).
6. Marca texturas de normales como `Texture Type: Normal map` para evitar sombras rotas.
