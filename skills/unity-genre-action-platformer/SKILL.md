---
name: unity-genre-action-platformer
description: >-
  Guía la arquitectura y mecánicas específicas de juegos de acción y plataformas en Unity 6: Platformer 2D/2.5D/3D (precision estilo Celeste, collectathon), Metroidvania (ability gates, mapa), Soulslike (stamina, dodge roll i-frames, parry, lock-on, hogueras), Hack & Slash (combos, cancel windows), Beat 'em Up y Fighting 2D/3D (frame data). Úsala cuando el usuario pida cualquiera de estos géneros o subgéneros (platformer, metroidvania, soulslike, hack and slash, beat em up, fighting).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.1.0"
  category: "genres"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Genre: Action & Platformer

Diseña la sensación, reglas y bucle central propios de **plataformas, Metroidvania, Soulslike, Hack & Slash, Beat 'em Up y Fighting** en Unity 6 (`6000.x` + `2022.3 LTS`).

## Prompts simples que activan esta skill

- "Crea un Metroidvania 2D con salas conectadas, doble salto desbloqueable y puertas por habilidad."
- "Haz un prototipo Soulslike 3D con stamina, dodge roll con i-frames, parry y lock-on."
- "Quiero un Hack & Slash con combos cancelables y fases de jefe."
- "Build a precision 2D platformer or 2.5D beat 'em up arena lock loop."

## Subgéneros cubiertos y skills core que combina

| Subgénero | Mecánicas distintivas | Skills core a encadenar |
| --- | --- | --- |
| **Platformer 2D/2.5D/3D** (Precision, Collectathon, Cinemático) | Coyote time, jump buffer, caída rápida, wall slide/jump, coleccionables | `unity-player-controller` + `unity-input-and-camera` + `unity-audio-and-juice` |
| **Metroidvania** | Desbloqueo progresivo (`AbilityGateFlags`), mapa de salas/minimapa, backtracking, checkpoints | `unity-player-controller` + `unity-inventory-and-save` + `unity-level-design-and-lighting` |
| **Soulslike / Action RPG** | Stamina con regen retardada, dodge roll con i-frames, parry, lock-on, hogueras (respawn de enemigos) | `unity-combat-and-gameplay` + `unity-animation-and-rigging` + `unity-ai-and-enemies` |
| **Hack & Slash / Character Action** | Cadenas de combo ligero/pesado, ventanas de cancelación, hitstop, *style rank* | `unity-combat-and-gameplay` + `unity-audio-and-juice` + `unity-shaders-and-vfx` |
| **Beat 'em Up (Belt-scroller)** | Movimiento plano 2.5D (eje X/Z o Y simulado), zonas con bloqueo de cámara ("GO →"), *crowd spacing* de enemigos | `unity-ai-and-enemies` + `unity-input-and-camera` + `unity-combat-and-gameplay` |
| **Fighting 2D/3D** | *Frame data* fijo (60 Hz: Startup / Active / Recovery), hitstun/blockstun, pushbox separada de hitbox | `unity-testing-and-debugging` + `unity-combat-and-gameplay` + `unity-animation-and-rigging` |

## Reglas de oro del género

1. **Respuesta antes que realismo**: en plataformas y acción, el **game feel** (coyote time, buffer de acciones de `0.10–0.15 s`, cancelación de recuperación) vale más que simular física realista.
2. **Compromiso y telegrafía**: en **Soulslike** y **Boss fights**, todo ataque enemigo tiene `Windup` claro → `Active` corto → `Recovery` castigable. En **Hack & Slash**, permite cancelar la recuperación con *dodge/dash*.
3. **Combate por fases e interfaces**: los jefes usan una FSM (`BossPhaseDriver`) disparada por porcentaje de vida (`HealthComponent.HealthChanged`).
4. **Progreso de Metroidvania persistente**: guarda habilidades desbloqueadas como `[Flags] enum` y salas descubiertas por `roomId` estable en `ISaveable`.
5. **Fighting determinista**: evalúa *frame data* en `FixedUpdate` a `1/60 s` (`Time.fixedDeltaTime = 1f / 60f`), nunca con `Time.deltaTime` variable.

### Anti-patrones prohibidos

- Colocar daño continuo en `OnCollisionStay` sin i-frames ni *knockback* (destruye la sensación justa de un Soulslike o Platformer).
- Bloquear al jugador en un Metroidvania sin un indicador visual del tipo de habilidad que abre la puerta.
- Mezclar `pushbox` (evita solaparse) con `hurtbox` (recibe golpes) en Beat 'em Up o Fighting.

## Flujo de trabajo paso a paso

1. **Identifica el subgénero exacto** en la tabla superior y define cámara (`2D Ortho`, `2.5D`, `3D TPS Lock-On`) y duración de sesión.
2. **Define el recurso/regla central**:
   - Metroidvania → `AbilityGateFlags` (`DoubleJump`, `Dash`, `WallJump`, `Grapple`).
   - Soulslike → `StaminaSystem` (coste + delay de regeneración) + `LockOnTargetFinder`.
   - Hack & Slash / Boss → `BossPhaseDriver` + ventanas de cancelación.
3. **Implementa las plantillas de [references/action-platformer-subgenres.md](references/action-platformer-subgenres.md)** y enlázalas a `unity-player-controller` y `unity-combat-and-gameplay`.
4. **Arma el pipeline visual según estilo**: 2D Tilemap (`CompositeCollider2D`) o 3D (`unity-ai-3d-assets` + `unity-blender-modeling-prep`, y **`unity-mpfb2-characters`** si es un Soulslike realista).
5. **Añade polish y validación**: hitstop breve (`0.03–0.07 s`), screen shake, audio variado y prueba de bordes/colisiones en Play Mode.

## Checklist de verificación

- [ ] Se aplicaron las mecánicas distintivas del subgénero elegido (no un controlador genérico).
- [ ] Acciones clave usan buffer (`0.10–0.15 s`) e i-frames claros cuando aplica.
- [ ] Los jefes/enemigos tienen fase de aviso (*windup*) antes del golpe real.
- [ ] En Metroidvania/Soulslike, el progreso (habilidades o checkpoint/hoguera) es persistente y reiniciable.
- [ ] Los efectos de impacto (hitstop, shake, audio) se disparan por eventos desacoplados.

## Referencias

- Plantillas C# (`AbilityGateFlags`, `StaminaSystem`, `LockOnTargetFinder` y `BossPhaseDriver`) en [references/action-platformer-subgenres.md](references/action-platformer-subgenres.md).
