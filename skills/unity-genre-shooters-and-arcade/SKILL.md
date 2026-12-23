---
name: unity-genre-shooters-and-arcade
description: >-
  Guía la arquitectura y mecánicas específicas de shooters y arcade en Unity 6: FPS (arena/boomer, táctico, looter, extraction), TPS (over-the-shoulder, cover), Twin-Stick/Top-Down, Bullet Hell/Shmup, Roguelike/Survivors-like (Bullet Heaven con draft 1 de 3 mejoras) y Endless Runner/Hypercasual. Úsala cuando el usuario pida cualquiera de estos géneros (FPS, TPS, shooter, bullet hell, shmup, roguelike, survivors, endless runner, arcade).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.1.0"
  category: "genres"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Genre: Shooters & Arcade

Construye **FPS, TPS, Twin-Stick, Bullet Hell, Survivors-like/Roguelike y Endless Runners** con puntería precisa, alto rendimiento Zero-GC y bucles altamente rejugables.

## Prompts simples que activan esta skill

- "Crea un Survivors-like 2D (estilo Vampire Survivors) con auto-ataque y 1 de 3 mejoras al subir de nivel."
- "Haz un Arena FPS / Boomer Shooter en Unity 6 con hitscan, recarga y armas en ScriptableObject."
- "Implementa un Shmup / Bullet Hell con patrones radiales reciclados por ObjectPool."
- "Build an extraction shooter loop or 3-lane endless runner with increasing speed."

## Subgéneros cubiertos y skills core que combina

| Subgénero | Mecánicas distintivas | Skills core a encadenar |
| --- | --- | --- |
| **FPS** (Arena/Boomer, Táctico, Looter, Extraction) | Hitscan/proyectil, recarga, recoil/spread, ADS, cursor bloqueado, loot/extracción | `unity-player-controller` + `unity-input-and-camera` + `unity-combat-and-gameplay` |
| **TPS** (Over-the-shoulder, Cover Shooter) | Offset de cámara al hombro, snap a cobertura, apuntado hacia el raycast central | `unity-input-and-camera` + `unity-animation-and-rigging` + `unity-combat-and-gameplay` |
| **Top-Down / Twin-Stick Shooter** | Movimiento independiente del apuntado (ratón o Right Stick), dash con i-frames | `unity-input-and-camera` + `unity-combat-and-gameplay` + `unity-audio-and-juice` |
| **Bullet Hell / Shmup** | Centenas de proyectiles con `ObjectPool<T>`, hitbox central del jugador más pequeña que el sprite | `unity-combat-and-gameplay` + `unity-performance-optimization` |
| **Roguelike / Survivors-like (Bullet Heaven)** | Oleadas escalables, gemas de XP, *upgrade draft* ponderado (1 de 3), meta-progresión | `unity-ai-and-enemies` + `unity-procedural-generation` + `unity-ui-and-hud` |
| **Arcade / Endless Runner / Hypercasual** | Chunks reciclados con pool, curva de dificultad por tiempo/distancia, *one-button* o carriles, récord local | `unity-performance-optimization` + `unity-ui-and-hud` + `unity-audio-and-juice` |

## Reglas de oro del género

1. **Armas basadas en datos (`WeaponDataSO`)**: cadencia, daño, cargador, recarga, dispersión y alcance viven en ScriptableObjects; un único controlador lee la configuración.
2. **FPS/TPS sin "doble retícula"**: el disparo debe nacer o converger hacia el punto real del raycast desde el centro de la cámara (`ViewportPointToRay(0.5, 0.5)`), no paralelo al cañón a corta distancia.
3. **Bullet Hell & Survivors-like = Zero-GC obligatorio**: jamás uses `Instantiate`/`Destroy` en ráfagas ni `LINQ` para filtrar objetivos; usa `ObjectPool<T>` y `OverlapCircleNonAlloc`/`OverlapSphereNonAlloc`.
4. **Justicia en Bullet Hell**: haz el `Collider` de daño del jugador ~40–60% más pequeño que su sprite visual (*grazing* cercano se siente épico).
5. **Bucle ultra-rápido en Arcade/Roguelike**: morir → ver stats en `< 0.5 s` → botón **Retry** que reinicia la partida completa en `< 1 s`.

### Anti-patrones prohibidos

- Permitir disparar sin `fireRateCooldown` o recargar mientras se sigue disparando.
- Hacer que los enemigos en Survivors-like spawneen *encima* del jugador (spawnea siempre fuera del rectángulo visible de la cámara).
- Dejar en un Endless Runner el suelo creciendo sin fin en `Z` positivo sin reciclar segmentos o aplicar *floating origin*.

## Flujo de trabajo paso a paso

1. **Elige el subgénero** y su cámara (`FPS Eye Pivot`, `TPS Shoulder Offset`, `Top-Down Ortho`).
2. **Configura `WeaponDataSO`** + `HitscanWeaponController` (FPS/TPS) o `RadialBulletPatternEmitter` (Shmup/Boss) usando [references/shooters-arcade-subgenres.md](references/shooters-arcade-subgenres.md).
3. **Si es Roguelike / Survivors-like**: añade `UpgradeDraftPool` ponderado (elige 3 mejoras únicas sin duplicar opciones) conectado a un modal de UI Toolkit/uGUI (`Time.timeScale = 0`).
4. **Si es Endless Runner**: recicla un pool de `5–8` segmentos de pista y escala velocidad gradualmente con `Mathf.Min(maxSpeed, baseSpeed + elapsed * ramp)`.
5. **Añade juice de shooter**: *hitmarker*, muzzle flash reciclado, retroceso de cámara (`CinemachineImpulseSource`) y sonido con variación de pitch (`SoundCueSO`).

## Checklist de verificación

- [ ] Las armas usan `WeaponDataSO` con cooldown, recarga y munición clara.
- [ ] Proyectiles/ráfagas y chunks de runner usan `ObjectPool<T>` o reciclado Zero-GC.
- [ ] En FPS/TPS, el disparo converge hacia el centro de la retícula.
- [ ] En Roguelike/Survivors-like, el draft de mejoras no repite la misma opción en un solo pick.
- [ ] Reiniciar partida tras Game Over limpia proyectiles, oleadas y `Time.timeScale = 1f`.

## Referencias

- Plantillas C# (`WeaponDataSO`, `HitscanWeaponController`, `RadialBulletPatternEmitter` y `UpgradeDraftPool`) en [references/shooters-arcade-subgenres.md](references/shooters-arcade-subgenres.md).
