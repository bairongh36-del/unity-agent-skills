# Cline / Roo Code Rules — Unity Gamedev `v2.2.0`

Usa las habilidades instaladas en `.roo/skills/<nombre>/SKILL.md` (o `.agents/skills/`). Sigue `AGENTS.md` si está presente en la raíz del proyecto.

## Flujo obligatorio
1. Lee `ProjectSettings/ProjectVersion.txt` (`6000.x` vs `2022.3 LTS`) y `Packages/manifest.json`.
2. Carga primero la skill de género (`unity-genre-*`) si aplica y las técnicas necesarias (30 skills):
   - **Fundación**: `unity-game-director`, `unity-project-architecture`, `unity-editor-automation`
   - **Géneros y Subgéneros**: `unity-genre-action-platformer`, `unity-genre-shooters-and-arcade`, `unity-genre-rpg-strategy-cards`, `unity-genre-horror-stealth-narrative`, `unity-genre-survival-sim-sandbox`, `unity-genre-racing-puzzle-rhythm-sports`
   - **Gameplay y Animación**: `unity-input-and-camera`, `unity-player-controller`, `unity-combat-and-gameplay`, `unity-ai-and-enemies`, `unity-animation-and-rigging`
   - **Pipeline 3D**: `unity-ai-3d-assets` (Tripo/Meshy/Poly Haven), `unity-blender-modeling-prep` (`bpy`, decimate, LODs), `unity-mpfb2-characters` (humanos AAA autónomos, **MPFB 2 AI Edition**: *Wrap*, *Outfit*, *Headshot CPU*), `unity-3d-import-pipeline` (FBX/GLB, `AssetPostprocessor`)
   - **Sistemas y Red**: `unity-ui-and-hud`, `unity-inventory-and-save`, `unity-dialogue-and-quests`, `unity-multiplayer-netcode`, `unity-localization-and-accessibility`
   - **Niveles y Arte**: `unity-level-design-and-lighting`, `unity-procedural-generation`, `unity-shaders-and-vfx`, `unity-audio-and-juice`
   - **Calidad y Release**: `unity-testing-and-debugging`, `unity-performance-optimization`, `unity-build-and-release`

## Reglas permanentes
- Nunca edites `.unity` ni `.prefab` YAML manualmente: usa scripts de Editor bajo `Assets/_Project/Scripts/Editor/`.
- En Blender MCP guarda `.blend` antes de correr `bpy`. Ante prompts mínimos pidiendo un humano AAA/realista/doble digital/ropa IA, activa **`unity-mpfb2-characters`** (MPFB 2 AI Edition) de inmediato sin preguntas innecesarias; usa rig/material `GameEngine`, guarda texturas *baked* en PNG antes del FBX y usa `Export Copy`.
- Unity 6 por defecto: `linearVelocity`, `FindFirstObjectByType<T>()`, `Awaitable`, `Unity.Cinemachine`, NGO 2.x `[Rpc(SendTo.*)]`, `AudioSettings.dspTime`.
- Mantén cero allocaciones en `Update`/`FixedUpdate` y usa `[SerializeField] private` + `namespace`.
