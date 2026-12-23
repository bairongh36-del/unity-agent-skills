---
name: unity-level-design-and-lighting
description: >-
  Diseña niveles jugables en Unity 6 con métricas de escala real (grayboxing ProBuilder o Tilemaps 2D con CompositeCollider2D) e iluminación cinematográfica URP/HDRP (Baked vs Mixed vs Realtime, Adaptive Probe Volumes APV, Reflection Probes, niebla y Post-Processing Volume ACES). Úsala cuando el usuario pida diseño de niveles, graybox, iluminación, niebla, post-procesado o atmósfera (level design, ProBuilder, lighting, Adaptive Probe Volumes, APV, post-processing).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.0.0"
  category: "visuals-audio"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Level Design & Lighting

Construye niveles **legibles, bien proporcionados e iluminados** usando las herramientas modernas de **Unity 6** sin destruir los FPS.

## Prompts simples que activan esta skill

- "Diseña la iluminación y post-procesado atmosférico para un dungeon oscuro en URP."
- "Dame las métricas de grayboxing con ProBuilder para un shooter en tercera persona."
- "Configura Adaptive Probe Volumes (APV) y Reflection Probes en Unity 6."
- "Set up a 2D URP lighting setup with Tilemap CompositeCollider2D and subtle Bloom."

## Reglas de oro (Unity 6 + LTS)

1. **Métricas antes que decoración**: bloquea primero todo el nivel (*graybox*) con ProBuilder o cubos a escala real (`1 unidad = 1 metro`) y **prueba el recorrido con el jugador** antes de añadir props de Tripo/Meshy.
2. **Jerarquía visual clara**: guía al jugador con luz cálida/contraste hacia la meta o puerta, y mantén zonas secundarias más neutras o tenues.
3. **Iluminación moderna en Unity 6**:
   - Marca arquitectura inmóvil como `Contribute GI` / `Static`.
   - Usa **Adaptive Probe Volumes (APV)** en Unity 6 para iluminación indirecta suave en personajes/props dinámicos (en `2022.3 LTS` usa `Light Probe Groups`).
   - Un solo *Directional Light* con sombras dinámicas en exteriores; en interiores usa luces `Baked`/`Mixed` y limita sombras en tiempo real.
4. **Post-procesado equilibrado (`Global Volume`)**:
   - **`Tonemapping`**: `ACES` (da rango cinematográfico inmediato).
   - **`Bloom`**: `Threshold >= 1.0`, `Intensity = 0.15 – 0.35` (evita que todo brille como neón borroso).
   - **`Vignette`**: `0.15 – 0.25` máximo.
5. **Tilemaps 2D eficientes**: añade `TilemapCollider2D` + `Rigidbody2D (Static)` + `CompositeCollider2D` (`Used By Composite = ON`) para fusionar cientos de bloques en un solo collider continuo sin atascos en esquinas.

### Anti-patrones prohibidos

- Poner 15 `Point Lights` con `Shadow Type: Soft Shadows` en tiempo real en la misma habitación.
- Dejar `Auto Generate` de lightmaps encendido en niveles grandes mientras editas (congela el Editor).
- Saturar con `Bloom Intensity > 1.0` y `Threshold < 0.8` ocultando los materiales reales.
- Usar puertas de `1.5 m` cuando la cápsula del jugador mide `1.8 m`.

## Flujo de trabajo paso a paso

### Paso 1: Aplicar la tabla de métricas del género

Consulta la tabla en [references/lighting-level-templates.md](references/lighting-level-templates.md) (altura de jugador, puertas, coberturas, escaleras, pasillos y anchura de saltos).

### Paso 2: Elegir preset de iluminación

- **Exterior día**: Directional Light cálida (`5500–6200K`), Skybox físico, sombras moderadas, niebla exponencial sutil.
- **Interior / Dungeon**: Directional apagada o muy baja, luces clave `Mixed`/`Baked` (antorchas/ventanas), **APV** o `Light Probes`, `Reflection Probe` en salas principales.
- **2D URP**: `Global Light 2D` suave + `Point/Spot Light 2D` en jugador/faroles + `Shadow Caster 2D` en muros.

### Paso 3: Añadir Post-Processing `Global Volume`

Crea un `Volume Profile` separado en `Assets/_Project/Art/Lighting/` con `Tonemapping (ACES)`, `Bloom` sutil, `Color Adjustments` y `Vignette` suave.

### Paso 4: Validar con `LightingSetupValidator.cs`

Usa el script de Editor de [references/lighting-level-templates.md](references/lighting-level-templates.md) para detectar luces con sombras excesivas, objetos de entorno sin `Lightmap UVs` o falta de `Global Volume`.

## Checklist de verificación

- [ ] El graybox cumple las métricas en metros antes de vestir con props finales.
- [ ] En 3D existe máximo 1 luz direccional con sombras; luces secundarias son Baked/Mixed o sin sombra.
- [ ] Se consideró **Adaptive Probe Volumes (APV)** en Unity 6 (o `Light Probes` en 2022.3 LTS).
- [ ] `Global Volume` usa `ACES` y `Bloom` moderado (`Threshold >= 1.0`).
- [ ] En 2D, los Tilemaps con colisión usan `CompositeCollider2D`.

## Referencias

- Tabla de métricas de niveles 3D, presets de iluminación y script `LightingSetupValidator.cs` en [references/lighting-level-templates.md](references/lighting-level-templates.md).
