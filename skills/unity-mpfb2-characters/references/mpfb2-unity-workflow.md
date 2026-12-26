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
import re
import bpy

SAFE_NAME_RE = re.compile(r"[^A-Za-z0-9_-]+")
ANATOMY_KEYWORDS = (
    "hips", "hip", "pelvis", "waist", "torso", "chest", "shoulders", "shoulder",
    "arm", "upperarm", "forearm", "biceps", "hand", "leg", "thigh", "calf",
    "head", "neck", "face", "cheek", "eye", "nose", "mouth", "lip", "jaw", "chin",
)


def sanitize_token(raw_name):
    return SAFE_NAME_RE.sub("_", str(raw_name)).strip("_") or "asset"


def list_mpfb_operators():
    if not hasattr(bpy.ops, "mpfb"):
        print("[MPFB2] La extensión MPFB 2 no está instalada/habilitada en este Blender.")
        return [], []
    ops = [name for name in dir(bpy.ops.mpfb) if not name.startswith("_")]
    ai_keywords = ("ai", "wrap", "headshot", "outfit", "meshy", "tripo", "hair")
    ai_ops = [name for name in ops if any(kw in name.lower() for kw in ai_keywords)]
    edition = "MPFB 2 AI Edition" if ai_ops else "MPFB 2 estándar"
    print(f"[MPFB2] Detectado: {edition} ({len(ops)} operadores; IA: {ai_ops[:12]})")
    return ops, ai_ops


def prepare_reference_images_for_mpfb2(project_root, references_subdir="ArtSource/References"):
    """Valida rutas dentro del proyecto y clasifica referencias para MPFB 2 AI Edition."""
    root = os.path.realpath(project_root)
    refs_dir = os.path.realpath(os.path.join(root, references_subdir))
    if refs_dir != root and not refs_dir.startswith(root + os.sep):
        print(f"[ERROR] Ruta de referencias fuera del proyecto: {references_subdir}")
        return {"headshot": [], "fullbody": [], "outfit": [], "assets": []}

    grouped = {"headshot": [], "fullbody": [], "outfit": [], "assets": []}
    if not os.path.isdir(refs_dir):
        print(f"[INFO] Aún no existe '{refs_dir}'. Genera referencias primero.")
        return grouped

    allowed_exts = (".png", ".jpg", ".jpeg", ".webp")
    for fname in sorted(os.listdir(refs_dir)):
        if not fname.lower().endswith(allowed_exts):
            continue
        full_path = os.path.realpath(os.path.join(refs_dir, fname))
        if not full_path.startswith(refs_dir + os.sep):
            continue
        low = fname.lower()
        if "headshot" in low or "portrait" in low:
            grouped["headshot"].append(full_path)
        elif "fullbody" in low or "apose" in low or "tpose" in low:
            grouped["fullbody"].append(full_path)
        elif "outfit" in low or "armor" in low or "cloth" in low:
            grouped["outfit"].append(full_path)
        else:
            grouped["assets"].append(full_path)

    print(f"[MPFB2] Referencias listas: { {k: len(v) for k, v in grouped.items()} }")
    return grouped


def discover_mpfb2_anatomy_controls(basemesh):
    """Lista shape keys disponibles agrupados por región anatómica/facial."""
    if not basemesh or basemesh.type != "MESH" or not basemesh.data.shape_keys:
        print("[MPFB2] El objeto no tiene shape keys accesibles.")
        return {}

    found = {}
    for kb in basemesh.data.shape_keys.key_blocks:
        if kb.name == "Basis":
            continue
        low = kb.name.lower()
        for kw in ANATOMY_KEYWORDS:
            if kw in low:
                found.setdefault(kw, []).append(kb.name)

    print(f"[MPFB2] Regiones anatómicas detectadas ({len(found)}): {list(found.keys())}")
    return found


def apply_anatomy_profile(basemesh, region_targets):
    """Ajusta shape keys anatómicos/faciales con clamp seguro en [-1.0, 1.0]."""
    if not basemesh or basemesh.type != "MESH" or not basemesh.data.shape_keys:
        print("[ERROR] Selecciona una malla base MPFB 2 con shape keys.")
        return {}

    applied = {}
    key_blocks = basemesh.data.shape_keys.key_blocks
    for region, target_value in region_targets.items():
        if not isinstance(target_value, (int, float)):
            continue
        reg_low = str(region).lower()
        for kb in key_blocks:
            if kb.name == "Basis" or reg_low not in kb.name.lower():
                continue
            low_lim = max(-1.0, float(kb.slider_min))
            high_lim = min(1.0, float(kb.slider_max))
            clamped = max(low_lim, min(high_lim, float(target_value)))
            kb.value = clamped
            applied[kb.name] = clamped

    basemesh.data.update()
    print(f"[MPFB2] Perfil anatómico aplicado en {len(applied)} shape keys.")
    return applied


def ensure_baked_textures_saved(selected_objs, export_dir):
    """Guarda en PNG cualquier textura baked/proyectada en RAM (Wrap / Headshot CPU)."""
    textures_dir = os.path.join(export_dir, "Textures")
    saved = []
    seen = set()

    for obj in selected_objs:
        if obj.type != "MESH":
            continue
        for slot in obj.material_slots:
            mat = slot.material
            if not mat or not mat.use_nodes or not mat.node_tree:
                continue
            for node in mat.node_tree.nodes:
                if node.type != "TEX_IMAGE" or not node.image:
                    continue
                img = node.image
                if img.name in seen:
                    continue
                seen.add(img.name)

                needs_save = img.is_dirty or (not img.filepath and not img.packed_file)
                if needs_save:
                    os.makedirs(textures_dir, exist_ok=True)
                    safe_name = sanitize_token(img.name)
                    out_path = os.path.join(textures_dir, f"{safe_name}.png")
                    img.filepath_raw = out_path
                    img.file_format = "PNG"
                    img.save()
                    saved.append(out_path)
                    print(f"[MPFB2] Textura baked guardada en disco: {out_path}")

    return saved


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

    export_dir = os.path.dirname(output_fbx_path) or "."
    os.makedirs(export_dir, exist_ok=True)
    ensure_baked_textures_saved(selected, export_dir)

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
# prepare_reference_images_for_mpfb2("C:/ProyectoUnity")
# discover_mpfb2_anatomy_controls(bpy.context.active_object)
# apply_anatomy_profile(bpy.context.active_object, {"shoulders": 0.25, "waist": -0.15, "hips": 0.12, "arms": 0.20, "jaw": 0.22})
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
4. Pulsa **Configure...**: verifica que **todos** los huesos principales (Hips, Spine, Chest, Head, Left/Right Shoulder–Arm–Hand, Left/Right Leg–Foot) estén en verde y la postura sea **T-Pose** limpia (`Pose → Enforce T-Pose` si hace falta). Si usaste **MPFB 2 AI Edition (*AI Headshot CPU*)**, confirma en la subpestaña **Head** que `LeftEye`, `RightEye` y `Jaw` queden asignados (evitando animar simultáneamente hueso y *blendshape* para la misma expresión), y que el cabello 3D procedural (MediaPipe) esté vinculado 100% al hueso `head`.
5. Pestaña **Model**: confirma `Scale Factor = 1`, `Convert Units = ON`, y `Blend Shapes = ON` (si exportaste visemes faciales).
6. Marca texturas de normales como `Texture Type: Normal map` para evitar sombras rotas.
