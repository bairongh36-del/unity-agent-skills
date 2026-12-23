---
name: unity-genre-racing-puzzle-rhythm-sports
description: >-
  Guía la arquitectura de juegos de carreras, puzles, ritmo, deportes y simulación espacial en Unity 6: Racing (Arcade Kart con drift/turbo, Simcade WheelCollider, checkpoints y vueltas), Puzzle (Match-3, Sokoban, Undo/Redo Command Pattern), Rhythm (reloj exacto AudioSettings.dspTime sin drift), Sports/Party Split-Screen y Flight/Space Sim 6-DOF. Úsala cuando el usuario pida carreras, coches, puzles, ritmo, deportes, party o vuelo espacial (racing, kart, drift, puzzle, match-3, sokoban, rhythm, sports, flight sim).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.1.0"
  category: "genres"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Genre: Racing, Puzzle, Rhythm & Sports

Construye **juegos de conducción, puzles con Undo/Redo, juegos musicales con sincronía perfecta, deportes/party local y simulación 6-DOF** en Unity 6 (`6000.x` + `2022.3 LTS`).

## Prompts simples que activan esta skill

- "Crea un juego de carreras arcade con drift, turbo, checkpoints y contador de vueltas."
- "Implementa un juego de ritmo sincronizado con AudioSettings.dspTime y notas Perfect/Great/Miss."
- "Haz un puzle Sokoban en grilla con sistema Undo/Redo usando el patrón Command."
- "Build a local split-screen party game or 6-DOF space flight controller."

## Subgéneros cubiertos y skills core que combina

| Subgénero | Mecánicas distintivas | Skills core a encadenar |
| --- | --- | --- |
| **Racing / Conducción** (Arcade Kart, Drift, Simcade, Time Trial) | Drift con carga de turbo, agarre lateral controlado, checkpoints ordenados, vuelta válida | `unity-input-and-camera` + `unity-audio-and-juice` + `unity-3d-import-pipeline` |
| **Puzzle** (Match-3, Sokoban/Grid, Física, Lógica) | Modelo en C# puro, validación de victoria/bloqueo, **Undo/Redo** (`Command Pattern`) | `unity-testing-and-debugging` + `unity-ui-and-hud` + `unity-editor-automation` |
| **Rhythm / Musical** | Reloj exacto **`AudioSettings.dspTime`** (cero drift!), ventanas *Perfect/Great/Good/Miss*, combos | `unity-audio-and-juice` + `unity-ui-and-hud` + `unity-performance-optimization` |
| **Sports & Party / Minigames** | Física de balón, marcador por rondas, **Split-Screen local** con `PlayerInputManager` | `unity-input-and-camera` + `unity-audio-and-juice` + `unity-multiplayer-netcode` |
| **Flight / Space Sim (6-DOF)** | `Rigidbody` sin gravedad (espacio) o sustentación simple, pitch/yaw/roll + amortiguación angular | `unity-player-controller` + `unity-input-and-camera` + `unity-shaders-and-vfx` |

## Reglas de oro del género

1. **Rhythm: NUNCA uses `Time.time` ni `Time.deltaTime` para la música**: usa exclusivamente **`AudioSettings.dspTime`**, que avanza en el hilo de hardware de audio y no se desfasa al caer FPS.
2. **Racing arcade vs simcade**:
   - **Arcade / Kart**: usa un `Rigidbody` (esfera o caja estabilizada) con fuerza frontal + cancelación de deslizamiento lateral (`linearVelocity` en Unity 6). Se siente divertido en 10 minutos.
   - **Simcade**: usa `WheelCollider` solo cuando necesites suspensión realista y transferencia de peso por rueda.
3. **Anti-atajos en carreras**: `LapCheckpointTracker` exige cruzar los checkpoints `0 → 1 → ... → N-1` en orden antes de sumar una vuelta.
4. **Puzzle con `Undo` instantáneo**: encapsula cada movimiento en `IReversibleCommand` (`Execute()` / `Undo()`) para que el jugador pueda deshacer ilimitadamente sin reiniciar el nivel entero.
5. **Sports & Party local**: usa `PlayerInputManager` (`com.unity.inputsystem`) para conectar 2–4 mandos con asignación automática de cámaras (`Split Screen`).

### Anti-patrones prohibidos

- Sincronizar notas musicales sumando `songTime += Time.deltaTime` (a los 60 segundos se desfasa 100+ ms!).
- Permitir sumar vuelta cruzando la línea de meta en reversa sin haber pasado por los checkpoints.
- No desacoplar la lógica de un Match-3 o Sokoban de sus sprites/GameObjects (dificulta detectar *softlocks* y probar reglas en EditMode).

## Flujo de trabajo paso a paso

1. **Elige el subgénero exacto** en la tabla superior.
2. **Usa la plantilla clave de [references/racing-puzzle-rhythm-subgenres.md](references/racing-puzzle-rhythm-subgenres.md)**:
   - Racing → `ArcadeVehicleController` (`linearVelocity` Unity 6) + `LapCheckpointTracker`.
   - Rhythm → `DspRhythmConductor` (`AudioSettings.dspTime`).
   - Puzzle → `UndoCommandStack`.
3. **Ajusta cámara y feedback**:
   - Racing: FOV dinámico al activar turbo (`CinemachineCamera.Lens.FieldOfView`).
   - Rhythm: *audio/visual offset* calibrable en Opciones (`unity-localization-and-accessibility`).
   - Puzzle: animación corta (`0.12 s`) con input buffering para que se sienta fluido.
4. **Prueba en EditMode**: verifica secuencia de checkpoints anti-trampa, ventanas de hit `Perfect/Great/Miss` y ciclos `Execute → Undo`.

## Checklist de verificación

- [ ] Rhythm usa `AudioSettings.dspTime` y permite ajustar `songOffsetSeconds`.
- [ ] Racing valida checkpoints en orden secuencial antes de incrementar vuelta.
- [ ] Arcade vehicle usa `linearVelocity` (Unity 6) o nota explícita `velocity` (2022.3 LTS).
- [ ] Puzzle separa modelo lógico y soporta `Undo` / `Reset` inmediato.
- [ ] Se verificaron casos límite en EditMode (reversa en meta, nota temprana/tardía, Undo vacío).

## Referencias

- Plantillas C# (`ArcadeVehicleController`, `LapCheckpointTracker`, `DspRhythmConductor` y `UndoCommandStack`) en [references/racing-puzzle-rhythm-subgenres.md](references/racing-puzzle-rhythm-subgenres.md).
