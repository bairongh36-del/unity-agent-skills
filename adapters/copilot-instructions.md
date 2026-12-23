# GitHub Copilot — Instrucciones de Unity (`unity-agent-skills` v2.0.0)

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
   - Animación, Blend Trees, IK, Mixamo → `unity-animation-and-rigging`
   - Assets 3D IA (Tripo / Meshy / Poly Haven CC0) → `unity-ai-3d-assets`
   - Modelado/limpieza Blender `bpy`, LODs, colliders → `unity-blender-modeling-prep`
   - Humanos realistas **MPFB 2** (rig/material `GameEngine`, SSS) → `unity-mpfb2-characters`
   - Exportación/importación Blender → Unity (FBX/GLB, `AssetPostprocessor`) → `unity-3d-import-pipeline`
   - HUD, menús, UI Toolkit / uGUI → `unity-ui-and-hud`
   - Inventario y guardado JSON atómico → `unity-inventory-and-save`
   - Diálogos ramificados y misiones (`ISaveable`) → `unity-dialogue-and-quests`
   - Multijugador Netcode NGO 2.x → `unity-multiplayer-netcode`
   - Localización (i18n) y accesibilidad → `unity-localization-and-accessibility`
   - Grayboxing, iluminación APV y Post-Processing → `unity-level-design-and-lighting`
   - Generación procedural determinista (`seed`) → `unity-procedural-generation`
   - Shaders URP, Render Graph, VFX → `unity-shaders-and-vfx`
   - AudioMixer, SFX pooling, game juice → `unity-audio-and-juice`
   - Tests EditMode/PlayMode, debug → `unity-testing-and-debugging`
   - Profiling y optimización GC/URP → `unity-performance-optimization`
   - Builds CLI, IL2CPP, Git LFS, CI/CD → `unity-build-and-release`

## Reglas clave
- Nunca edites YAML de `.unity`/`.prefab`/`.asset` a mano; usa `[MenuItem]` en `Assets/_Project/Scripts/Editor/`.
- En MPFB 2 usa material/rig `GameEngine` y Export Copy; respalda `.blend` antes de correr `bpy` vía MCP.
- Unity 6: `linearVelocity`, `FindFirstObjectByType<T>()`, `Awaitable`, `Unity.Cinemachine`, NGO 2.x `[Rpc(SendTo.*)]`.
- Usa New Input System (`InputReaderSO`), `[SerializeField] private`, `ObjectPool<T>`, `NonAlloc` y cero allocaciones en `Update`.
