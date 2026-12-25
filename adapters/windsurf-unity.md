# Windsurf Rules — Unity Gamedev `v2.2.0`

Sigue `AGENTS.md` (si existe) y consulta la skill adecuada en `.windsurf/skills/<nombre>/SKILL.md` antes de escribir código Unity o scripts de Blender `bpy`.

## Flujo obligatorio
1. Revisa `ProjectSettings/ProjectVersion.txt` (`6000.x` vs `2022.3 LTS`) y `Packages/manifest.json`.
2. Enruta según la tarea (30 skills):
   - **Fundación**: `unity-game-director`, `unity-project-architecture`, `unity-editor-automation`
   - **Géneros y Subgéneros**: `unity-genre-action-platformer`, `unity-genre-shooters-and-arcade`, `unity-genre-rpg-strategy-cards`, `unity-genre-horror-stealth-narrative`, `unity-genre-survival-sim-sandbox`, `unity-genre-racing-puzzle-rhythm-sports`
   - **Gameplay y Animación**: `unity-input-and-camera`, `unity-player-controller`, `unity-combat-and-gameplay`, `unity-ai-and-enemies`, `unity-animation-and-rigging`
   - **Pipeline 3D**: `unity-ai-3d-assets` (Tripo/Meshy/CC0), `unity-blender-modeling-prep` (limpieza `bpy`/LODs), `unity-mpfb2-characters` (humanos AAA autónomos, **MPFB 2 AI Edition**: *Wrap*, *Outfit*, *Headshot CPU*), `unity-3d-import-pipeline` (FBX/GLB/`AssetPostprocessor`)
   - **Sistemas y Red**: `unity-ui-and-hud`, `unity-inventory-and-save`, `unity-dialogue-and-quests`, `unity-multiplayer-netcode`, `unity-localization-and-accessibility`
   - **Niveles y Arte**: `unity-level-design-and-lighting`, `unity-procedural-generation`, `unity-shaders-and-vfx`, `unity-audio-and-juice`
   - **Calidad y Release**: `unity-testing-and-debugging`, `unity-performance-optimization`, `unity-build-and-release`

## Reglas permanentes
- Prohibido editar `.unity`, `.prefab` o `.asset` YAML a mano; genera scripts `[MenuItem]` en `Assets/_Project/Scripts/Editor/`.
- En Blender MCP guarda `.blend` antes de correr `bpy`. Ante prompts mínimos pidiendo un humano AAA/realista/doble digital/ropa IA, activa **`unity-mpfb2-characters`** (MPFB 2 AI Edition) de inmediato sin preguntas innecesarias; usa rig/material `GameEngine`, guarda texturas *baked* en PNG antes del FBX y usa `Export Copy`.
- Unity 6 por defecto (`linearVelocity`, `FindFirstObjectByType<T>()`, `Awaitable`, `Unity.Cinemachine`, NGO 2.x `[Rpc(SendTo.*)]`, `AudioSettings.dspTime`).
- Zero-GC en `Update`/`FixedUpdate` (sin LINQ, sin `GetComponent` en bucle, usa `NonAlloc` y `ObjectPool<T>`).
