# Checklists y Ejemplos Zero-GC (Unity 6 URP)

---

## 1. Presupuestos de rendimiento por plataforma

| Plataforma | Objetivo FPS | Frame budget | GC Alloc / frame (objetivo) | Notas clave |
| --- | --- | --- | --- | --- |
| **PC / Consolas** | 60 / 120 | 16.6 ms / 8.3 ms | `0 B` en gameplay estable | Forward+, GPU Resident Drawer, BC7 |
| **Móvil (gama media)** | 60 / 30 | 16.6 ms / 33.3 ms | `0 B` (crítico) | ASTC 6x6/8x8, sombras limitadas, evitar overdraw |
| **WebGL / WebGPU** | 60 | 16.6 ms | `0 B` | Brotli, texture crunch/compressed, pocos shaders variants |

---

## 2. Patrones C#: Antes vs Después

### A. Búsqueda de enemigos cercanos (LINQ vs `NonAlloc`)

```csharp
// ANTES: Genera múltiples allocaciones de memoria y GC spikes cada frame.
// Collider[] hits = Physics.OverlapSphere(transform.position, radius, enemyMask);
// Collider nearest = hits.OrderBy(h => Vector3.Distance(transform.position, h.transform.position)).FirstOrDefault();

// DESPUÉS: 0 B de GC por frame y sin raíces cuadradas.
private readonly Collider[] hitBuffer = new Collider[32];

private Transform FindNearestEnemy(Vector3 origin, float radius, LayerMask enemyMask)
{
    int count = Physics.OverlapSphereNonAlloc(origin, radius, hitBuffer, enemyMask);
    Transform best = null;
    float bestSqrDist = float.MaxValue;

    for (int i = 0; i < count; i++)
    {
        Transform t = hitBuffer[i].transform;
        float sqr = (t.position - origin).sqrMagnitude;
        if (sqr < bestSqrDist)
        {
            bestSqrDist = sqr;
            best = t;
        }
    }

    return best;
}
```

### B. Animator y Shader IDs

```csharp
// ANTES: Hashing de strings repetido cada frame.
// animator.SetFloat("Speed", speed);
// renderer.material.SetFloat("_Flash", value);

// DESPUÉS: Enteros cacheados una sola vez.
private static readonly int SpeedHash = Animator.StringToHash("Speed");
private static readonly int FlashId = Shader.PropertyToID("_FlashAmount");
```

### C. Actualización de textos HUD

```csharp
// ANTES: Crea string nuevo en heap cada frame.
// void Update() => scoreText.text = "Score: " + score;

// DESPUÉS: Solo actualiza al cambiar el valor y sin allocaciones con TMP.
public void OnScoreChanged(int newScore)
{
    scoreText.SetText("Score: {0}", newScore);
}
```

### D. Corrutinas sin `new WaitForSeconds` en bucle

```csharp
// ANTES: Reserva un objeto en heap en cada iteración.
// while (true) { DoTick(); yield return new WaitForSeconds(0.25f); }

// DESPUÉS: Reutiliza la instancia cacheada (o usa Awaitable en Unity 6).
private static readonly WaitForSeconds TickWait = new(0.25f);
```

---

## 3. Checklist rápido de auditoría URP (Unity 6)

- [ ] **SRP Batcher**: activado en el URP Asset y verificado en shaders custom.
- [ ] **Rendering Path**: **Forward+** cuando hay varias luces en tiempo real (requerido para GPU Resident Drawer en URP).
- [ ] **GPU Resident Drawer & GPU Occlusion Culling**: activados y verificados en target hardware.
- [ ] **Batching 2D**: sprites agrupados en **Sprite Atlas** con el mismo material/shader.
- [ ] **Sombras**: distancia y resolución ajustadas a la cámara; desactivadas en props pequeños o decorativos.
- [ ] **Physics**: desactiva pares innecesarios en *Project Settings → Physics / Physics 2D Layer Collision Matrix*.
- [ ] **Texturas**: `Mip Maps` activados en 3D (desactivados en sprites UI), `Read/Write` desactivado.
- [ ] **Audio**: clips largos de música en `Streaming` (`Vorbis`), SFX cortos en `Decompress On Load` (`ADPCM`).
- [ ] **UI**: HUD dinámico en su propio `Canvas` hijo; `Raycast Target` apagado en labels e imágenes decorativas.
- [ ] **Burst / Jobs**: úsalos solo cuando tengas miles de entidades/cálculos matemáticos paralelizables por frame.
