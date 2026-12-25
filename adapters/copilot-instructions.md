# GitHub Copilot — Instrucciones de Unity (`Unity Gamedev` `v2.2.0`)

Sigue siempre las habilidades en `.github/skills/<nombre>/SKILL.md` (y `AGENTS.md` si existe en la raíz).

## Detección inicial
1. Revisa `ProjectSettings/ProjectVersion.txt` (`6000.x` vs `2022.3 LTS`) y `Packages/manifest.json`.
2. Activa la skill de género (`unity-genre-*`) y las técnicas apropiadas (30 skills):
   - **Fundación**: `unity-game-director`, `unity-project-architecture`, `unity-editor-automation`
   - **Géneros y Subgéneros**: `unity-genre-action-platformer` (Platformer/Metroidvania/Soulslike/Hack&Slash/Fighting), `unity-genre-shooters-and-arcade` (FPS/TPS/Bullet Hell/Roguelike/Survivors/Runner), `unity-genre-rpg-strategy-cards` (JRPG/SRPG/RTS/TD/Auto-Battler/Deckbuilder), `unity-genre-horror-stealth-narrative` (Horror/Stealth/Escape Room/VN), `unity-genre-survival-sim-sandbox` (Survival/Crafting/City Builder/Farming/Tycoon/Idle/Sandbox), `unity-genre-racing-puzzle-rhythm-sports` (Racing/Puzzle/Rhythm `dspTime`/Party/Space 6-DOF)
   - **Gameplay y Animación**: `unity-input-and-camera`, `unity-player-controller`, `unity-combat-and-gameplay`, `unity-ai-and-enemies`, `unity-animation-and-rigging`
   - **Pipeline 3D**: `unity-ai-3d-assets` (Tripo/Meshy/CC0), `unity-blender-modeling-prep` (`bpy`, LODs), `unity-mpfb2-characters` (humanos AAA autónomos, **MPFB 2 AI Edition**: *Wrap*, *Outfit*, *Headshot CPU*), `unity-3d-import-pipeline` (FBX/GLB/`AssetPostprocessor`)
   - **Sistemas y Red**: `unity-ui-and-hud`, `unity-inventory-and-save`, `unity-dialogue-and-quests`, `unity-multiplayer-netcode`, `unity-localization-and-accessibility`
   - **Niveles y Arte**: `unity-level-design-and-lighting`, `unity-procedural-generation`, `unity-shaders-and-vfx`, `unity-audio-and-juice`
   - **Calidad y Release**: `unity-testing-and-debugging`, `unity-performance-optimization`, `unity-build-and-release`

## Reglas clave
- Nunca edites YAML de `.unity`/`.prefab`/`.asset` a mano; usa `[MenuItem]` en `Assets/_Project/Scripts/Editor/`.
- Ante prompts mínimos pidiendo un humano AAA/realista/doble digital/ropa IA, activa **`unity-mpfb2-characters`** (MPFB 2 AI Edition) de inmediato sin preguntas innecesarias. Usa material/rig `GameEngine`, guarda texturas *baked* en PNG antes del FBX y crea `Export Copy`; respalda `.blend` antes de correr `bpy` vía MCP.
- Unity 6: `linearVelocity`, `FindFirstObjectByType<T>()`, `Awaitable`, `Unity.Cinemachine`, NGO 2.x `[Rpc(SendTo.*)]`, `AudioSettings.dspTime` en ritmo.
- Usa New Input System (`InputReaderSO`), `[SerializeField] private`, `ObjectPool<T>`, `NonAlloc` y cero allocaciones en `Update`.
