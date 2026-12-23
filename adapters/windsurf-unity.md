# Windsurf Rules — Unity Agent Skills

Sigue `AGENTS.md` (si existe) y consulta la skill adecuada en `.windsurf/skills/<nombre>/SKILL.md` antes de escribir código Unity.

## Flujo obligatorio
1. Revisa `ProjectSettings/ProjectVersion.txt` (`6000.x` vs `2022.3 LTS`) y `Packages/manifest.json`.
2. Enruta según la tarea:
   - Prototipo / juego completo: `unity-game-director`
   - Arquitectura y `.asmdef`: `unity-project-architecture`
   - Escenas y prefabs por código: `unity-editor-automation`
   - Input System y Cinemachine: `unity-input-and-camera`
   - Controladores de jugador: `unity-player-controller`
   - Combate, salud y pooling: `unity-combat-and-gameplay`
   - IA, enemigos, FSM y NavMesh: `unity-ai-and-enemies`
   - HUD, menús, UI Toolkit / uGUI: `unity-ui-and-hud`
   - Inventario y guardado seguro: `unity-inventory-and-save`
   - Shaders URP, Render Graph y VFX: `unity-shaders-and-vfx`
   - AudioMixer, SFX y game juice: `unity-audio-and-juice`
   - Tests y debugging: `unity-testing-and-debugging`
   - Optimización y profiling: `unity-performance-optimization`
   - Builds CLI y CI/CD: `unity-build-and-release`

## Reglas permanentes
- Prohibido editar `.unity`, `.prefab` o `.asset` YAML a mano; genera scripts `[MenuItem]` en `Assets/_Project/Scripts/Editor/`.
- Unity 6 por defecto (`linearVelocity`, `FindFirstObjectByType<T>()`, `Awaitable`, `Unity.Cinemachine`).
- Zero-GC en `Update`/`FixedUpdate` (sin LINQ, sin `GetComponent` en bucle, usa `NonAlloc` y `ObjectPool<T>`).
