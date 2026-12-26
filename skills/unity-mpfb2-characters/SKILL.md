---
name: unity-mpfb2-characters
description: >-
  Crea humanos realistas, hiperrealistas o AAA en Blender con MPFB 2 y MPFB 2 AI Edition desde un prompt mínimo sin detalles. Lanza automáticamente subagentes de referencias visuales (personajes, vestuario y assets) y las envía a MPFB 2; ajusta caderas, cuerpo, cintura, brazos, piernas, cabeza, cara y mandíbula paramétricamente; combina MPFB 2, Meshy o Tripo con AI Character Wrap, AI Wearable Outfit System y AI Headshot CPU avanzado (MICA/FLAME/MediaPipe) hacia Unity 6 Humanoid URP/HDRP SSS. Actívala con prompts breves como "crea un humano realista", "crea un juego hiperrealista", "crea un humano AAA", "personaje parecido a..." o "create a realistic human character".
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.3.0"
  category: "3d-pipeline"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity MPFB 2 Characters (+ MPFB 2 AI Edition)

Crea **personajes humanos AAA, realistas e hiperrealistas listos para animar en Unity 6** usando **MPFB 2** y **MPFB 2 AI Edition** en Blender 4.2+, a partir de una indicación leve y sin pedir detalles técnicos al usuario.

## Prompts simples que activan esta skill

- `"Crea un humano realista."`
- `"Crea un juego hiperrealista con protagonista y enemigos."`
- `"Haz un personaje parecido a un detective veterano y prepáralo para Unity 6."`
- `"Create an AAA hyperrealistic human character with armor ready for Unity 6."`

## Modo Autónomo AAA + Subagentes de Referencias (Prompt mínimo / cero fricción)

Cuando el usuario dé una indicación leve (sin medidas, sin estilo detallado ni pasos técnicos):

### Paso A — Cero interrogatorio y detección silenciosa
1. **NO interrogues al usuario** con listas de parámetros corporales o técnicos. Infiere de inmediato el arquetipo, género/edad aproximada, proporciones anatómicas, vestuario y paleta realista a partir del prompt.
2. **Inspecciona en silencio el entorno**:
   - Unity: lee `ProjectSettings/ProjectVersion.txt` y `Packages/manifest.json` para detectar **HDRP** vs **URP** (y `com.unity.animation.rigging`).
   - Blender MCP: ejecuta `list_mpfb_operators()` de [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md) para detectar **MPFB 2 AI Edition** vs **MPFB 2 estándar**.

### Paso B — Reactivación automática de subagentes de referencias visuales
Si el agente anfitrión soporta **subagentes y generación de imágenes**, lánzalos **en paralelo** antes de construir en Blender (si no, usa degradación ordenada descrita en [references/mpfb2-ai-edition-pipeline.md](references/mpfb2-ai-edition-pipeline.md)):
1. **`character-ref-artist`**: genera en `ArtSource/References/`:
   - `<Nombre>_HeadshotRef.png` — retrato frontal de estudio neutro, sin sombras duras ni accesorios que tapen el rostro (optimizado para **AI Headshot CPU**: MICA/FLAME + MediaPipe Hair).
   - `<Nombre>_FullBody_APose.png` — cuerpo completo en **A-Pose**, fondo gris neutro, sin pedestal (para proporciones y **Meshy/Tripo Image-to-3D**).
2. **`asset-outfit-ref-artist`**: genera en `ArtSource/References/` referencias aisladas con iluminación difusa pareja y sin sombras horneadas:
   - `<Nombre>_OutfitRef.png` (vestuario/armadura del personaje).
   - `<Asset>_Ref.png` (armas, props y assets clave del juego).
3. **`blender-mpfb2-executor`** *(o el agente principal vía Blender MCP)*: sanitiza nombres a `[A-Za-z0-9_-]`, valida que todas las rutas permanezcan dentro de `ArtSource/References/` (`prepare_reference_images_for_mpfb2()`) y las envía directamente a **MPFB 2 AI Edition** dentro de Blender.

### Paso C — Combinación automática en MPFB 2 AI Edition
Combina dinámicamente todas las capacidades (ver recetas y presets en [references/mpfb2-ai-edition-pipeline.md](references/mpfb2-ai-edition-pipeline.md)):
1. **Creación base (MPFB 2, Meshy o Tripo)**:
   - Genera el cuerpo con **MPFB 2** nativo **o** envía `<Nombre>_FullBody_APose.png` al **AI 3D Generator** (Meshy/Tripo asíncrono en A/T-Pose) → **`AI Character Wrap`** (proyección de topología limpia MPFB 2 + recálculo de *Joint Helpers* + *bake* difuso al UV estándar).
2. **Esculpido paramétrico anatómico y facial obligatorio**:
   - **Nunca** dejes el maniquí genérico por defecto. Ajusta automáticamente en MPFB 2 (*shape keys* / targets mediante `discover_mpfb2_anatomy_controls()` y `apply_anatomy_profile()`): **caderas, cintura, cuerpo/torso, hombros, brazos, manos, piernas, cabeza, cara, pómulos, ojos, nariz, boca, barbilla y mandíbula** según el arquetipo inferido del prompt.
3. **Rostro hiperrealista o parecido a un personaje → `AI Headshot CPU` avanzado**:
   - Si el usuario pide un juego hiperrealista, un humano realista o *"algo parecido a..."*, envía `<Nombre>_HeadshotRef.png` (o la foto aportada) a **AI Headshot CPU** con todas sus funciones avanzadas activas: **MICA (ONNX Runtime INT8) + FLAME** biométrico, adaptación de tono de piel y proyección fotográfica, reajuste del rig facial (**ojos, párpados y mandíbula**) y **cabello 3D procedural** segmentado con **MediaPipe** vinculado al hueso `head`, combinado con el cuerpo esculpido/envuelto.
4. **Vestuario y assets integrados**:
   - Envía `<Nombre>_OutfitRef.png` al **AI 3D Generator** (Meshy/Tripo) → **`AI Wearable Outfit System`** (retopología + *Auto Skin Weight Transfer* + *Smart Outfit Layering* sin *clipping*).
   - Envía `<Asset>_Ref.png` a Meshy/Tripo y limpia props estáticos con **`unity-blender-modeling-prep`**.

### Paso D — Exportación segura y configuración en Unity 6
- Guarda `ArtSource/Blender/<Nombre>_Master.blend` (sin sobrescribir un maestro existente sin respaldo).
- Material **`GameEngine`** (sin *Material Instances*), rig **`GameEngine`** o **`Mixamo` Unity**, `Visemes 01/02` + `Faceunits 01` preservados.
- Genera **`Export Copy`**, guarda automáticamente todas las texturas *baked* en `Textures/*.png`, exporta FBX (`Add Leaf Bones: OFF`), configura **`Humanoid`** (`LeftEye`, `RightEye`, `Jaw` en verde), aplica **HDRP SSS** o **URP Lit** y conecta locomoción/IK/ropa modular vía **`unity-animation-and-rigging`**.

## Reglas de oro (MPFB 2 & AI Edition → Unity 6)

1. **Extensión en Blender 4.2+**: usa **MPFB 2 AI Edition** (cuando esté instalada) o MPFB 2 oficial (`Get Extensions → MPFB` + `makehuman_system_assets`).
2. **Anatomía y rostro siempre ajustados**: cada humano debe tener esculpido coherente en **caderas, cintura, torso, brazos, piernas, cabeza, cara y mandíbula** — jamás entregues un cuerpo base genérico sin personalidad.
3. **Referencias primero (`Reference-First`)**: activa subagentes para generar `HeadshotRef`, `FullBody_APose`, `OutfitRef` y `AssetRef` e introdúcelas en MPFB 2 / Meshy / Tripo antes de modelar a ciegas.
4. **Material obligatorio `GameEngine` y texturas *baked* guardadas**: las imágenes en RAM de *Character Wrap* o *AI Headshot CPU* deben guardarse en PNG antes del FBX o Unity importará materiales blancos/rosas.
5. **Rig obligatorio `GameEngine` o `Mixamo` Unity**: nunca exportes `Default` ni huesos `ORG-*` de Rigify como `Humanoid`.
6. **`Export Copy` no destructivo**: protege el `.blend` maestro editable; el *Export Copy* aplica shape keys, elimina *helpers* y resuelve *Smart Outfit Layering*.
7. **Ropa fija vs modular**: en personaje fijo aplica máscaras en *Export Copy* (0 *clipping*); en RPG/Survival exporta prendas como `SkinnedMeshRenderer` separados compartiendo `Armature` (`ModularOutfitBinder`).
8. **Headshot CPU → Unity**: valida `LeftEye`, `RightEye` y `Jaw` en `Humanoid → Configure → Head`, evita animar hueso + *blendshape* sobre el mismo canal facial, y vincula el cabello 3D (MediaPipe) 100% al hueso `head`.
9. **Seguridad de rutas y metadatos**: sanitiza nombres de archivo/objeto a `[A-Za-z0-9_-]`, mantén todas las referencias dentro de `ArtSource/References/` y nunca ejecutes `eval`/`exec` ni código externo en `bpy`.

### Anti-patrones prohibidos

- Dejar el maniquí base de MPFB 2 sin ajustar caderas, cintura, brazos, cuerpo, cabeza, cara ni mandíbula.
- Pedir al usuario un formulario de medidas corporales o parámetros técnicos ante un prompt leve.
- Saltarse la generación de imágenes de referencia con subagentes cuando el entorno los soporta.
- Exportar FBX sin guardar en disco (`img.save()`) las texturas *baked* de *Wrap* o *Headshot CPU*.
- Destruir el único `.blend` maestro con `Bake shapekeys` / `Delete helpers` o exportar con `Add Leaf Bones: ON`.
- Usar el material procedural *Enhanced Skin* de Cycles esperando que luzca igual en Unity.

## Flujo de trabajo paso a paso

1. **Detectar entorno en silencio**: revisa `ProjectVersion.txt`, `Packages/manifest.json` y ejecuta `list_mpfb_operators()`.
2. **Generar referencias en paralelo**: dispara `character-ref-artist` y `asset-outfit-ref-artist` → guarda en `ArtSource/References/` (o aplica degradación limpia si faltan herramientas).
3. **Construir en Blender (MPFB 2 AI Edition)**:
   - Valida rutas con `prepare_reference_images_for_mpfb2()`.
   - Crea base (**MPFB 2**, **Meshy** o **Tripo** + **`AI Character Wrap`**).
   - Esculpe cuerpo/rostro con `discover_mpfb2_anatomy_controls()` + `apply_anatomy_profile()` (presets en [references/mpfb2-ai-edition-pipeline.md](references/mpfb2-ai-edition-pipeline.md)).
   - Aplica **`AI Headshot CPU`** avanzado (MICA/FLAME + proyección de piel + rig facial + cabello 3D MediaPipe) cuando se pida realismo/hiperrealismo o parecido.
   - Añade **`AI Wearable Outfit System`** (retopo + pesos + *Smart Outfit Layering*) y guarda `<Nombre>_Master.blend`.
4. **Exportar FBX seguro**: crea `Export Copy` y ejecuta `export_selected_mpfb2_fbx()` de [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md).
5. **Configurar Unity 6**: importa en `Assets/_Project/Art/Models/Characters/`, activa `Humanoid` (`LeftEye`/`RightEye`/`Jaw`), aplica **HDRP SSS** o **URP Lit** y enlaza animaciones/IK/`ModularOutfitBinder` con **`unity-animation-and-rigging`**.

## Checklist de verificación

- [ ] Se arrancó sin frenar con preguntas técnicas ante un prompt mínimo.
- [ ] Subagentes generaron y validaron referencias en `ArtSource/References/` (o se documentó el fallback usado).
- [ ] Se esculpieron caderas, cintura, torso/hombros, brazos, piernas, cabeza, cara y mandíbula (no maniquí genérico).
- [ ] En prompts hiperrealistas o de parecido se aplicó *AI Headshot CPU* avanzado (MICA/FLAME + piel + rig facial + cabello MediaPipe) combinado con el cuerpo y vestuario.
- [ ] `.blend` maestro separado del `Export Copy` y texturas *baked* guardadas en `Textures/*.png` antes del FBX.
- [ ] Material `GameEngine` + rig `GameEngine`/`Mixamo` (`Humanoid` verde, `LeftEye`/`RightEye`/`Jaw`), cabello vinculado a `head` y *Smart Outfit Layering* sin *clipping*.

## Referencias

- Pipeline completo **MPFB 2 AI Edition v2.3.0** (orquestación de subagentes visuales, presets anatómicos/faciales, *AI 3D Generator*, *AI Character Wrap*, *AI Wearable Outfit System*, *AI Headshot CPU* avanzado y fallbacks) en [references/mpfb2-ai-edition-pipeline.md](references/mpfb2-ai-edition-pipeline.md).
- Configuración MPFB 2 → FBX → Unity 6, helpers `bpy` (`prepare_reference_images_for_mpfb2`, `discover_mpfb2_anatomy_controls`, `apply_anatomy_profile`, `export_selected_mpfb2_fbx`) y tabla URP/HDRP en [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md).
