---
name: unity-3d-import-pipeline
description: >-
  Automatiza la exportación de Blender a Unity 6 (FBX vs GLB/glTFast sin errores de rotación -90° ni escala 100), conversión PBR Roughness a URP Smoothness/HDRP MaskMap, y creación de un AssetPostprocessor en Unity que genera prefabs con LODGroup y colliders automáticamente. Úsala cuando el usuario pida exportar de Blender a Unity, importar FBX/GLB, arreglar ejes o escalas, convertir texturas PBR o automatizar imports (FBX, glTF, glTFast, AssetPostprocessor, Roughness, Smoothness).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.0.0"
  category: "3d-pipeline"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity 3D Import Pipeline

Elimina para siempre la rotación `-90°`, la escala `100`, los materiales grises y las colisiones manuales al llevar assets desde **Blender, Tripo o Meshy** hacia **Unity 6**.

## Prompts simples que activan esta skill

- "Exporta todos los props de Blender a Unity 6 URP sin problemas de rotación ni escala."
- "Crea un AssetPostprocessor en Unity que configure Humanoid, LODs y colliders automáticamente."
- "¿Me conviene exportar este asset en FBX o en GLB con glTFast?"
- "Fix Blender Roughness to Unity URP Smoothness alpha channel packing."

## Reglas de oro (Blender → Unity 6)

1. **Elige el formato correcto (`FBX` vs `GLB/glTF`)**:

   | Formato | Mejor para... | Requisitos / Ventajas |
   | --- | --- | --- |
   | **`.fbx`** | Personajes con rig (`MPFB 2` / `Mixamo`), animaciones, packs con `_LOD0/_LOD1/_LOD2` | Nativo en Unity, `LODGroup` automático, retargeting `Humanoid` |
   | **`.glb` / `.gltf`** | Props estáticos, iteración rápida desde Tripo/Meshy, escenas PBR web | Requiere `com.unity.cloud.gltfast`; conserva PBR Metallic-Roughness fiel |

2. **Configuración exacta FBX en Blender (cero rotación `-90°`, cero escala `100`)**:
   - `Use Selection = ON` (exporta solo el asset deseado, nunca cámaras ni luces de Blender).
   - `Scale = 1.0`, `Apply Scalings = FBX Units Scale`.
   - `Forward = -Z Forward`, `Up = Y Up`.
   - **`Add Leaf Bones = OFF`** (crítico en armatures).
   - `Path Mode = Copy` (+ `Embed Textures` si quieres un único archivo portable).
3. **Diferencia crítica de PBR (Blender/glTF → Unity)**:
   - Blender y glTF usan **Roughness** (`0 = brillante`, `1 = mate`).
   - Unity **URP Lit** usa **Smoothness** (`1 - Roughness`) guardado en el **canal Alpha del Metallic Map** (o `HDRP MaskMap`: `R = Metallic`, `G = AO`, `B = Detail`, `A = Smoothness`).
4. **Automatiza con `AssetPostprocessor`**: no configures a mano 50 FBX en el Inspector; procesa por ruta (`Assets/_Project/Art/Models/Characters/` vs `Props/` vs `Environment/`).
5. **Convención de carpetas**:
   - `Assets/_Project/Art/Models/Characters/` → `ModelImporterAnimationType.Human`, `BlendShapes = ON`.
   - `Assets/_Project/Art/Models/Props/` → `None` animation, `_Collider` oculto como `MeshCollider (Convex)`.
   - `Assets/_Project/Art/Models/Environment/` → genera `Lightmap UVs` si usarás iluminación horneada (`Baked`).

### Anti-patrones prohibidos

- Exportar toda la escena de Blender (incluyendo `Camera`, `Light` y cubos de prueba) dentro del mismo FBX del prop.
- Olvidar desactivar `importCameras` e `importLights` en Unity.
- Asignar un `Roughness` en escala de grises directo al campo `Smoothness` sin invertir (`1 - roughness`).
- Sobrescribir ajustes manuales del artista en cada reimportación (limita el `AssetPostprocessor` con un prefijo/carpeta o revisa `assetImporter.importSettingsMissing`).

## Flujo de trabajo paso a paso

### Paso 1: Exportar desde Blender (`batch_export_unity.py`)

Usa el script en [references/blender-to-unity-pipeline.md](references/blender-to-unity-pipeline.md) para exportar colecciones completas como archivos individuales `<Nombre>.fbx` o `<Nombre>.glb` directamente hacia `Assets/_Project/Art/Models/<Subcarpeta>/`.

### Paso 2: Empaquetar texturas PBR (si usas FBX + URP/HDRP)

- Usa `Albedo` (sRGB), `Normal` (OpenGL `+Y`, marcado como `Normal map` en Unity) y convierte `Roughness` → `Smoothness = 1 - Roughness` en el canal Alpha de `MetallicSmoothness`.
- Si importas `.glb` con **`com.unity.cloud.gltfast`**, el paquete hace la conversión de Roughness automáticamente.

### Paso 3: Instalar `ModelImportPostprocessor.cs`

Coloca el script de [references/blender-to-unity-pipeline.md](references/blender-to-unity-pipeline.md) en `Assets/_Project/Scripts/Editor/` para automatizar:
- Desactivar cámaras/luces y fijar `globalScale = 1f`.
- Activar `Humanoid` automáticamente en `.../Characters/`.
- Activar `generateSecondaryUV` (Lightmap UVs) en `.../Environment/`.
- Convertir hijos `*_Collider` en `MeshCollider (convex = true)` y desactivar su `MeshRenderer` en `OnPostprocessModel`.

### Paso 4: Validar en Unity

- Arrastra el prefab o FBX a una escena limpia junto a una cápsula de `1.8 m` de referencia.
- Verifica: tamaño en metros, eje frontal `+Z` azul mirando hacia adelante, pivote apoyado en `Y = 0` y normales/materiales correctos (sin aspecto plástico ni magenta).

## Checklist de verificación

- [ ] Se eligió `.fbx` (rigs/LODs) o `.glb` con `glTFast` (props PBR rápidos).
- [ ] Exportación Blender usa `FBX Units Scale`, `-Z Forward`, `Y Up` y `Add Leaf Bones: OFF`.
- [ ] `Roughness` se convirtió a `Smoothness` (`1 - R`) en URP o `MaskMap` en HDRP.
- [ ] `ModelImportPostprocessor.cs` reside en `Assets/_Project/Scripts/Editor/`.
- [ ] Se verificó escala, orientación `+Z` y pivote en Unity junto a una referencia de `1.8 m`.

## Referencias

- Script `bpy` `batch_export_unity.py`, `ModelImportPostprocessor.cs` y tabla de conversión PBR (URP/HDRP) en [references/blender-to-unity-pipeline.md](references/blender-to-unity-pipeline.md).
