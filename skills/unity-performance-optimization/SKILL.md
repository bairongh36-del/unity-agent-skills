---
name: unity-performance-optimization
description: >-
  Audita y optimiza rendimiento en Unity 6 usando Unity Profiler primero, C# Zero-GC (sin LINQ/boxing/allocaciones en Update), APIs NonAlloc, ObjectPool, URP GPU Resident Drawer, GPU Occlusion Culling, compresión de texturas ASTC/BC7 y Addressables. Úsala cuando el usuario pida optimizar FPS, arreglar lag o stutters, reducir uso de memoria o preparar móvil/WebGL (optimize, performance, FPS, GC alloc, profiler, draw calls).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "quality-release"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Performance Optimization

Optimiza con **datos reales del Profiler**, eliminando tirones de Garbage Collector (GC) y cuellos de botella de renderizado en PC, móvil y WebGL/WebGPU.

## Prompts simples que activan esta skill

- "Mi juego da tirones de FPS, revisa estos scripts y optimiza el GC."
- "Audita esta escena para correr a 60 FPS en móvil con Unity 6 URP."
- "Convierte este bucle de Update para que sea Zero-GC."
- "Guide me through GPU Resident Drawer, occlusion culling, and texture compression."

## Reglas de oro (Unity 6 + LTS)

1. **Medir ANTES de optimizar**: no adivines. Perfila un *Development Build* en el dispositivo objetivo (no solo en el Editor) usando **Unity Profiler** (CPU Timeline + GC Alloc), **Frame Debugger** y **Memory Profiler**.
2. **Ataca primero el mayor spike**: si un frame tarda `24 ms` y el presupuesto es `16.6 ms`, enfócate en el método más caro (`PlayerLoop`, `GC.Collect`, `RenderPipeline`).
3. **C# Zero-GC en hot paths (`Update` / `FixedUpdate` / `LateUpdate`)**:
   - Prohibido: `LINQ`, lambdas que capturan variables locales (*closures*), `new List<>()`, concatenación de strings (`+` o `$"..."`), `foreach` sobre interfaces (`IEnumerable<T>`).
   - Cachea siempre `Transform`, `Component`, `Shader.PropertyToID(...)`, `Animator.StringToHash(...)` y `WaitForSeconds`.
4. **Física y spawns ligeros**: usa APIs `NonAlloc`, layers específicos en raycasts/overlaps y `UnityEngine.Pool.ObjectPool<T>` para proyectiles, enemigos y partículas.
5. **Unity 6 URP wins gratuitos**:
   - Activa **SRP Batcher** y mantén materiales compatibles.
   - Evalúa **GPU Resident Drawer** + **GPU Occlusion Culling** (en URP Forward+ para geometría estática con shaders compatibles).
   - Limita luces dinámicas con sombras y usa *baked lighting* / *Light Probes* cuando el entorno no cambia.
6. **Presupuesto de memoria y assets**:
   - Texturas: `ASTC` en Android/iOS, `BC7` en PC; desactiva `Read/Write Enabled` salvo que edites píxeles por código.
   - Usa **Addressables** cuando la escena o el build superen el presupuesto RAM de móvil/Web.

### Anti-patrones prohibidos

- Micro-optimizar código que corre una vez al abrir el juego ignorando un `Instantiate` por frame.
- Usar `Deep Profile` para tomar tiempos absolutos finales (solo sirve para encontrar dónde está la función cara; mide tiempos reales sin `Deep Profile`).
- Dejar `Camera.main` o `GetComponent<T>()` dentro de un bucle de cientos de enemigos.
- Dejar `Canvas` dinámico y estático juntos (cada cambio de score reconstruye todos los vértices del HUD).

## Flujo de trabajo paso a paso

### Paso 1: Definir el presupuesto de frame

Usa la tabla en [references/optimization-checklists.md](references/optimization-checklists.md):
- **PC / Steam Deck**: `16.6 ms` (60 FPS) o `8.3 ms` (120 FPS).
- **Móvil**: `16.6 ms` (60 FPS) / `33.3 ms` (30 FPS) manteniendo estabilidad térmica.
- **WebGL / WebGPU**: prioriza tamaño de descarga inicial (Brotli + stripping) y cero stutters de compilación shader.

### Paso 2: Auditar CPU y GC Alloc en scripts

Revisa los scripts proporcionados buscando:
1. Allocations en `Update` / `FixedUpdate` / `LateUpdate`.
2. Búsquedas de escena (`Find*`, `GetComponent`, `CompareTag` masivo).
3. Física costosa (`MeshCollider` dinámico, raycasts sin `LayerMask`).
4. Eventos de UI por polling en lugar de reactivos.

### Paso 3: Auditar GPU y Renderizado (URP)

- Revisa draw calls / *SetPass calls* en **Frame Debugger**.
- Comprueba que los shaders custom sean **SRP Batcher compatible**.
- Usa LOD Groups, Occlusion Culling y **GPU Resident Drawer** (Unity 6 Forward+).
- Desactiva `Raycast Target` en elementos decorativos de uGUI y aplica **Sprite Atlas** en juegos 2D.

### Paso 4: Validar la mejora

Presenta siempre los cambios con el patrón **Antes → Después → Impacto esperado** y recuerda volver a capturar una muestra en el Profiler para confirmar que `GC Alloc` bajó a `0 B` en el hot path.

## Checklist de verificación

- [ ] Se identificó el cuello de botella real (CPU, GC, GPU o memoria) antes de refactorizar.
- [ ] Los hot paths (`Update`/`FixedUpdate`) no contienen LINQ, closures, strings ni `new` repetidos.
- [ ] IDs de Shader y Animator están cacheados como `static readonly int`.
- [ ] Proyectiles, VFX y audio frecuente usan `ObjectPool<T>`.
- [ ] Texturas y sprites usan compresión correcta (`ASTC`/`BC7`), sin `Read/Write` innecesario.

## Referencias

- Ejemplos "Antes vs Después" Zero-GC, presupuestos por plataforma y checklist URP Unity 6 en [references/optimization-checklists.md](references/optimization-checklists.md).
