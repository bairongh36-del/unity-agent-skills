---
name: unity-mpfb2-characters
description: >-
  Crea humanos realistas, hiperrealistas o AAA en Blender con MPFB 2 y MPFB 2 AI Edition (AI 3D Generator Meshy/Tripo, AI Character Wrap, AI Wearable Outfit System, AI Headshot CPU con MICA/FLAME/MediaPipe) listos para Unity 6 Humanoid (rig GameEngine/Mixamo, material PBR GameEngine, Export Copy, visemes, piel URP/HDRP SSS). Actívala de inmediato incluso con prompts mínimos sin detalles como "crea un humano para un juego AAA", "haz un protagonista realista", "doble digital desde foto", "convierte este modelo IA en personaje" o "create an AAA human character".
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.2.0"
  category: "3d-pipeline"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity MPFB 2 Characters (+ MPFB 2 AI Edition)

Crea **personajes humanos AAA, realistas e hiperrealistas listos para animar en Unity 6** usando **MPFB 2** y **MPFB 2 AI Edition** en Blender 4.2+ — desde un prompt de una sola línea, una fotografía frontal o una malla generada por IA (**Meshy / Tripo**).

## Prompts simples que activan esta skill

- `"Crea un humano para un juego AAA."`
- `"Crea un protagonista realista desde esta foto frontal (AI Headshot CPU)."`
- `"Convierte este personaje o armadura de Tripo/Meshy en un humano jugable para Unity 6 (Character Wrap + Wearable Outfit)."`
- `"Create an AAA hyperrealistic human character in Blender with MPFB 2 AI Edition ready for Unity 6."`

## Modo Autónomo AAA (Prompt mínimo / cero fricción)

Cuando el usuario pida un **humano para un juego AAA**, un **protagonista realista** o un **doble digital** con un prompt corto o sin detalles técnicos:

1. **NO interrumpas con un cuestionario largo de configuración.** Arranca de inmediato con valores AAA seguros.
2. **Inspecciona en silencio el entorno**:
   - Unity: lee `ProjectSettings/ProjectVersion.txt` y `Packages/manifest.json` para detectar **HDRP** vs **URP** (y `com.unity.animation.rigging`).
   - Blender MCP: ejecuta `dir(bpy.ops.mpfb)` para detectar **MPFB 2 AI Edition** vs **MPFB 2 estándar**.
3. **Auto-elige la ruta según la entrada del usuario**:
   - **Solo prompt AAA / texto**: *AI 3D Generator* (Meshy/Tripo asíncrono en A/T-Pose) → *AI Character Wrap* (o personaje base MPFB 2 + *AI Wearable Outfit* si no hay API/créditos activos).
   - **Foto frontal**: *AI Headshot CPU* (MICA ONNX INT8 + FLAME + cabello 3D procedural con MediaPipe) + *AI Wearable Outfit*.
   - **Malla `.glb`/escultura externa**: *AI Character Wrap* (topología limpia + *Joint Helpers* + *bake* difuso).
   - **Ropa o armadura estática**: *AI Wearable Outfit System* (retopología + *Auto Skin Weight Transfer* + *Smart Outfit Layering*).
4. **Aplica defaults AAA y entrega**:
   - Material **`GameEngine`** (con texturas *baked* guardadas en PNG en disco), rig **`GameEngine`** (o `Mixamo` Unity rig), `Visemes 01/02` + `Faceunits 01` preservados, **`Export Copy`**, FBX (`Add Leaf Bones: OFF`), **`Humanoid`** en Unity 6 y materiales **HDRP SSS** (si hay HDRP) o **URP Lit** (tabla completa en [references/mpfb2-ai-edition-pipeline.md](references/mpfb2-ai-edition-pipeline.md)).
   - Si Blender MCP no está conectado, entrega de inmediato el script `bpy` auto-detectable + pasos cortos de UI + configuración de Unity sin quedarte bloqueado.

## Reglas de oro (MPFB 2 & AI Edition → Unity 6)

1. **Extensión en Blender 4.2+**: usa **MPFB 2 AI Edition** (cuando esté instalada) o MPFB 2 oficial (`Get Extensions → MPFB` + `makehuman_system_assets`).
2. **Material obligatorio para exportar: `GameEngine`**: evita los nodos procedurales de Cycles; desmarca `Material Instances`.
3. **Guarda SIEMPRE las texturas horneadas (*baked*) antes del FBX**: las imágenes generadas por *AI Character Wrap* o *AI Headshot CPU* que quedan solo en memoria RAM importan en blanco/rosa en Unity.
4. **Rig obligatorio para Unity Mecanim (`Humanoid`)**: usa **`GameEngine` rig** (100% directo) o **`Mixamo` con extensiones Unity**. Nunca exportes `Default` ni huesos `ORG-*` de Rigify como `Humanoid`.
5. **Crea SIEMPRE un `Export Copy`**: guarda primero el `.blend` maestro editable; el *Export Copy* aplica shape keys, elimina *helpers*, procesa máscaras de *Smart Outfit Layering* y preserva *visemes*.
6. **Ropa fija vs modular (*AI Wearable Outfit System*)**:
   - **Personaje único/fijo**: aplica las máscaras de *Smart Outfit Layering* en el *Export Copy* para cero *clipping* y menos triángulos ocultos.
   - **Equipamiento intercambiable (RPG/Survival)**: exporta cada prenda como `SkinnedMeshRenderer` separado compartiendo el mismo `Armature` (usa `ModularOutfitBinder` en `unity-animation-and-rigging`).
7. **Headshot CPU → Unity**: verifica `LeftEye`, `RightEye` y `Jaw` en `Humanoid → Configure → Head`, evita animar simultáneamente hueso y *blendshape* sobre el mismo canal facial, y vincula el cabello 3D procedural (MediaPipe) 100% al hueso `head`.
8. **URP vs HDRP**: `HDRP/Lit` (Subsurface Scattering + Diffusion Profile) + `HDRP/Hair` para hiperrealismo PC/consola; `URP/Lit` (+ **Proxy** para móvil/WebGL) cuando no haya HDRP.

### Anti-patrones prohibidos

- Preguntar 8 cosas técnicas cuando el usuario solo dijo *"crea un humano para un juego AAA"*.
- Exportar FBX sin guardar en disco (`img.save()`) las texturas *baked* de *Character Wrap* o *Headshot CPU*.
- Hacer `Bake shapekeys` / `Delete helpers` sobre el único `.blend` maestro.
- Olvidar `Smart Outfit Layering` / `delete groups` (piel atravesando la ropa) o exportar con `Add Leaf Bones: ON`.
- Usar el material procedural *Enhanced Skin* de Cycles esperando que luzca igual en Unity.

## Flujo de trabajo paso a paso

### Paso 1: Detectar Unity y Blender MCP (silenciosamente)

- Lee `ProjectSettings/ProjectVersion.txt` y `Packages/manifest.json` (detecta URP/HDRP, Animation Rigging).
- Ejecuta `list_mpfb_operators()` del script en [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md) para detectar **MPFB 2 AI Edition** (`ai`, `wrap`, `headshot`, `outfit`, `meshy`, `tripo`, `hair`) vs MPFB 2 estándar.

### Paso 2: Generar o adaptar el personaje maestro (`.blend`)

Sigue el detalle completo de los 4 módulos en [references/mpfb2-ai-edition-pipeline.md](references/mpfb2-ai-edition-pipeline.md):
1. **AI 3D Generator (Meshy/Tripo)** en A/T-Pose → `ArtSource/RawAI/` (sin pedestal ni sombras horneadas).
2. **AI Character Wrap**: proyecta topología MPFB 2, recalcula *Joint Helpers* y hornea textura difusa al UV estándar.
3. **AI Headshot CPU** (si hay foto frontal): reconstrucción MICA/FLAME en CPU, proyección de piel, ajuste de rig facial y cabello 3D procedural con MediaPipe.
4. **AI Wearable Outfit System**: retopología, *Auto Skin Weight Transfer* y *Smart Outfit Layering* (o exportación modular para RPG).
5. Guarda `ArtSource/Blender/<Nombre>_Master.blend` con material `GameEngine` y rig `GameEngine` / `Mixamo`.

### Paso 3: `Export Copy`, guardado de texturas y FBX

- Genera el **`Export Copy`** (conservando el maestro intacto).
- Ejecuta `export_selected_mpfb2_fbx()` de [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md): guarda automáticamente imágenes *baked* en `Textures/*.png`, valida `Mask modifiers`/triángulos y exporta FBX (`Add Leaf Bones: OFF`, `Path Mode: Copy`).

### Paso 4: Importar y configurar en Unity 6

1. Coloca el FBX en `Assets/_Project/Art/Models/Characters/`.
2. Configura `Animation Type: Humanoid` → `Create From This Model` → `Apply`, revisando en `Configure...` T-Pose verde y (`Head`) `LeftEye`, `RightEye`, `Jaw`.
3. Aplica los materiales **HDRP SSS** o **URP Lit** (piel, córnea, cabello `Alpha Clipping` / `HDRP/Hair`, tela) según la tabla en [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md).
4. Conecta locomoción, retargeting Mixamo, IK y ropa modular (`ModularOutfitBinder`) mediante **`unity-animation-and-rigging`**.

## Checklist de verificación

- [ ] El agente ejecutó el flujo con defaults AAA sin frenar con preguntas innecesarias.
- [ ] Existe `.blend` maestro editable separado del `Export Copy`.
- [ ] Texturas *baked* (Wrap / Headshot CPU) guardadas en disco (`Textures/*.png`) antes de exportar FBX.
- [ ] Material `GameEngine` + rig `GameEngine` / `Mixamo` Unity (Humanoid 100% verde, `LeftEye`/`RightEye`/`Jaw` verificados si aplica).
- [ ] Cabello 3D procedural (MediaPipe) vinculado al hueso `head` y *Smart Outfit Layering* aplicado sin *clipping* (o prendas separadas para ropa modular).
- [ ] Shaders documentados para el pipeline real del proyecto (HDRP SSS vs URP Lit).

## Referencias

- Pipeline completo de **MPFB 2 AI Edition** (*AI 3D Generator*, *AI Character Wrap*, *AI Wearable Outfit System*, *AI Headshot CPU*) y defaults autónomos AAA en [references/mpfb2-ai-edition-pipeline.md](references/mpfb2-ai-edition-pipeline.md).
- Configuración MPFB 2 → FBX → Unity 6, script `bpy` con auto-detección AI Edition y guardado automático de texturas *baked*, y tabla URP/HDRP en [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md).
