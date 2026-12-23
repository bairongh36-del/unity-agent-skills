# AGENTS.md — Guía Universal de Unity para Agentes de IA

Este proyecto usa el paquete **`unity-agent-skills`** (estándar `agentskills.io`) para desarrollar videojuegos en **Unity 6 (`6000.x`)** con compatibilidad para **Unity 2022.3 LTS**.

## Paso 0 (siempre)

Antes de generar código o arquitectura:
1. Lee `ProjectSettings/ProjectVersion.txt` para detectar la versión exacta de Unity (`6000.x` vs `2022.3`).
2. Lee `Packages/manifest.json` para verificar paquetes instalados (`com.unity.inputsystem`, `com.unity.cinemachine`, `com.unity.render-pipelines.universal`, `com.unity.ai.navigation`, `com.unity.test-framework`).
3. Activa la skill correspondiente en `.agents/skills/` (o la ruta de skills de tu agente) **antes** de escribir código.

## Mapa de enrutamiento rápido (Prompt simple → Skill)

| Si el usuario pide... | Activa esta skill |
| --- | --- |
| "Crea un juego completo / prototipo / vertical slice de..." | `unity-game-director` |
| Arquitectura, carpetas `Assets/_Project/`, `.asmdef`, eventos SO, `Awaitable` | `unity-project-architecture` |
| Crear escenas, prefabs, layers/tags, ScriptableObjects desde el Editor | `unity-editor-automation` |
| Controles, New Input System, cámara 2D/3D, Cinemachine, screen shake | `unity-input-and-camera` |
| Movimiento del jugador (platformer 2D, top-down, TPS 3D, FPS) | `unity-player-controller` |
| Salud, daño, hitboxes, combos, proyectiles, pooling, interacciones | `unity-combat-and-gameplay` |
| Enemigos, IA, FSM, NavMesh, patrulla, persecución, oleadas | `unity-ai-and-enemies` |
| Menús, HUD, pausa, UI Toolkit, uGUI/TextMeshPro, Safe Area móvil | `unity-ui-and-hud` |
| Inventario, ítems, guardado/carga JSON atómico, persistencia | `unity-inventory-and-save` |
| Shaders URP, Shader Graph, Render Graph, VFX, hit-flash, iluminación | `unity-shaders-and-vfx` |
| Audio, AudioMixer, pool de sonidos, música, hitstop, squash & stretch | `unity-audio-and-juice` |
| Tests EditMode/PlayMode, debugging, Gizmos, errores comunes | `unity-testing-and-debugging` |
| Optimización FPS, Profiler, GC Zero-Alloc, GPU Resident Drawer, Addressables | `unity-performance-optimization` |
| Builds CLI, IL2CPP, Git LFS, Android/iOS/PC/WebGL, GitHub Actions | `unity-build-and-release` |

## Reglas permanentes de Unity (no negociables)

- **NUNCA edites archivos `.unity`, `.prefab` o `.asset` YAML a mano**: genera un script de Editor en `Assets/_Project/Scripts/Editor/` con `[MenuItem("Tools/GameSetup/...")]` usando `EditorSceneManager`, `AssetDatabase`, `PrefabUtility` y `Undo`.
- **New Input System por defecto**: usa `UnityEngine.InputSystem` (`InputActionAsset` + `InputReaderSO`), no `Input.GetKey` salvo que el proyecto solo tenga el Legacy Input Manager.
- **APIs de Unity 6 vs 2022.3 LTS**:
  - En Unity 6 usa `Rigidbody.linearVelocity` / `Rigidbody2D.linearVelocity` (en 2022.3 usa `.velocity`).
  - Usa `Object.FindFirstObjectByType<T>()` (no `FindObjectOfType<T>()`).
  - Usa `Awaitable` + `destroyCancellationToken` en Unity 6 (o corrutinas/UniTask en 2022.3).
  - Usa `Unity.Cinemachine` (`CinemachineCamera`) en Cinemachine 3, o `Cinemachine` (`CinemachineVirtualCamera`) en Cinemachine 2.
- **Rendimiento desde el día 1**: cero LINQ, boxing, `GetComponent` repetido ni concatenaciones de strings dentro de `Update`/`FixedUpdate`. Usa APIs `NonAlloc` y `UnityEngine.Pool.ObjectPool<T>`.
- **Código modular**: coloca todo el código propio en `Assets/_Project/` con `namespace` claro, `[SerializeField] private` en lugar de campos públicos y Assembly Definitions (`.asmdef`) separados para `Runtime`, `Editor` y `Tests`.
- **Sincronía con el usuario**: al finalizar, indica exactamente qué archivo/menú de Editor ejecutar en Unity y qué comprobar en Play Mode.
