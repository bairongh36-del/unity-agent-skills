# MPFB 2 AI Edition — Pipeline Completo hacia Unity 6

**MPFB 2 AI Edition** convierte mallas generadas por IA, esculturas externas o una sola fotografía frontal en personajes 3D riggeados con topología de producción, listos para animar en **Unity 6 (`6000.x` + `2022.3 LTS`)**.

```text
[ Prompt / Foto ] ──► [ AI 3D Generator ] ──► [ AI Character Wrap ] ──► [ AI Wearable Outfit ] ──► [ Export Copy → FBX → Unity 6 ]
                              │                                                  ▲
                              └──────────────► [ AI Headshot & Hair CPU ] ───────┘
```

---

## 1. Valores por defecto autónomos AAA (cero fricción)

Cuando el usuario pida *"crea un humano para un juego AAA"* (u otro prompt breve sin detalles técnicos), detecta primero el proyecto Unity (`ProjectSettings/ProjectVersion.txt`, `Packages/manifest.json`) y Blender MCP (`dir(bpy.ops.mpfb)`), y aplica directamente esta tabla **sin interrumpir al usuario con preguntas innecesarias**:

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

## 2. Módulo 1 — Generación 3D con IA Integrada (*AI 3D Generator*)

Crea personajes completos, prendas y accesorios sin salir de Blender:
- **Texto a 3D e Imagen a 3D**: conecta **Meshy** y **Tripo** directamente desde el panel de MPFB 2 AI Edition.
- **Flujo asíncrono sin bloqueos**: procesa y descarga modelos `.glb` en segundo plano mientras se continúa trabajando en la escena, importándolos con preparación automática de postura (**A-Pose / T-Pose**).
- **Reglas para prompts limpios**:
  - Exige siempre: *"A-pose, arms separated from torso, isolated character/garment, no pedestal, no background, even diffuse lighting, no baked shadows"*.
  - Evita capas largas pegadas a las piernas o cabello en bloque fusionado al cuello antes de pasar por *Wrap* o *Outfit*.
  - Guarda los `.glb` crudos en `ArtSource/RawAI/` (nunca sueltos en `Assets/`).

---

## 3. Módulo 2 — Conversión Instantánea de Mallas (*AI Character Wrap* / CC Wrap)

Transforma cualquier escultura externa o `.glb` de IA en un personaje articulado con topología estándar MPFB 2:
1. **Envoltorio inteligente de topología**: alinea y proyecta la malla base limpia de MPFB 2 sobre la geometría externa desordenada, preservando los *edge loops* críticos de ojos, boca y articulaciones.
2. **Auto-Rigging instantáneo**: conserva y recalcula automáticamente los *Joint Helpers* internos para ajustar el esqueleto a las nuevas proporciones sin romper los pesos de piel (*skin weights*).
3. **Transferencia de texturas de alta resolución**: hornea (*bake*) automáticamente el color difuso desde la malla original hacia el mapa UV estándar de MPFB 2.

> **Regla crítica para Unity 6 (texturas horneadas):**
> Antes de exportar el FBX desde Blender, **guarda en disco (`img.save()` / `img.filepath_raw` en PNG) o empaqueta (`img.pack()`)** toda textura generada por el *bake*. Una imagen *baked* que solo vive en la memoria RAM de Blender provoca materiales blancos o rosados al importar en Unity. El script actualizado en [`mpfb2-unity-workflow.md`](mpfb2-unity-workflow.md) valida y guarda estas imágenes automáticamente.

---

## 4. Módulo 3 — Sistema de Vestuario Adaptable (*AI Wearable Outfit System*)

Convierte ropa o armaduras estáticas importadas/generadas por IA en prendas funcionales listas para animar:
1. **Retopología limpia**: optimiza mallas trianguladas o densas antes de animar para lograr deformaciones suaves en hombros, codos y rodillas.
2. **Auto Skin Weight Transfer**: transfiere los pesos de deformación desde el cuerpo base hacia la prenda y la vincula al esqueleto activo (`Armature`).
3. **Smart Outfit Layering**: detecta automáticamente la geometría del cuerpo cubierta por la ropa y oculta la piel interior mediante máscaras inteligentes (*delete groups*), eliminando penetraciones (*clipping*) en movimiento.

### Dos estrategias de exportación a Unity 6

| Caso de uso | Cómo exportar desde Blender | Qué hacer en Unity 6 |
| --- | --- | --- |
| **Personaje con vestuario fijo** *(protagonista único, NPC)* | Aplica las máscaras de *Smart Outfit Layering* en el **`Export Copy`** y exporta Armature + cuerpo enmascarado + ropa en **un solo FBX**. | Elimina triángulos ocultos para mejor rendimiento y cero *clipping*. |
| **Ropa / Armadura intercambiable en runtime** *(RPG, Survival, personalización)* | Exporta el cuerpo base completo + `Armature` en un FBX y cada prenda en su propio FBX (vinculada al mismo `Armature`, **sin** aplicar *delete* destructivo sobre el cuerpo base). | Usa `ModularOutfitBinder` (ver `unity-animation-and-rigging`) para remapear `SkinnedMeshRenderer.bones` y `rootBone` al esqueleto activo. |

---

## 5. Módulo 4 — Headshot 3 Biométrico Optimizado para CPU (*AI Headshot CPU*)

Genera dobles digitales realistas o personajes estilizados a partir de **una sola fotografía frontal**, en segundos y **sin GPU dedicada**:
1. **Reconstrucción facial métrica real**: impulsada por **MICA (ONNX Runtime INT8)** + **FLAME** en CPU.
2. **Proyección de piel y ajuste del rig facial**: adapta el tono de piel, proyecta la textura fotográfica sobre el rostro y reajusta los huesos de **ojos, párpados y mandíbula**.
3. **Cabello 3D automático desde foto**: segmenta la silueta y el color del cabello mediante **MediaPipe** para generar un casquete base + mechones 3D procedurales ligeros vinculados al hueso de la cabeza (`head`).

### Verificaciones obligatorias al llevar *AI Headshot CPU* a Unity 6

- **Huesos faciales en `Humanoid`**: en Unity (`Rig → Configure... → Head`), verifica que `LeftEye`, `RightEye` y `Jaw` queden asignados en verde.
- **Evitar doble transformación facial**: si usas *BlendShapes* (`Visemes 01/02` / `Faceunits 01`) para abrir la boca o parpadear, no animes simultáneamente el hueso `Jaw` o los huesos de párpados en la misma expresión (elige **huesos O blendshapes** por canal).
- **Cabello 3D procedural**:
  - Confirma que casquete y mechones estén vinculados 100% al hueso `head` (peso `1.0`) o como hijo del hueso `Head`, sin arrastrar vértices hacia `neck`/`spine`.
  - Mantén un presupuesto ligero y aplica `URP/Lit` con `Alpha Clipping = ON` (`Render Face: Both`) o `HDRP/Hair`.
- **Textura facial proyectada**: verifica que la imagen generada esté guardada en disco (`Textures/*.png`) antes de exportar el FBX.
- **Privacidad y consentimiento**: si el usuario aporta una foto de una persona real para un juego comercial o público, incluye un recordatorio breve de contar con consentimiento/derechos de imagen.

---

## 6. Fallback si Blender MCP no está conectado

Si la sesión no tiene un servidor MCP de Blender activo:
1. No te detengas ni pidas una lista larga de parámetros.
2. Entrega un script Python (`bpy`) listo para ejecutar en Blender 4.2+ que detecte dinámicamente los operadores de MPFB 2 AI Edition (`dir(bpy.ops.mpfb)`), valide texturas *baked* y exporte el FBX correcto hacia `Assets/_Project/Art/Models/Characters/`.
3. Entrega en paralelo los pasos cortos de UI en Blender (`AI 3D Generator` / `AI Headshot CPU` → `AI Character Wrap` → `AI Wearable Outfit` → `Export Copy`) y el script `AssetPostprocessor` / configuración `Humanoid` para Unity 6.
