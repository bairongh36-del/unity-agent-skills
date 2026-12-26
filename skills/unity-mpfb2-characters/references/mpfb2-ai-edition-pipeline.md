# MPFB 2 AI Edition — Pipeline Completo hacia Unity 6 (`v2.3.0`)

**MPFB 2 AI Edition** combina **subagentes de referencias visuales**, **esculpido paramétrico automático de cuerpo y rostro**, generación 3D (**Meshy / Tripo / MPFB 2**), reconstrucción biométrica **AI Headshot CPU**, adaptación **AI Character Wrap** y vestuario inteligente **AI Wearable Outfit System** para entregar personajes AAA listos en **Unity 6 (`6000.x` + `2022.3 LTS`)** desde un prompt mínimo.

```text
[ Prompt leve / Foto ]
        │
        ▼
[ Subagentes visuales en paralelo ] ──► ArtSource/References/*.png
  ├─ character-ref-artist   (HeadshotRef + FullBody_APose)
  └─ asset-outfit-ref-artist (OutfitRef + AssetRef)
        │
        ▼
[ blender-mpfb2-executor / MPFB 2 AI Edition ]
  ├─ Cuerpo base: MPFB 2 paramétrico  O  Meshy/Tripo (AI 3D Generator) → AI Character Wrap
  ├─ Esculpido anatómico/facial automático (caderas, cintura, torso, brazos, piernas, cabeza, cara, mandíbula)
  ├─ Rostro hiperrealista / parecido → AI Headshot CPU avanzado (MICA/FLAME + piel + rig facial + cabello MediaPipe)
  └─ Ropa / armadura → AI Wearable Outfit System (retopo + Auto Skin Weight Transfer + Smart Outfit Layering)
        │
        ▼
[ Export Copy + Baked PNGs → FBX → Unity 6 URP/HDRP + Humanoid + IK / ModularOutfitBinder ]
```

---

## 1. Valores por defecto autónomos AAA (cero fricción)

Cuando el usuario pida *"crea un humano realista"*, *"crea un juego hiperrealista"* o *"crea un humano AAA"* sin detalles técnicos, detecta primero el proyecto Unity (`ProjectSettings/ProjectVersion.txt`, `Packages/manifest.json`) y Blender MCP (`dir(bpy.ops.mpfb)`), y aplica directamente esta tabla **sin interrumpir al usuario con preguntas innecesarias**:

| Entorno detectado | Pipeline de render en Unity | Shaders recomendados | Texturas | Presupuesto tris (Héroe / NPC) |
| --- | --- | --- | --- | --- |
| **HDRP detectado** | `HDRP` | `HDRP/Lit` SSS + Diffusion Profile (piel), `HDRP/Hair`, `HDRP/Fabric` | `4K` héroe / `2K` NPC | `40k–80k` / `15k–25k` |
| **URP PC/Consola** *(default si no hay HDRP)* | `URP` | `URP/Lit` piel (`Smoothness 0.25–0.40`), córnea (`0.90`), cabello `Alpha Clipping` | `2K` héroe / `1K` NPC | `20k–45k` / `8k–15k` |
| **Móvil / WebGL** | `URP` | `URP/Lit` + **MPFB 2 Proxy** en el *Export Copy* | `1K` (`ASTC` / `BC7`) | `8k–15k` / `4k–8k` |

**Defaults universales adicionales:**
- **Material en Blender**: `GameEngine` (desmarcar *Material Instances*).
- **Rig principal**: `GameEngine` rig (mapeo 100% directo a Unity Mecanim `Humanoid`) o `Mixamo` con extensiones Unity si el proyecto usará animaciones Mixamo.
- **Facial**: conservar `Visemes 01/02`, `Faceunits 01` y los huesos reajustados de ojos, párpados y mandíbula.
- **Exportación**: crear siempre `Export Copy` (manteniendo el `.blend` maestro intacto) → FBX con `Add Leaf Bones: OFF`, `Path Mode: Copy`, `Embed Textures` (o carpeta `Textures/`).

---

## 2. Orquestación Automática de Subagentes Visuales (`Reference-First`)

Antes de modelar o envolver a ciegas, el agente principal reactiva automáticamente estos **3 roles de subagente** (lanzando los 2 artistas **en paralelo**) para generar imágenes de referencia limpias y enviarlas directamente al complemento **MPFB 2 AI Edition** dentro de Blender:

| Subagente | Responsabilidad | Entregables (rutas seguras bajo `ArtSource/References/`) |
| --- | --- | --- |
| **`character-ref-artist`** | Diseñar la identidad visual facial y corporal coherente con el prompt | `<Nombre>_HeadshotRef.png` + `<Nombre>_FullBody_APose.png` |
| **`asset-outfit-ref-artist`** | Generar prendas, armaduras, armas y props aislados para 3D | `<Nombre>_OutfitRef.png` + `<Asset>_Ref.png` |
| **`blender-mpfb2-executor`** | Validar rutas, enviar referencias a MPFB 2 AI Edition (`AI Headshot CPU`, `AI 3D Generator`), esculpir anatomía/rostro, aplicar *Wrap* + *Outfit* y preparar `Export Copy` | `<Nombre>_Master.blend` + `Exports/<Nombre>.fbx` + `Textures/*.png` |

> **Seguridad de nombres y rutas**: sanitiza `<Nombre>` y `<Asset>` a `[A-Za-z0-9_-]` únicamente. Verifica con `prepare_reference_images_for_mpfb2()` que ninguna ruta salga de `ArtSource/References/` (sin `..`).

### Plantillas de prompts para las imágenes de referencia

- **`<Nombre>_HeadshotRef.png`** *(para **AI Headshot CPU**: MICA + FLAME + MediaPipe Hair)*:
  ```text
  Photorealistic frontal head-and-shoulders studio portrait of [arquetipo inferido],
  looking directly into camera, neutral relaxed expression, mouth closed, both eyes open,
  hair clearly separated from background, no sunglasses, no hat, no hands near face,
  even soft flat studio lighting, neutral mid-gray seamless backdrop, sharp facial anatomy
  ```
- **`<Nombre>_FullBody_APose.png`** *(para **Meshy/Tripo Image-to-3D** y guía anatómica)*:
  ```text
  Full-body character concept sheet of [arquetipo inferido], symmetric neutral A-pose,
  arms 40 degrees away from torso, legs slightly apart, realistic anatomical proportions,
  head-to-toe visible with feet flat on ground, no pedestal, no floor shadows,
  plain neutral gray background, even diffuse studio lighting, PBR-friendly materials
  ```
- **`<Nombre>_OutfitRef.png` / `<Asset>_Ref.png`** *(para **AI Wearable Outfit** y props)*:
  ```text
  Isolated [prenda / armadura / arma / prop] game asset for 3D reconstruction,
  front orthographic-style view, clean watertight silhouette, crisp PBR materials,
  no mannequin face, no stand or pedestal, plain neutral gray background, even diffuse lighting, no baked shadows
  ```

### Degradación ordenada según capacidades del agente

| Capacidades disponibles | Flujo automático |
| --- | --- |
| **Subagentes + generación de imagen + Blender MCP** | Flujo completo en paralelo: subagentes → `ArtSource/References/` → MPFB 2 AI Edition en Blender. |
| **Generación de imagen + Blender MCP** *(sin subagentes)* | El agente principal genera secuencialmente `HeadshotRef`, `FullBody_APose`, `OutfitRef` y `AssetRef` y los envía a MPFB 2. |
| **Sin generador de imagen** *(con Blender MCP)* | Si el usuario aportó foto, úsala en *AI Headshot CPU*. Si no, combina **MPFB 2 paramétrico** + **Meshy/Tripo Text-to-3D** (*AI 3D Generator*) + *AI Character Wrap* / *AI Wearable Outfit*. |
| **Sin Blender MCP** | Entrega los prompts de referencia listos, los scripts `bpy` de [mpfb2-unity-workflow.md](mpfb2-unity-workflow.md) y los pasos exactos de UI en MPFB 2 AI Edition + Unity 6. |

---

## 3. Esculpido Paramétrico Automático de Cuerpo y Rostro (MPFB 2)

**Regla obligatoria**: jamás dejes el maniquí base genérico de MPFB 2. Independientemente de si la base proviene de MPFB 2 nativo o de un *AI Character Wrap*, ajusta las regiones anatómicas y faciales usando `discover_mpfb2_anatomy_controls()` y `apply_anatomy_profile()` (ver [mpfb2-unity-workflow.md](mpfb2-unity-workflow.md)).

### Regiones que deben revisarse y ajustarse

| Bloque | Regiones / *shape keys* a descubrir | Propósito |
| --- | --- | --- |
| **Cuerpo / Macro** | `gender`, `age`, `muscle`, `weight`, `height`, `proportions` | Establece complexión base realista |
| **Torso y cintura** | `torso`, `chest`, `shoulders`, `waist`, `stomach`, `back` | Diferencia silueta atlética, esbelta, robusta o veterana |
| **Caderas y pelvis** | `hips`, `hip`, `pelvis`, `butt` | Ajusta ancho, altura y balance pélvico real |
| **Brazos y manos** | `arms`, `upperarm`, `forearm`, `biceps`, `hand`, `finger` | Proporción de alcance, masa muscular y grosor |
| **Piernas** | `legs`, `thigh`, `calf`, `knee`, `foot` | Estabilidad visual y centro de gravedad |
| **Cabeza y cuello** | `head`, `cranium`, `neck` | Relación cabeza/cuerpo realista (`1:7.2 – 1:8`) |
| **Rostro** | `face`, `cheek`, `cheekbone`, `eye`, `eyebrow`, `nose`, `mouth`, `lips` | Rasgos individuales realistas sin aspecto genérico |
| **Mandíbula y barbilla** | `jaw`, `jawline`, `chin` | Define carácter (angular, suave, marcada, ancha) |

### Presets de arquetipo automático (valores orientativos clamped a `[-1.0, 1.0]`)

> Los nombres exactos de *targets/shape keys* en MPFB 2 varían según los packs instalados; `apply_anatomy_profile()` mapea por palabra clave de región y limita cada valor al rango seguro del slider (`[slider_min, slider_max]`).

| Arquetipo inferido del prompt | Cuerpo / Hombros / Brazos | Cintura / Caderas | Cabeza / Rostro | Mandíbula / Barbilla |
| --- | --- | --- | --- | --- |
| **Humano realista estándar** *(prompt neutro)* | `muscle +0.20`, `shoulders +0.10`, `arms +0.08` | `waist -0.08`, `hips +0.05` | `face` sutil asimetría/pómulos `+0.12`, `nose +0.08` | `jaw +0.12`, `chin +0.05` |
| **Guerrero / Soldado AAA** | `muscle +0.55`, `shoulders +0.35`, `chest +0.25`, `arms +0.40`, `thigh +0.25` | `waist -0.15`, `hips -0.05` | `neck +0.25`, `cheekbone +0.20`, `brow +0.20` | `jaw +0.38`, `chin +0.22` |
| **Heroína atlética / ágil** | `muscle +0.32`, `shoulders +0.10`, `arms +0.18`, `height +0.08` | `waist -0.25`, `hips +0.25`, `thigh +0.15` | `head -0.04`, `cheekbone +0.25`, `eyes +0.08`, `lips +0.10` | `jaw +0.05`, `chin +0.08` |
| **Detective / Protagonista veterano** | `age +0.45`, `weight +0.15`, `shoulders +0.18`, `arms +0.12` | `waist +0.12`, `hips +0.05` | `face` textura madura, `cheek -0.08`, `nose +0.14` | `jaw +0.24`, `chin +0.16` |
| **Villano imponente / Titán** | `height +0.35`, `muscle +0.65`, `shoulders +0.45`, `arms +0.45` | `waist -0.05`, `hips +0.05` | `neck +0.35`, `brow +0.35`, `cheekbone +0.28` | `jaw +0.48`, `chin +0.30` |

---

## 4. Módulo 1 — Generación 3D con IA Integrada (*AI 3D Generator*)

Crea personajes completos, prendas y accesorios sin salir de Blender:
- **Texto a 3D e Imagen a 3D**: conecta **Meshy** y **Tripo** directamente desde el panel de MPFB 2 AI Edition enviando las imágenes de `ArtSource/References/` (`FullBody_APose`, `OutfitRef`, `AssetRef`).
- **Flujo asíncrono sin bloqueos**: procesa y descarga modelos `.glb` en segundo plano mientras se continúa trabajando en la escena, importándolos con preparación automática de postura (**A-Pose / T-Pose**).
- **Combinación flexible**: el personaje principal puede nacer en **MPFB 2**, en **Meshy** o en **Tripo**, y combinarse en la misma escena con **AI Character Wrap**, **esculpido paramétrico**, **AI Headshot CPU** y **AI Wearable Outfit System**.
- **Reglas para prompts limpios**: exige *"A-pose, arms separated from torso, isolated character/garment, no pedestal, no background, even diffuse lighting, no baked shadows"*, y guarda los `.glb` crudos en `ArtSource/RawAI/` (nunca sueltos en `Assets/`).

---

## 5. Módulo 2 — Conversión Instantánea de Mallas (*AI Character Wrap* / CC Wrap)

Transforma cualquier escultura externa o `.glb` de **Meshy/Tripo** en un personaje articulado con topología estándar MPFB 2:
1. **Envoltorio inteligente de topología**: alinea y proyecta la malla base limpia de MPFB 2 sobre la geometría externa desordenada, preservando los *edge loops* críticos de ojos, boca y articulaciones.
2. **Auto-Rigging instantáneo**: conserva y recalcula automáticamente los *Joint Helpers* internos para ajustar el esqueleto a las nuevas proporciones sin romper los pesos de piel (*skin weights*).
3. **Transferencia de texturas de alta resolución**: hornea (*bake*) automáticamente el color difuso desde la malla original hacia el mapa UV estándar de MPFB 2.
4. **Refinamiento paramétrico posterior**: una vez envuelto el cuerpo, permite ajustar sutilmente caderas, cintura, brazos, cabeza o mandíbula con los controles de MPFB 2 (o combinar con **AI Headshot CPU** si se busca rostro hiperrealista).

> **Regla crítica para Unity 6 (texturas horneadas):**
> Antes de exportar el FBX desde Blender, **guarda en disco (`img.save()` / `img.filepath_raw` en PNG) o empaqueta (`img.pack()`)** toda textura generada por el *bake*. Una imagen *baked* que solo vive en la memoria RAM de Blender provoca materiales blancos o rosados al importar en Unity. El script en [`mpfb2-unity-workflow.md`](mpfb2-unity-workflow.md) valida y guarda estas imágenes automáticamente.

---

## 6. Módulo 3 — Sistema de Vestuario Adaptable (*AI Wearable Outfit System*)

Convierte ropa o armaduras estáticas importadas o generadas con **Meshy/Tripo** (usando `<Nombre>_OutfitRef.png`) en prendas funcionales listas para animar:
1. **Retopología limpia**: optimiza mallas trianguladas o densas antes de animar para lograr deformaciones suaves en hombros, codos y rodillas.
2. **Auto Skin Weight Transfer**: transfiere los pesos de deformación desde el cuerpo base hacia la prenda y la vincula al esqueleto activo (`Armature`).
3. **Smart Outfit Layering**: detecta automáticamente la geometría del cuerpo cubierta por la ropa y oculta la piel interior mediante máscaras inteligentes (*delete groups*), eliminando penetraciones (*clipping*) en movimiento.

### Dos estrategias de exportación a Unity 6

| Caso de uso | Cómo exportar desde Blender | Qué hacer en Unity 6 |
| --- | --- | --- |
| **Personaje con vestuario fijo** *(protagonista único, NPC)* | Aplica las máscaras de *Smart Outfit Layering* en el **`Export Copy`** y exporta Armature + cuerpo enmascarado + ropa en **un solo FBX**. | Elimina triángulos ocultos para mejor rendimiento y cero *clipping*. |
| **Ropa / Armadura intercambiable en runtime** *(RPG, Survival, personalización)* | Exporta el cuerpo base completo + `Armature` en un FBX y cada prenda en su propio FBX (vinculada al mismo `Armature`, **sin** aplicar *delete* destructivo sobre el cuerpo base). | Usa `ModularOutfitBinder` (ver `unity-animation-and-rigging`) para remapear `SkinnedMeshRenderer.bones` y `rootBone` al esqueleto activo. |

---

## 7. Módulo 4 — Headshot 3 Biométrico Optimizado para CPU (*AI Headshot CPU* avanzado)

Actívalo **automáticamente** siempre que el usuario pida un **juego hiperrealista**, un **humano realista** o **algo parecido a un personaje/persona**, enviando la foto real aportada o `<Nombre>_HeadshotRef.png` generado por `character-ref-artist`. Ejecuta todas sus capacidades avanzadas en segundos **sin GPU dedicada**:
1. **Reconstrucción facial métrica real**: impulsada por **MICA (ONNX Runtime INT8)** + **FLAME** en CPU, extrayendo identidad biométrica y estructura ósea real del rostro (mandíbula, pómulos, órbita ocular, nariz y cráneo).
2. **Proyección de piel y ajuste completo del rig facial**: adapta el tono de piel global al cuerpo esculpido/envuelto, proyecta la textura fotográfica de alta fidelidad sobre el rostro y reajusta automáticamente los huesos de **ojos, párpados y mandíbula** para animación facial inmediata.
3. **Cabello 3D automático desde foto**: segmenta la silueta y el color del cabello mediante **MediaPipe** para generar un casquete base + mechones 3D procedurales ligeros vinculados directamente al hueso de la cabeza (`head`).
4. **Fusión cuerpo + rostro**: se combina con un cuerpo esculpido paramétricamente en **MPFB 2** o convertido con **AI Character Wrap** (Meshy/Tripo) y se viste con **AI Wearable Outfit System**.

### Verificaciones obligatorias al llevar *AI Headshot CPU* a Unity 6

- **Huesos faciales en `Humanoid`**: en Unity (`Rig → Configure... → Head`), verifica que `LeftEye`, `RightEye` y `Jaw` queden asignados en verde.
- **Evitar doble transformación facial**: si usas *BlendShapes* (`Visemes 01/02` / `Faceunits 01`) para abrir la boca o parpadear, no animes simultáneamente el hueso `Jaw` o los huesos de párpados en la misma expresión (elige **huesos O blendshapes** por canal).
- **Cabello 3D procedural**:
  - Confirma que casquete y mechones estén vinculados 100% al hueso `head` (peso `1.0`) o como hijo del hueso `Head`, sin arrastrar vértices hacia `neck`/`spine`.
  - Mantén un presupuesto ligero y aplica `URP/Lit` con `Alpha Clipping = ON` (`Render Face: Both`) o `HDRP/Hair`.
- **Textura facial proyectada**: verifica que la imagen generada esté guardada en disco (`Textures/*.png`) antes de exportar el FBX.
- **Privacidad y consentimiento**: si el usuario aporta una foto de una persona real para un juego comercial o público, incluye un recordatorio breve de contar con consentimiento/derechos de imagen.

---

## 8. Fallback si Blender MCP no está conectado

Si la sesión no tiene un servidor MCP de Blender activo:
1. No te detengas ni pidas una lista larga de parámetros.
2. Entrega (si tienes generación de imágenes) las referencias ya guardadas en `ArtSource/References/` o los prompts exactos para generarlas.
3. Entrega el script Python (`bpy`) seguro y auto-detectable de [mpfb2-unity-workflow.md](mpfb2-unity-workflow.md) (`list_mpfb_operators`, `prepare_reference_images_for_mpfb2`, `discover_mpfb2_anatomy_controls`, `apply_anatomy_profile`, `export_selected_mpfb2_fbx`).
4. Entrega en paralelo los pasos cortos de UI en Blender (`AI Headshot CPU` / `AI 3D Generator` → `AI Character Wrap` → ajuste anatómico/facial → `AI Wearable Outfit` → `Export Copy`) y la configuración `Humanoid` / URP / HDRP para Unity 6.
