---
name: unity-input-and-camera
description: >-
  Configura el New Input System de Unity con InputReaderSO desacoplado (teclado/ratón y gamepad) y cámaras Cinemachine 3 (2D Follow, 3D Orbital, Confiner, Screen Shake) con compatibilidad Cinemachine 2. Úsala cuando el usuario pida controles, mapeo de teclas, soporte gamepad, cámara suave, follow camera o screen shake (Input System, Cinemachine, camera follow, impulse).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "gameplay"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Input and Camera

Desacopla la entrada del jugador con el **New Input System** (`InputReaderSO`) y crea cámaras profesionales con **Cinemachine 3** (o Cinemachine 2 en proyectos LTS antiguos).

## Prompts simples que activan esta skill

- "Configura el New Input System con teclado y mando."
- "Crea una cámara 2D suave que siga al jugador con límites de nivel."
- "Añade una cámara en tercera persona orbital y screen shake al golpear."
- "Set up a decoupled InputReader ScriptableObject with Gameplay and UI action maps."

## Reglas de oro (Unity 6 + LTS)

1. **Verifica paquetes en `Packages/manifest.json`**:
   - Requiere `com.unity.inputsystem` (y *Active Input Handling* en `Input System Package (New)` o `Both`).
   - Verifica la versión de `com.unity.cinemachine`:
     - **Cinemachine 3.x** (Unity 6): usa `using Unity.Cinemachine;`, `CinemachineCamera`, `CinemachineOrbitalFollow`, `CinemachinePositionComposer`, `CinemachineConfiner2D`, `CinemachineImpulseSource`.
     - **Cinemachine 2.x** (2022.3 LTS): usa `using Cinemachine;`, `CinemachineVirtualCamera`, `CinemachineFramingTransposer`, `CinemachineFreeLook`.
2. **Una sola fuente de entrada**: los controladores nunca leen `Keyboard.current` o `Input.GetKey` directamente; se suscriben a eventos de un `InputReaderSO` compartido.
3. **Mapas separados**: divide acciones en `Gameplay` (`Move`, `Look`, `Jump`, `Attack`, `Dash`, `Interact`, `Pause`) y `UI` (`Navigate`, `Submit`, `Cancel`, `Point`, `Click`). Cambia entre mapas al pausar o abrir menús.
4. **Cámara en `LateUpdate` / Cinemachine**: deja que `CinemachineBrain` en la `Main Camera` controle la posición; evita mover la `Main Camera` manualmente en `Update` para prevenir *jitter*.
5. **Movimiento relativo a cámara 3D**: cachea `Camera.main.transform` una vez en `Awake`/`Start` o inyéctala con `[SerializeField]`.

### Anti-patrones prohibidos

- Mezclar `Input.GetAxis("Horizontal")` con `UnityEngine.InputSystem` en el mismo personaje.
- Dejar acciones suscritas sin llamar `Disable()` o desuscribir en `OnDisable()`.
- Editar `.inputactions` JSON complejo sin generar la clase C# o usar `InputActionAsset` correctamente.
- Hacer `Screen Shake` modificando `transform.position` del `Camera` directamente en un proyecto con Cinemachine.

## Flujo de trabajo paso a paso

### Paso 1: Crear el `InputActionAsset` (o cargarlo)

Define al menos dos *Action Maps*:
- `Gameplay`:
  - `Move` (Value / Vector2 — WASD + Arrow keys + Gamepad Left Stick)
  - `Look` (Value / Vector2 — Mouse Delta + Gamepad Right Stick)
  - `Jump` / `Attack` / `Dash` / `Interact` / `Pause` (Button)
- `UI`:
  - `Resume` / `Cancel` (Button — Esc / Gamepad Start/East)

En *Inspector* del `.inputactions`, activa **Generate C# Class** (o usa el acceso por nombre cacheado con `InputActionAsset.FindActionMap` como muestra [references/input-camera-templates.md](references/input-camera-templates.md)).

### Paso 2: Crear `InputReaderSO`

Implementa el `ScriptableObject` en `Assets/_Project/Scripts/Runtime/Input/InputReaderSO.cs`:
- Expone eventos C# (`MoveEvent`, `LookEvent`, `JumpPressed`, `JumpReleased`, `AttackPressed`, `DashPressed`, `PausePressed`).
- Expone `EnableGameplayInput()` y `EnableUIInput()`.
- Limpia y desactiva acciones en `OnDisable()` para evitar fugas entre cambios de escena.

### Paso 3: Configurar Cinemachine (2D o 3D)

Consulta las recetas en [references/input-camera-templates.md](references/input-camera-templates.md):
- **2D Platformer / Top-Down**: `CinemachineCamera` con proyección ortográfica, `CinemachinePositionComposer` (damping suave + dead zone) y `CinemachineConfiner2D` apuntando a un `PolygonCollider2D` trigger con los límites del nivel.
- **3D Third-Person**: `CinemachineCamera` + `CinemachineOrbitalFollow` + `CinemachineRotationComposer` + `CinemachineInputAxisController` (en Cinemachine 3).
- **3D FPS**: `CinemachineCamera` hija del pivot de ojos del jugador; el `FirstPersonController` rota el yaw del cuerpo y el pitch del pivot.

### Paso 4: Añadir feedback de cámara (Screen Shake)

- Agrega `CinemachineImpulseListener` a la `CinemachineCamera`.
- Agrega `CinemachineImpulseSource` a la fuente de impacto (o a un servicio global) y dispara `impulseSource.GenerateImpulse(strength)` desde eventos de combate/aterrizaje.

### Paso 5: Verificar compatibilidad multi-dispositivo

- Comprueba teclado/ratón y gamepad sin cambiar código.
- Verifica que al entrar en `Paused` no se sigan procesando `Attack` o `Jump`.

## Checklist de verificación

- [ ] Se verificó la versión de `com.unity.inputsystem` y `com.unity.cinemachine` en `manifest.json`.
- [ ] Todos los controles pasan por `InputReaderSO` (cero `Input.GetKey` disperso).
- [ ] Los mapas `Gameplay` y `UI` alternan limpiamente al pausar/reanudar.
- [ ] Todas las suscripciones de acciones se limpian en `OnDisable()`.
- [ ] La cámara usa Cinemachine sin *fighting* en `Update` ni jitter con `Rigidbody`/`Rigidbody2D`.

## Referencias

- Código completo de `InputReaderSO`, esquema de mapas y recetas Cinemachine 3/2 en [references/input-camera-templates.md](references/input-camera-templates.md).
