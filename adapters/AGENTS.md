# AGENTS.md — Guía Universal de Unity + Géneros + Pipeline 3D para Agentes de IA

Este proyecto usa **Unity Gamedev (`unity-agent-skills`) `v2.2.0`** (estándar `agentskills.io`) para desarrollar videojuegos en **Unity 6 (`6000.x`)** con compatibilidad para **Unity 2022.3 LTS**, cubriendo **45+ géneros/subgéneros**, **Tripo/Meshy**, **Blender MCP** y humanos AAA con **MPFB 2 AI Edition**.

## Paso 0 (siempre)

Antes de generar código o arquitectura:
1. Lee `ProjectSettings/ProjectVersion.txt` para detectar la versión exacta de Unity (`6000.x` vs `2022.3`).
2. Lee `Packages/manifest.json` para verificar paquetes instalados (`URP`/`HDRP`, `inputsystem`, `cinemachine`, `gltfast`, `ai.navigation`, `animation.rigging`, `probuilder`, `netcode.gameobjects`, `localization`, `test-framework`).
3. Si el usuario pide un género o subgénero concreto, activa **primero** su skill `unity-genre-*` (y `unity-game-director` si pide el juego completo) antes de escribir código.

## Mapa de enrutamiento rápido (30 skills)

| Si el usuario pide... | Activa esta skill |
| --- | --- |
| "Crea un juego completo / prototipo / vertical slice de..." | `unity-game-director` |
| Platformer 2D/3D, Metroidvania, Soulslike, Hack & Slash, Beat 'em Up, Fighting | `unity-genre-action-platformer` |
| FPS, TPS, Twin-Stick, Bullet Hell/Shmup, Roguelike/Survivors-like, Endless Runner | `unity-genre-shooters-and-arcade` |
| JRPG/turnos, Tactical RPG/SRPG, RTS, Tower Defense, Auto-Battler, Deckbuilder | `unity-genre-rpg-strategy-cards` |
| Survival Horror, FPS Horror, Stealth, Escape Room, Walking Sim, Visual Novel | `unity-genre-horror-stealth-narrative` |
| Survival & Crafting, Base/City Builder, Farming/Cozy Sim, Tycoon/Idle, Open World | `unity-genre-survival-sim-sandbox` |
| Racing/Drift, Puzzle (Sokoban/Match-3), Rhythm (`dspTime`), Sports/Party, Flight 6-DOF | `unity-genre-racing-puzzle-rhythm-sports` |
| Arquitectura, carpetas `Assets/_Project/`, `.asmdef`, eventos SO, `Awaitable` | `unity-project-architecture` |
| Crear escenas, prefabs, layers/tags, ScriptableObjects desde el Editor | `unity-editor-automation` |
| Controles, New Input System, cámara 2D/3D, Cinemachine, screen shake | `unity-input-and-camera` |
| Movimiento del jugador (platformer 2D, top-down, TPS 3D, FPS) | `unity-player-controller` |
| Salud, daño, hitboxes, combos, proyectiles, pooling, interacciones | `unity-combat-and-gameplay` |
| Enemigos, IA, FSM, NavMesh, patrulla, persecución, oleadas | `unity-ai-and-enemies` |
| Animator, Blend Trees, AvatarMask, IK / Animation Rigging, Mixamo, ropa modular | `unity-animation-and-rigging` |
| Generar props/criaturas 3D con **Tripo / Meshy / Poly Haven CC0** (MCP) | `unity-ai-3d-assets` |
| Modelar kits modulares o limpiar mallas IA en **Blender** (`bpy`, decimate, LOD0/1/2) | `unity-blender-modeling-prep` |
| **"Crea un humano para un juego AAA"** / realista / doble digital desde foto / *AI Character Wrap* / *AI Wearable Outfit* (**MPFB 2 AI Edition**) | `unity-mpfb2-characters` |
| Exportar/importar **Blender → Unity** (FBX vs GLB/`glTFast`, Roughness→Smoothness, Postprocessor) | `unity-3d-import-pipeline` |
| Menús, HUD, pausa, UI Toolkit, uGUI/TextMeshPro, Safe Area móvil | `unity-ui-and-hud` |
| Inventario, ítems, guardado/carga JSON atómico, persistencia | `unity-inventory-and-save` |
| Diálogos ramificados, NPCs, misiones (`QuestTracker`, `ISaveable`) | `unity-dialogue-and-quests` |
| Multijugador **Netcode for GameObjects 2.x** (`NetworkVariable`, `[Rpc(SendTo.*)]`) | `unity-multiplayer-netcode` |
| Multi-idioma (`com.unity.localization`), subtítulos, accesibilidad, key rebinding | `unity-localization-and-accessibility` |
| Grayboxing (ProBuilder / Tilemaps 2D), iluminación **APV**, niebla, ACES Bloom | `unity-level-design-and-lighting` |
| Generación procedural por semilla (`seed`), dungeons BSP, ruido Perlin | `unity-procedural-generation` |
| Shaders URP, Shader Graph, Render Graph, VFX, hit-flash, dissolve | `unity-shaders-and-vfx` |
| Audio, AudioMixer, pool de sonidos, música, hitstop, squash & stretch | `unity-audio-and-juice` |
| Tests EditMode/PlayMode, debugging, Gizmos, errores comunes | `unity-testing-and-debugging` |
| Optimización FPS, Profiler, GC Zero-Alloc, GPU Resident Drawer, Addressables | `unity-performance-optimization` |
| Builds CLI, IL2CPP, Git LFS, Android/iOS/PC/WebGL, GitHub Actions | `unity-build-and-release` |

## Reglas permanentes de Unity y Pipeline 3D (no negociables)

- **NUNCA edites archivos `.unity`, `.prefab` o `.asset` YAML a mano**: genera un script de Editor en `Assets/_Project/Scripts/Editor/` con `[MenuItem("Tools/GameSetup/...")]`.
- **Pipeline 3D y Humanos AAA autónomos**: guarda siempre copia `.blend` antes de ejecutar scripts `bpy` vía Blender MCP. Ante cualquier prompt mínimo pidiendo un **humano AAA, realista, doble digital desde foto, *Character Wrap* o ropa IA**, activa **`unity-mpfb2-characters` (MPFB 2 AI Edition)** de inmediato con defaults AAA sin frenar con preguntas técnicas. Usa material **`GameEngine`** (guardando SIEMPRE en PNG las texturas *baked* antes del FBX), rig **`GameEngine` / `Mixamo` Unity** y **`Export Copy`**.
- **New Input System por defecto**: usa `UnityEngine.InputSystem` (`InputReaderSO`), no `Input.GetKey`.
- **APIs de Unity 6 vs 2022.3 LTS**: `linearVelocity` (no `.velocity`), `FindFirstObjectByType<T>()`, `Awaitable` + `destroyCancellationToken`, `Unity.Cinemachine`, **NGO 2.x** `[Rpc(SendTo.*)]` y `AudioSettings.dspTime` para ritmo.
- **Rendimiento desde el día 1**: cero LINQ, boxing, `GetComponent` repetido ni concatenaciones de strings dentro de `Update`/`FixedUpdate`. Usa `NonAlloc`, `Animator.StringToHash`, `Shader.PropertyToID` y `ObjectPool<T>`.
- **Código modular**: coloca todo el código propio en `Assets/_Project/` con `namespace` claro, `[SerializeField] private` y Assembly Definitions (`.asmdef`).
