# GitHub Copilot — Instrucciones de Unity (`unity-agent-skills`)

Sigue siempre las habilidades en `.github/skills/<nombre>/SKILL.md` (y `AGENTS.md` si existe en la raíz).

## Detección inicial
1. Revisa `ProjectSettings/ProjectVersion.txt` (`6000.x` vs `2022.3 LTS`) y `Packages/manifest.json`.
2. Activa la skill apropiada según la tarea:
   - Juego completo / vertical slice → `unity-game-director`
   - Carpetas, `.asmdef`, eventos SO → `unity-project-architecture`
   - Escenas, prefabs, ScriptableObjects → `unity-editor-automation`
   - Input System y Cinemachine → `unity-input-and-camera`
   - Movimiento del jugador → `unity-player-controller`
   - Salud, daño, combate, pooling → `unity-combat-and-gameplay`
   - Enemigos, FSM, NavMesh → `unity-ai-and-enemies`
   - HUD, menús, UI Toolkit / uGUI → `unity-ui-and-hud`
   - Inventario y guardado JSON atómico → `unity-inventory-and-save`
   - Shaders URP, Render Graph, VFX → `unity-shaders-and-vfx`
   - AudioMixer, SFX pooling, game juice → `unity-audio-and-juice`
   - Tests EditMode/PlayMode, debug → `unity-testing-and-debugging`
   - Profiling y optimización GC/URP → `unity-performance-optimization`
   - Builds CLI, IL2CPP, Git LFS, CI/CD → `unity-build-and-release`

## Reglas clave
- Nunca edites YAML de `.unity`/`.prefab`/`.asset` a mano; usa `[MenuItem]` en `Assets/_Project/Scripts/Editor/`.
- Unity 6: `linearVelocity`, `FindFirstObjectByType<T>()`, `Awaitable`, `Unity.Cinemachine`.
- Usa New Input System (`InputReaderSO`), `[SerializeField] private`, `ObjectPool<T>`, `NonAlloc` y cero allocaciones en `Update`.
