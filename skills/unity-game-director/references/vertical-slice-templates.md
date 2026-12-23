# Blueprints de Vertical Slice por Género (Unity 6)

Usa estas plantillas para definir rápidamente el alcance mínimo jugable cuando el usuario describe un juego con un prompt corto.

---

## 1. Platformer 2D (estilo Celeste / Hollow Knight)

- **Template recomendado**: Unity 6 **2D (Built-In / URP 2D)**.
- **Paquetes mínimos**:
  - `com.unity.inputsystem`
  - `com.unity.cinemachine`
  - `com.unity.render-pipelines.universal`
  - `com.unity.2d.tilemap.extras` (opcional para niveles en tilemap)
- **Core loop**: Correr y saltar obstáculos → recoger reliquias/monedas → evitar pinchos/enemigos → llegar a la meta o reiniciar en checkpoint.
- **Scripts mínimos del MVP**:
  1. `InputReaderSO` (`Move`, `Jump`, `Dash`, `Pause`).
  2. `MovementConfigSO` + `Platformer2DController` (coyote time, jump buffer, caída rápida).
  3. `Checkpoint` + `Hazard` + `Collectible`.
  4. `VerticalSlice2DBuilder` (genera suelo, plataformas, meta, cámara y HUD).
- **Criterio de "jugable en 10 min"**: el jugador salta entre 5 plataformas con game feel suave, muere al tocar un peligro, reaparece en < 0.5 s y completa la meta.
- **Backlog posterior**: wall jump, dash con ghost trail, parallax, enemigos patrulleros, audio FMOD/Mixer.

---

## 2. Action Roguelike Top-Down 2D (estilo Vampire Survivors / Hades ligero)

- **Template recomendado**: Unity 6 **URP 2D**.
- **Paquetes mínimos**:
  - `com.unity.inputsystem`
  - `com.unity.cinemachine`
  - `com.unity.render-pipelines.universal`
- **Core loop**: Moverse y esquivar → atacar enemigos que vienen en oleadas → recoger XP → subir de nivel y elegir 1 de 3 mejoras → sobrevivir o morir y reintentar.
- **Scripts mínimos del MVP**:
  1. `InputReaderSO` (`Move`, `Aim`, `Attack`, `Dash`).
  2. `TopDownController2D` + `HealthComponent` + `ProjectilePool`.
  3. `EnemyBrain` + `WaveSpawner` (con `WaveConfigSO`).
  4. `LevelUpPanel` (3 botones simples) + `GameStateController`.
  5. `Arena2DBuilder` (suelo, límites, player, spawner y canvas HUD).
- **Criterio de "jugable en 10 min"**: oleada de 2 tipos de enemigo, disparos con `ObjectPool`, barra de vida/XP y pantalla de Game Over con botón Retry instantáneo.
- **Backlog posterior**: generación procedural de salas, sinergias de armas, meta-progresión guardada en JSON.

---

## 3. Acción 3D en Tercera Persona (TPS / Souls-lite ligero)

- **Template recomendado**: Unity 6 **3D (URP)**.
- **Paquetes mínimos**:
  - `com.unity.inputsystem`
  - `com.unity.cinemachine`
  - `com.unity.ai.navigation`
  - `com.unity.render-pipelines.universal`
- **Core loop**: Explorar arena 3D → fijar/enfocar enemigo → esquivar y golpear con combo corto → derrotar enemigos → abrir puerta/meta.
- **Scripts mínimos del MVP**:
  1. `InputReaderSO` (`Move`, `Look`, `Attack`, `Dodge`, `Interact`).
  2. `ThirdPersonController` (`CharacterController` relativo a cámara).
  3. `HealthComponent`, `MeleeHitbox`, `EnemyBrain` con `NavMeshAgent`.
  4. `CinemachineCamera` con órbita y `CinemachineImpulseSource` para impacto.
  5. `Arena3DBuilder` (suelo bakeado con `NavMeshSurface`, obstáculos, player, 2 enemigos y luz direccional).
- **Criterio de "jugable en 10 min"**: cámara fluida, movimiento relativo a cámara, combo de 2 golpes con hitstop breve y enemigo que persigue/ataca/muere.
- **Backlog posterior**: lock-on avanzado, animaciones Animator + Blend Trees, parry, inventario de equipo.

---

## 4. Arena FPS 3D (First-Person Shooter)

- **Template recomendado**: Unity 6 **3D (URP)**.
- **Paquetes mínimos**:
  - `com.unity.inputsystem`
  - `com.unity.cinemachine`
  - `com.unity.ai.navigation`
  - `com.unity.render-pipelines.universal`
- **Core loop**: Apuntar y disparar → recargar/gestionar munición → eliminar oleada → recolectar botiquín/munición → avanzar ronda.
- **Scripts mínimos del MVP**:
  1. `InputReaderSO` (`Move`, `Look`, `Fire`, `Reload`, `Jump`, `Sprint`).
  2. `FirstPersonController` (`CharacterController` + clamp pitch vertical `[-80°, 80°]`).
  3. `WeaponController` (raycast/proyectil con `NonAlloc` o `ObjectPool`) + `IDamageable`.
  4. `EnemyBrain` con visión y ataque a distancia/cuerpo a cuerpo.
  5. `FpsHudView` (retícula, vida, munición, oleada) + `FpsArenaBuilder`.
- **Criterio de "jugable en 10 min"**: cursor bloqueado correctamente en Play Mode, disparo con retroceso/impacto visible, enemigos que bajan vida y reinicio rápido.
- **Backlog posterior**: múltiples armas, hit markers, decals, recoil pattern, sensibilidad configurable en Opciones.

---

## 5. Puzzle / Casual (Grid, Match o Física ligera)

- **Template recomendado**: Unity 6 **2D URP** o **3D URP**.
- **Paquetes mínimos**:
  - `com.unity.inputsystem`
  - `com.unity.render-pipelines.universal`
  - `com.unity.test-framework` (altamente recomendado para probar reglas puras en EditMode)
- **Core loop**: Seleccionar/mover pieza → validar regla de puzzle → actualizar tablero y puntuación → detectar victoria/sin movimientos → siguiente nivel.
- **Scripts mínimos del MVP**:
  1. `PuzzleBoardModel` (C# puro sin `MonoBehaviour`, testeable en EditMode).
  2. `PuzzleLevelSO` (datos de nivel en ScriptableObject).
  3. `PuzzleViewController` (sincroniza eventos del modelo con sprites/meshes y animaciones).
  4. `HudView` (movimientos restantes, nivel, Reset/Next).
- **Criterio de "jugable en 10 min"**: al menos 2 niveles cargables, regla validada con EditMode tests y botón Reset inmediato.

---

## 6. Tower Defense (Estrategia)

- **Template recomendado**: Unity 6 **3D URP** o **2D URP**.
- **Paquetes mínimos**:
  - `com.unity.inputsystem`
  - `com.unity.render-pipelines.universal`
  - `com.unity.ai.navigation` (si hay laberintos dinámicos; opcional si el camino es fijo por waypoints)
- **Core loop**: Construir torretas con oro → lanzar oleada → enemigos siguen ruta → torretas priorizan/disparan → ganar oro o perder vidas de la base.
- **Scripts mínimos del MVP**:
  1. `TowerDataSO`, `EnemyDataSO`, `WaveConfigSO`.
  2. `WaypointPath` + `EnemyMover` + `HealthComponent`.
  3. `TowerController` (targeting sin allocaciones + `ObjectPool` de proyectiles).
  4. `BuildGridController` + `EconomyService` + `WaveSpawner`.
- **Criterio de "jugable en 10 min"**: colocar 2 tipos de torreta, defender 3 oleadas hasta victoria/derrota y reiniciar estado limpio.

---

## Matriz rápida de decisión de alcance

| Si el usuario dice... | Recomendación |
| --- | --- |
| "haz un prototipo rápido" | Ejecuta Fases 1–3 + HUD mínimo en 1 escena única |
| "haz un juego completo listo para publicar" | Ejecuta Fases 1–5 por hitos revisables |
| "añade multijugador" | Primero valida el core loop offline; luego planifica arquitectura autoritativa por separado |
| "sin especificar 2D o 3D" | Sugiere la opción más simple según el género y deja constancia antes de generar archivos |
