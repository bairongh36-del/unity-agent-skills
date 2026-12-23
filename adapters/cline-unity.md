# Cline / Roo Code Rules — Unity Agent Skills

Usa las habilidades instaladas en `.roo/skills/<nombre>/SKILL.md` (o `.agents/skills/`). Sigue `AGENTS.md` si está presente en la raíz del proyecto.

## Flujo obligatorio
1. Lee `ProjectSettings/ProjectVersion.txt` (`6000.x` vs `2022.3 LTS`) y `Packages/manifest.json`.
2. Carga solo la skill que corresponda antes de editar:
   - `unity-game-director` (prototipo/juego completo)
   - `unity-project-architecture` (estructura `Assets/_Project/`, `.asmdef`, eventos SO)
   - `unity-editor-automation` (escenas, prefabs y assets vía `[MenuItem]`)
   - `unity-input-and-camera` (New Input System, Cinemachine 3/2)
   - `unity-player-controller` (2D platformer, top-down, TPS, FPS)
   - `unity-combat-and-gameplay` (salud, daño, hitbox, combos, ObjectPool)
   - `unity-ai-and-enemies` (FSM modular, NavMesh, sensores, spawner)
   - `unity-ui-and-hud` (UI Toolkit, uGUI/TMP, pausa, Safe Area)
   - `unity-inventory-and-save` (ScriptableObject items, JSON atómico versionado)
   - `unity-shaders-and-vfx` (URP, SRP Batcher, Render Graph, MaterialPropertyBlock)
   - `unity-audio-and-juice` (SoundCueSO, AudioMixer dB, hitstop, squash & stretch)
   - `unity-testing-and-debugging` (EditMode/PlayMode NUnit, Gizmos)
   - `unity-performance-optimization` (Profiler, Zero-GC, GPU Resident Drawer)
   - `unity-build-and-release` (BuildPipeline CLI, IL2CPP, Git LFS, CI/CD)

## Reglas permanentes
- Nunca edites `.unity` ni `.prefab` YAML manualmente: usa scripts de Editor bajo `Assets/_Project/Scripts/Editor/`.
- Unity 6 por defecto: `linearVelocity`, `FindFirstObjectByType<T>()`, `Awaitable`, `Unity.Cinemachine`.
- Mantén cero allocaciones en `Update`/`FixedUpdate` y usa `[SerializeField] private` + `namespace`.
