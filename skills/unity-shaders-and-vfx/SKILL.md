---
name: unity-shaders-and-vfx
description: >-
  Crea shaders HLSL para Unity 6 URP compatibles con SRP Batcher, feedback por instancia con MaterialPropertyBlock (hit-flash, dissolve), custom render passes con Render Graph y pooling de VFX/partículas. Úsala cuando el usuario pida shaders URP, efecto dissolve, destello al recibir golpe, VFX, iluminación 2D/3D o Render Graph (URP shader, Shader Graph, hit flash, VFX, Render Graph).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "visuals-audio"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Shaders and VFX

Crea efectos visuales limpios y rápidos en **Unity 6 URP** sin romper el SRP Batcher ni duplicar materiales en memoria.

## Prompts simples que activan esta skill

- "Crea un shader URP de dissolve con borde brillante y compatible con SRP Batcher."
- "Añade un efecto de hit-flash blanco al golpear enemigos sin clonar materiales."
- "Haz un efecto de partículas reciclable con ObjectPool al impactar."
- "Migrate this custom URP ScriptableRenderPass to Unity 6 Render Graph."

## Reglas de oro (Unity 6 + LTS)

1. **Verifica el Render Pipeline primero**: revisa `Packages/manifest.json` para confirmar `com.unity.render-pipelines.universal` (URP). No escribas shaders Built-in (`CGPROGRAM` / `UnityCG.cginc`) en un proyecto URP.
2. **SRP Batcher compatible siempre**: en HLSL URP, declara **todas** las propiedades del material dentro de `CBUFFER_START(UnityPerMaterial) ... CBUFFER_END` idéntico en cada Pass (`ForwardLit`, `ShadowCaster`, `DepthOnly`).
3. **Cachea IDs de shader**: usa `private static readonly int FlashAmountId = Shader.PropertyToID("_FlashAmount");` — nunca pases strings en `Update()`.
4. **Cuidado con `renderer.material` vs `MaterialPropertyBlock`**:
   - **`renderer.material`** crea una copia del material en memoria y **rompe** el batching si se olvida destruir.
   - **`MaterialPropertyBlock`** evita fugas y copias de material para cambios dinámicos por objeto (nota: en URP, usar `MaterialPropertyBlock` excluye ese objeto específico del SRP Batcher; para cientos de instancias con un mismo parámetro usa Shader Graph/instancing o pools de materiales compartidos por estado).
5. **Unity 6 Render Graph**: todo custom `ScriptableRenderPass` en Unity 6 debe implementar `RecordRenderGraph(RenderGraph renderGraph, ContextContainer frameData)` en lugar de depender solo de `Execute` legado.
6. **Pooling de partículas/VFX**: reutiliza `ParticleSystem` de impacto con `ObjectPool<T>` y `StopAction = None` o retorno por timer/callback `OnParticleSystemStopped`.

### Anti-patrones prohibidos

- Mezclar shaders Built-in (`Standard`, `Unlit/Texture`) con URP (causa materiales magenta).
- Hacer `GetComponent<Renderer>().material.color = ...` en cada impacto (fuga de materiales en Play Mode).
- Usar `Discard`/`clip()` innecesariamente en hardware móvil cuando un shader `Transparent` o `AlphaBlend` simple cuesta menos (perfilar primero).
- Escribir passes `Execute()` obsoletos en Unity 6 sin soporte Render Graph.

## Flujo de trabajo paso a paso

### Paso 1: Elegir la herramienta visual adecuada

- **Shader Graph**: ideal cuando el artista técnico iterará visualmente (agua, toon, glow, dissolve complejo).
- **HLSL URP directo**: ideal cuando necesitas control exacto, diffs limpios en Git o revisión directa por agentes de IA (consulta [references/urp-shader-recipes.md](references/urp-shader-recipes.md)).
- **Render Graph Pass**: solo para efectos full-screen o post-procesado custom en URP Unity 6.

### Paso 2: Escribir el shader HLSL URP

1. Incluye `Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl`.
2. Añade `"RenderPipeline" = "UniversalPipeline"` en `Tags`.
3. Coloca **todas** las propiedades numéricas/color/ST de texturas dentro de `CBUFFER_START(UnityPerMaterial)`.
4. Usa `TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);` en lugar de `sampler2D`.

### Paso 3: Conectar feedback desde C# (`HitFlashFeedback`)

- Cachea `Shader.PropertyToID(...)` como `static readonly int`.
- Usa `MaterialPropertyBlock` reutilizable (campo de instancia `new MaterialPropertyBlock()`, **nunca** `new` dentro de cada golpe).
- Anima el valor con `Awaitable` (Unity 6) o corrutina limpia con `OnDisable` que restaure el flash a `0f`.

### Paso 4: Configurar VFX y Post-procesado URP

- Para **impactos/explosiones**: agrupa `ParticleSystem` en un `ObjectPool` y desactiva colisiones costosas de partículas si no aportan gameplay.
- Para **iluminación**: activa un `Global Volume` ligero (Tonemapping `ACES`, Bloom sutil `threshold >= 1.0`, `intensity <= 0.35`) y considera **Forward+** en el URP Asset para múltiples luces.

## Checklist de verificación

- [ ] El shader compila en URP sin errores ni aspecto magenta.
- [ ] Incluye `"RenderPipeline" = "UniversalPipeline"` y `CBUFFER_START(UnityPerMaterial)`.
- [ ] C# usa `Shader.PropertyToID` cacheado y no accede a `renderer.material`.
- [ ] Efectos de impacto devuelven la intensidad a `0` al desactivarse o morir.
- [ ] Custom render passes en Unity 6 implementan `RecordRenderGraph`.

## Referencias

- Shader HLSL URP `HitFlashDissolve.shader`, script `HitFlashFeedback.cs` y checklist de Render Graph en [references/urp-shader-recipes.md](references/urp-shader-recipes.md).
