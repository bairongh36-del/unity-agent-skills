---
name: unity-player-controller
description: >-
  Implementa controladores de jugador responsivos con game feel indie/AAA en Unity 6: platformer 2D (coyote time, jump buffer, salto variable), top-down 2D, tercera persona 3D (CharacterController relativo a cámara) y FPS. Úsala cuando el usuario pida movimiento de personaje, salto, dash, controles 2D o 3D (player movement, platformer controller, top-down, TPS, FPS).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "gameplay"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Player Controller

Crea controladores de jugador **ajustables desde ScriptableObject**, responsivos y libres de bugs de física tanto en 2D como en 3D.

## Prompts simples que activan esta skill

- "Crea un controlador 2D de plataformas con coyote time, jump buffer y dash."
- "Haz un personaje top-down 2D fluido con dash e invulnerabilidad."
- "Implementa un controlador 3D en tercera persona relativo a la cámara."
- "Build a snappy FPS CharacterController with sprint and crouch ceiling check."

## Reglas de oro (Unity 6 + LTS)

1. **Parámetros en `ScriptableObject`**: velocidad, aceleración, fricción, altura de salto, coyote time y dash viven en `MovementConfigSO` para poder ajustarlos en vivo durante Play Mode.
2. **Física 2D en `FixedUpdate`**:
   - Unity 6 (`6000.x`): usa **`rb.linearVelocity`**.
   - Unity `2022.3 LTS`: usa **`rb.velocity`**.
   - Configura `Rigidbody2D` con `Collision Detection: Continuous` e `Interpolation: Interpolate` para evitar *jitter* con la cámara.
3. **Captura inputs de pulso fuera de `FixedUpdate`**: registra `jumpBufferTimer` en el evento `JumpPressed` (o `Update`) y consúmelo en `FixedUpdate` para nunca perder pulsaciones.
4. **3D con `CharacterController`**: gestiona explícitamente gravedad, *ground check* con pequeño empuje vertical negativo (`-2f` al tocar suelo) y usa `SmoothDampAngle` para rotaciones suaves.
5. **Cero allocaciones**: usa `Physics2D.OverlapBox` / `Physics.CheckSphere` con `LayerMask` explícito en lugar de comparar tags por string.
6. **Dependencia limpia**: consume entrada a través de `InputReaderSO` (`unity-input-and-camera`).

### Anti-patrones prohibidos

- Mover un `Rigidbody`/`Rigidbody2D` asignando `transform.position += ...` en `Update`.
- Detectar el suelo únicamente con `OnCollisionEnter2D` (falla en bordes, esquinas y plataformas móviles).
- Olvidar multiplicar movimiento por `Time.deltaTime` en `CharacterController.Move`.
- Permitir rotación vertical sin clamp en FPS (provoca volteretas de cámara).

## Flujo de trabajo paso a paso

### Paso 1: Elegir la arquitectura de movimiento

| Género | Componente físico | Features clave de Game Feel |
| --- | --- | --- |
| **Platformer 2D** | `Rigidbody2D` (`Dynamic`, rotación Z congelada) | Aceleración/desaceleración, **coyote time**, **jump buffer**, **salto variable**, gravedad extra en caída |
| **Top-Down 2D** | `Rigidbody2D` (`gravityScale = 0`) | Aceleración vectorial suave, normalización diagonal, dash con cooldown |
| **Third-Person 3D** | `CharacterController` | Movimiento relativo a cámara, rotación `SmoothDampAngle`, coyote ligero, gravedad |
| **First-Person 3D** | `CharacterController` + pivot de ojos | Yaw en cuerpo, pitch clamped `[-80°, 80°]`, sprint y crouch con `Physics.SphereCast` de techo |

### Paso 2: Crear `MovementConfigSO`

Usa el `ScriptableObject` y la tabla de valores iniciales probados en [references/controller-recipes.md](references/controller-recipes.md).

### Paso 3: Implementar el controlador

- **2D**: combina `groundCheckPoint`, `groundCheckSize` y `groundLayer` con `OnDrawGizmosSelected()` para visualizar el área de detección en la ventana Scene.
- **3D**: inyecta `cameraTransform` (fallback a `Camera.main.transform` en `Start`, nunca en `Update`).
- Emite eventos ligeros (`Jumped`, `Landed`, `Dashed`) para que Animator, Audio y VFX reaccionen sin acoplarse al controlador.

### Paso 4: Ajustar el "feel" en Play Mode

Aplica estas mejoras mínimas que transforman la sensación del juego:
- **Coyote time**: `0.10 – 0.14 s` (permite saltar justo después de abandonar un borde).
- **Jump buffer**: `0.10 – 0.14 s` (permite pulsar salto justo antes de tocar suelo).
- **Fall gravity multiplier**: `1.6x – 2.2x` al descender para saltos menos "flotantes".
- **Variable jump cut**: al soltar el botón subiendo, multiplicar `linearVelocity.y` por `0.5f`.

### Paso 5: Validar en Editor

- Revisa que la capa `Ground` esté asignada en `groundLayer` y que el jugador **no** incluya su propia capa en `groundLayer`.
- Prueba bordes de plataformas, mantener/soltar salto, movimiento diagonal (no más rápido que recto) y reinicio rápido.

## Checklist de verificación

- [ ] Los parámetros de movimiento residen en `MovementConfigSO`.
- [ ] El controlador usa `InputReaderSO` y se desuscribe en `OnDisable()`.
- [ ] En 2D se usa `linearVelocity` (Unity 6) o nota explícita para `velocity` (2022.3 LTS).
- [ ] Incluye `OnDrawGizmosSelected` para inspeccionar el `groundCheck`.
- [ ] Expone eventos (`Jumped`, `Landed`, `Dashed`) en lugar de llamar directamente a Audio/VFX.

## Referencias

- Código C# completo de `MovementConfigSO`, `Platformer2DController`, `ThirdPersonController` y tabla de valores en [references/controller-recipes.md](references/controller-recipes.md).
