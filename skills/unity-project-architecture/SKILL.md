---
name: unity-project-architecture
description: >-
  Diseña la arquitectura limpia y escalable de un proyecto Unity con carpetas Assets/_Project/, Assembly Definitions (.asmdef), ScriptableObject Event Channels, Awaitable en Unity 6 y separación Runtime/Editor/Tests. Úsala cuando el usuario pida estructurar un proyecto, organizar scripts, crear arquitectura C#, eventos desacoplados o evitar singletons (project structure, asmdef, ScriptableObject events, clean architecture).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "foundation"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Project Architecture

Establece una arquitectura modular, rápida de compilar y fácil de testear desde el primer día en Unity 6 (`6000.x`) y `2022.3 LTS`.

## Prompts simples que activan esta skill

- "Organiza la arquitectura y carpetas de este proyecto Unity."
- "Crea un sistema de eventos con ScriptableObjects para desacoplar la UI."
- "Configura Assembly Definitions (.asmdef) para Runtime, Editor y Tests."
- "Refactoriza este manager singleton gigante en módulos limpios."

## Reglas de oro (Unity 6 + LTS)

1. **Aísla todo tu juego en `Assets/_Project/`**: nunca mezcles código propio con assets de terceros importados de la Asset Store.
2. **Una sola dirección de dependencias**:
   - `Core` (utilidades, eventos SO, interfaces, variables SO) no depende de nada.
   - `Gameplay` / `UI` dependen de `Core`, **no** entre sí directamente (se comunican por eventos o interfaces).
   - `Editor` depende de `Runtime`, nunca al revés.
3. **Assembly Definitions obligatorios en proyectos medianos/grandes**: aceleran la recompilación y evitan referencias accidentales a `UnityEditor` en builds.
4. **Encapsulación estricta en C#**:
   - Usa `namespace Game.<Modulo>` (ej. `Game.Core`, `Game.Player`, `Game.UI`).
   - Usa `[SerializeField] private` en lugar de campos `public` expuestos.
   - Expón estado de solo lectura mediante propiedades (`public float Current => current;`).
5. **Async moderno**:
   - En Unity 6 usa `Awaitable` (`async Awaitable RunAsync(CancellationToken ct)`) pasando `destroyCancellationToken` y manejando `OperationCanceledException`.
   - En Unity `2022.3 LTS` usa corrutinas o `UniTask` si está instalado.
6. **Datos fuera del código**: parámetros de diseño (velocidad, vida, daño, oleadas) viven en `ScriptableObject`, nunca en constantes mágicas repartidas por 10 scripts.

### Anti-patrones prohibidos

- `GameObject.Find()`, `FindObjectOfType<T>()` o `Camera.main` en `Update()`. (En Unity 6 usa `FindFirstObjectByType<T>()` solo en inicialización/Editor.)
- *God Singletons* que conocen jugador, UI, audio, guardado y enemigos a la vez.
- Llamar a `UnityEditor.*` fuera de una carpeta `Editor/` o sin `#if UNITY_EDITOR`.
- Herencia profunda de `MonoBehaviour` cuando la composición por componentes o clases C# puras es más limpia.

## Flujo de trabajo paso a paso

### Paso 1: Crear la estructura estándar de carpetas

```text
Assets/
└── _Project/
    ├── Art/
    │   ├── Materials/
    │   ├── Models/
    │   ├── Sprites/
    │   └── Shaders/
    ├── Audio/
    │   ├── Mixers/
    │   ├── Music/
    │   └── SFX/
    ├── Prefabs/
    ├── Scenes/
    ├── ScriptableObjects/
    │   ├── Config/
    │   └── Events/
    ├── Scripts/
    │   ├── Runtime/
    │   │   ├── Core/
    │   │   ├── Gameplay/
    │   │   └── UI/
    │   ├── Editor/
    │   └── Tests/
    │       ├── EditMode/
    │       └── PlayMode/
    └── UI/
        ├── Layouts/
        └── Styles/
```

### Paso 2: Configurar los Assembly Definitions (`.asmdef`)

Usa las plantillas JSON en [references/csharp-architecture-patterns.md](references/csharp-architecture-patterns.md):

- `Game.Runtime.asmdef` en `Scripts/Runtime/` (referencias explícitas a `Unity.InputSystem`, `Unity.Cinemachine`, `Unity.TextMeshPro`, etc. según existan en `Packages/manifest.json`).
- `Game.Editor.asmdef` en `Scripts/Editor/` con `includePlatforms: ["Editor"]` y referencia a `Game.Runtime`.
- `Game.Tests.EditMode.asmdef` y `Game.Tests.PlayMode.asmdef` bajo `Scripts/Tests/` (solo si `com.unity.test-framework` está instalado).

> Nota: Si un proyecto es muy pequeño (< 10 scripts), puedes empezar con un único `Game.Runtime.asmdef` + `Game.Editor.asmdef` y dividir `Core` / `UI` al crecer.

### Paso 3: Implementar el canal de comunicación (`Core`)

Crea según necesite el proyecto:

- `VoidEventChannelSO` para notificaciones sin datos (pausa, muerte del jugador, nivel completado).
- `EventChannelSO<T>` (con subclase concreta `[CreateAssetMenu]` como `IntEventChannelSO`, `FloatEventChannelSO`) para datos reactivos (vida, puntuación, oleada).
- `FloatVariableSO` opcional para compartir valores persistentes entre sistemas sin referencias cruzadas en escena.
- `GameStateController` con estados explícitos (`MainMenu`, `Playing`, `Paused`, `Victory`, `GameOver`) y control seguro de `Time.timeScale` y `Cursor.lockState`.

### Paso 4: Separar lógica pura de `MonoBehaviour`

- Mantén reglas matemáticas, economía, inventario, FSM y puntuación en clases C# puras (`sealed class` sin heredar de `MonoBehaviour`) para poder probarlas en milisegundos con EditMode tests.
- Deja en `MonoBehaviour` únicamente el enlace con el motor (física, transforms, eventos de entrada, Audio, Animator).

### Paso 5: Verificar suscripciones y ciclo de vida

- Suscribe eventos en `OnEnable()` y desuscribe siempre en `OnDisable()`.
- Cancela `CancellationTokenSource` o usa `destroyCancellationToken` en operaciones `Awaitable`.
- Asegúrate de que las variables ScriptableObject reinician su valor temporal al iniciar una partida nueva (`Domain Reload` desactivado en Enter Play Mode Settings).

## Checklist de verificación

- [ ] Todo archivo nuevo reside dentro de `Assets/_Project/`.
- [ ] Todos los scripts declaran un `namespace` consistente (`Game.*`).
- [ ] Ningún script en `Scripts/Runtime/` importa `UnityEditor`.
- [ ] Las referencias en `.asmdef` coinciden con los paquetes instalados en `Packages/manifest.json`.
- [ ] Toda suscripción en `OnEnable` tiene su desuscripción simétrica en `OnDisable`.
- [ ] El estado temporal se reinicia limpiamente con *Enter Play Mode Options* (sin Domain Reload).

## Referencias

- Implementaciones C# de `VoidEventChannelSO`, `EventChannelSO<T>`, `FloatVariableSO`, `GameStateController` y JSON `.asmdef` en [references/csharp-architecture-patterns.md](references/csharp-architecture-patterns.md).
