# Pipeline Blender → Unity 6 (Batch Export + AssetPostprocessor + PBR)

---

## 1. Script Blender `batch_export_unity.py` (FBX y GLB)

```python
import os
import bpy


def export_collection_fbx(collection, output_dir, with_armature=False, embed_textures=True):
    os.makedirs(output_dir, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")

    for obj in collection.objects:
        if obj.type in ({"MESH", "ARMATURE"} if with_armature else {"MESH"}):
            obj.select_set(True)

    if not bpy.context.selected_objects:
        print(f"[Export] Colección '{collection.name}' vacía; omitiendo.")
        return None

    clean_name = collection.name.replace("Export_", "")
    filepath = os.path.join(output_dir, f"{clean_name}.fbx")

    bpy.ops.export_scene.fbx(
        filepath=filepath,
        use_selection=True,
        object_types={"MESH", "ARMATURE"} if with_armature else {"MESH"},
        apply_unit_scale=True,
        apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="-Z",
        axis_up="Y",
        bake_space_transform=not with_armature,
        add_leaf_bones=False,
        use_armature_deform_only=True,
        mesh_smooth_type="FACE",
        path_mode="COPY",
        embed_textures=embed_textures,
        bake_anim=with_armature,
    )
    print(f"[Export FBX] Guardado: {filepath}")
    return filepath


def export_collection_glb(collection, output_dir):
    os.makedirs(output_dir, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")

    for obj in collection.objects:
        if obj.type in {"MESH", "ARMATURE"}:
            obj.select_set(True)

    if not bpy.context.selected_objects:
        return None

    clean_name = collection.name.replace("Export_", "")
    filepath = os.path.join(output_dir, f"{clean_name}.glb")

    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
    )
    print(f"[Export GLB] Guardado: {filepath}")
    return filepath
```

---

## 2. `Assets/_Project/Scripts/Editor/ModelImportPostprocessor.cs`

```csharp
using System;
using UnityEditor;
using UnityEngine;

namespace Game.Editor
{
    /// <summary>
    /// Automatiza la importación de modelos en Assets/_Project/Art/Models/.
    /// - Desactiva cámaras/luces y normaliza escala 1.0.
    /// - En /Characters/ asigna rig Humanoid automáticamente.
    /// - En /Environment/ habilita generación de Lightmap UVs.
    /// - Convierte cualquier malla hija terminada en "_Collider" en MeshCollider convexo invisible.
    /// </summary>
    public sealed class ModelImportPostprocessor : AssetPostprocessor
    {
        private const string ManagedRoot = "Assets/_Project/Art/Models/";

        private bool IsManaged => assetPath.Replace("\\", "/").StartsWith(ManagedRoot, StringComparison.OrdinalIgnoreCase);

        private void OnPreprocessModel()
        {
            if (!IsManaged)
            {
                return;
            }

            var importer = (ModelImporter)assetImporter;
            importer.globalScale = 1f;
            importer.useFileScale = true;
            importer.importCameras = false;
            importer.importLights = false;
            importer.importBlendShapes = true;

            string normalized = assetPath.Replace("\\", "/");
            if (normalized.Contains("/Characters/", StringComparison.OrdinalIgnoreCase))
            {
                importer.animationType = ModelImporterAnimationType.Human;
                importer.avatarSetup = ModelImporterAvatarSetup.CreateFromThisModel;
            }
            else if (normalized.Contains("/Environment/", StringComparison.OrdinalIgnoreCase))
            {
                importer.generateSecondaryUV = true;
                importer.animationType = ModelImporterAnimationType.None;
            }
            else if (normalized.Contains("/Props/", StringComparison.OrdinalIgnoreCase))
            {
                importer.animationType = ModelImporterAnimationType.None;
            }
        }

        private void OnPostprocessModel(GameObject root)
        {
            if (!IsManaged || root == null)
            {
                return;
            }

            Transform[] allTransforms = root.GetComponentsInChildren<Transform>(includeInactive: true);
            foreach (Transform t in allTransforms)
            {
                if (!t.name.EndsWith("_Collider", StringComparison.OrdinalIgnoreCase))
                {
                    continue;
                }

                if (t.TryGetComponent(out MeshFilter mf) && mf.sharedMesh != null)
                {
                    if (!t.TryGetComponent(out MeshCollider mc))
                    {
                        mc = t.gameObject.AddComponent<MeshCollider>();
                    }
                    mc.sharedMesh = mf.sharedMesh;
                    mc.convex = true;
                }

                if (t.TryGetComponent(out MeshRenderer mr))
                {
                    UnityEngine.Object.DestroyImmediate(mr);
                }
            }
        }
    }
}
```

---

## 3. Tabla de conversión PBR (Blender / Tripo / Meshy → Unity 6)

| Mapa origen (Blender/glTF) | Unity 6 **URP Lit** | Unity 6 **HDRP Lit (`MaskMap`)** |
| --- | --- | --- |
| Base Color / Albedo | `Base Map` (RGB, **sRGB ON**) | `Base Map` (RGB, **sRGB ON**) |
| Normal (OpenGL `+Y`) | `Normal Map` (**sRGB OFF**, `Texture Type: Normal map`) | `Normal Map` (**sRGB OFF**) |
| Metallic | `Metallic Map` canal **R** (`sRGB OFF`) | `Mask Map` canal **R** |
| Ambient Occlusion | `Occlusion Map` canal **G** (`sRGB OFF`) | `Mask Map` canal **G** |
| Roughness (`0=gloss, 1=matte`) | Invertir `Smoothness = 1 - Roughness` en **Alpha de `Metallic Map`** | Invertir `Smoothness = 1 - Roughness` en **Alpha de `Mask Map`** |
| Emission | `Emission Map` (HDR, **sRGB ON**) | `Emission Map` (HDR, **sRGB ON**) |

> **Nota sobre DirectX vs OpenGL Normal Maps**: Blender, glTF y Unity esperan normales **OpenGL (+Y arriba)**. Si una textura de terceros se ve iluminada al revés verticalmente, activa *Flip Green Channel* o invierte el canal G.
