# Unity Agent Skills `v2.1.0`

**Un repositorio universal de 30 habilidades listas para usar en Unity 6 (`6000.x` + `2022.3 LTS`), con cobertura de 45+ géneros y subgéneros de videojuegos ([`GENRES.md`](GENRES.md)) y pipeline 3D completo (Tripo AI, Meshy AI, Blender MCP y humanos realistas/hiperrealistas con MPFB 2).**

Basado en el estándar abierto [`agentskills.io`](https://agentskills.io/specification) y [`AGENTS.md`](https://agents.md/), diseñado con **divulgación progresiva** (solo carga el contexto que tu tarea necesita) en español o inglés.

---

## Vista previa — Gameplay 2D y 3D en Unity 6

| Gameplay 2D (Precision Platformer / Metroidvania) | Gameplay 3D (Action RPG / Soulslike realista) |
| --- | --- |
| ![Vista previa conceptual de gameplay 2D en Unity 6 URP 2D](docs/images/gameplay-2d-unity.jpg) | ![Vista previa conceptual de gameplay 3D en Unity 6 HDRP/URP](docs/images/gameplay-3d-unity.jpg) |
| Combinación: [`unity-genre-action-platformer`](skills/unity-genre-action-platformer/SKILL.md) + [`unity-player-controller`](skills/unity-player-controller/SKILL.md) + [`unity-shaders-and-vfx`](skills/unity-shaders-and-vfx/SKILL.md) | Combinación: [`unity-genre-action-platformer`](skills/unity-genre-action-platformer/SKILL.md) + [`unity-mpfb2-characters`](skills/unity-mpfb2-characters/SKILL.md) + [`unity-ai-3d-assets`](skills/unity-ai-3d-assets/SKILL.md) + [`unity-level-design-and-lighting`](skills/unity-level-design-and-lighting/SKILL.md) |

> *Nota: ambas imágenes son vistas previas conceptuales generadas por IA para ilustrar el estilo visual y el HUD minimalista objetivo de las habilidades del repositorio.*

---

## Inicio rápido en 30 segundos (con `npx`)

> Este repositorio es **privado**: `npx` reutiliza automáticamente tus credenciales de Git (`gh auth login`, Git Credential Manager o llave SSH). En **npm 12+** se requiere `--allow-git=all` para paquetes Git (en npm ≤ 11 puedes omitir esa bandera).

### Opción A — Instalador completo con `npx` (skills + reglas + plantillas MCP)

```bash
# Desde la raíz de tu proyecto Unity (30 skills + AGENTS.md/CLAUDE.md/reglas)
npx --allow-git=all github:bairongh36-del/unity-agent-skills

# Instalación completa + plantillas MCP (Blender MCP, Tripo, Meshy, Unity MCP)
npx --allow-git=all github:bairongh36-del/unity-agent-skills --target /ruta/a/tu-proyecto-unity --agent all --with-mcp-templates

# Solo los packs de Géneros y Subgéneros (45+ subgéneros)
npx --allow-git=all github:bairongh36-del/unity-agent-skills --category genres --agent claude,universal

# Solo el Pipeline 3D (Tripo/Meshy + Blender + MPFB 2 + Import FBX/GLB)
npx --allow-git=all github:bairongh36-del/unity-agent-skills --category 3d-pipeline --agent claude,universal

# Diagnosticar tu proyecto Unity y herramientas 3D (blender, uvx, node, git)
npx --allow-git=all github:bairongh36-del/unity-agent-skills doctor --target /ruta/a/tu-proyecto-unity

# Listar las 30 skills por categoría
npx --allow-git=all github:bairongh36-del/unity-agent-skills list

# Con llave SSH (recomendado si usas SSH para repositorios privados)
npx --allow-git=all git+ssh://git@github.com/bairongh36-del/unity-agent-skills.git --target /ruta/a/tu-proyecto-unity --agent all
```

### Opción B — `npx skills` (`skills.sh`, estándar abierto)

```bash
# HTTPS (usa Git credentials o gh auth login)
npx skills add bairongh36-del/unity-agent-skills --all

# SSH
npx skills add git@github.com:bairongh36-del/unity-agent-skills.git --all
```

### Opción C — Agentes web (ChatGPT, Claude.ai, Gemini Web)

Exporta un único archivo Markdown listo para pegar o subir como archivo de contexto (sin necesidad de Python):

```bash
# Solo géneros y subgéneros
npx --allow-git=all github:bairongh36-del/unity-agent-skills export --category genres --include-references --output genres-pack.md

# Solo el bloque 3D
npx --allow-git=all github:bairongh36-del/unity-agent-skills export --category 3d-pipeline --include-references --output 3d-pack.md

# Todo el repositorio (30 skills)
npx --allow-git=all github:bairongh36-del/unity-agent-skills export --all --include-references --output prompt-pack.md
```

### Opción D — Instaladores locales (offline)

```bash
# Linux / macOS / WSL / Git Bash
./scripts/install.sh --target /ruta/a/tu-proyecto-unity --agent all --with-mcp-templates

# Windows (PowerShell)
.\scripts\install.ps1 -Target "C:\Ruta\A\TuProyectoUnity" -Agent all -WithMcpTemplates
```

---

## Pipeline 3D integrado (IA + Blender MCP + MPFB 2 → Unity 6)

```mermaid
flowchart LR
    T["Tripo / Meshy / Poly Haven CC0"] --> B["Blender MCP (bpy): limpieza, escala y LOD0/1/2"]
    M["MPFB 2 (humanos realistas / hiperrealistas)"] --> B
    B --> I["unity-3d-import-pipeline (FBX/GLB + AssetPostprocessor)"]
    I --> U["Unity 6 URP/HDRP + Humanoid + Animation Rigging (IK)"]
```

- Configuraciones listas para conectar **Blender MCP**, **Tripo MCP**, **Meshy Remote MCP** y **Unity MCP** (sin claves reales): [`mcp-templates/`](mcp-templates/README.md).
- Para humanos realistas/hiperrealistas, usa **`unity-mpfb2-characters`**: material y rig **`GameEngine`** (100% Mecanim Humanoid), **Export Copy** y piel **URP Lit** o **HDRP Subsurface Scattering**.

---

## Compatibilidad universal de agentes

| Agente / IDE | Ruta de skills instalada | Archivo de reglas instalado | Flag `--agent` |
| --- | --- | --- | --- |
| **Estándar universal / Antigravity / OpenCode** | `.agents/skills/` | `AGENTS.md` | `universal` / `antigravity` / `opencode` |
| **Claude Code** | `.claude/skills/` | `CLAUDE.md` | `claude` |
| **Cursor** | `.cursor/skills/` | `.cursor/rules/unity-skills.mdc` | `cursor` |
| **OpenAI Codex CLI** | `.codex/skills/` | `AGENTS.md` | `codex` |
| **Gemini CLI** | `.gemini/skills/` | `GEMINI.md` | `gemini` |
| **GitHub Copilot / VS Code** | `.github/skills/` | `.github/copilot-instructions.md` | `copilot` |
| **Windsurf** | `.windsurf/skills/` | `.windsurf/rules/unity-skills.md` | `windsurf` |
| **Cline / Roo Code** | `.roo/skills/` | `.clinerules/unity-skills.md` | `cline` / `roo` |
| **ChatGPT / Claude.ai / Gemini Web** | Prompt Pack Markdown | Incluido en cabecera | `export` |

> **Protección no destructiva**: los instaladores **nunca** sobrescriben `AGENTS.md`, reglas ni plantillas MCP modificadas sin pasar `--force` (y cuando usas `--force`, guardan un respaldo `*.bak`).

---

## Catálogo de las 30 habilidades (7 categorías)

### 1. Arquitectura y Fundación (`foundation`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-game-director`](skills/unity-game-director/SKILL.md) | Orquesta el Vertical Slice detectando género (`Fase 0`) y pipeline 3D (`Fase 3B`) | *"Crea un juego 3D realista en tercera persona en Unity 6."* |
| [`unity-project-architecture`](skills/unity-project-architecture/SKILL.md) | Carpetas `Assets/_Project/`, `.asmdef`, eventos `ScriptableObject` y `Awaitable` | *"Organiza la arquitectura modular de este proyecto Unity."* |
| [`unity-editor-automation`](skills/unity-editor-automation/SKILL.md) | Construye escenas, prefabs, layers y assets con `[MenuItem]` sin tocar YAML | *"Arma la escena inicial jugable desde un menú Tools."* |

### 2. Géneros y Subgéneros de Juegos (`genres`) — ver mapa completo en [`GENRES.md`](GENRES.md)

| Skill | Géneros y subgéneros cubiertos | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-genre-action-platformer`](skills/unity-genre-action-platformer/SKILL.md) | Platformer 2D/2.5D/3D (Precision/Collectathon), Metroidvania, Soulslike, Hack & Slash, Beat 'em Up, Fighting | *"Haz un Metroidvania 2D con ability gates o un Soulslike con stamina y lock-on."* |
| [`unity-genre-shooters-and-arcade`](skills/unity-genre-shooters-and-arcade/SKILL.md) | FPS (Arena/Táctico/Looter/Extraction), TPS (Shoulder/Cover), Twin-Stick, Bullet Hell/Shmup, Roguelike/Survivors, Endless Runner | *"Crea un Survivors-like con auto-ataque y 1 de 3 mejoras al subir nivel."* |
| [`unity-genre-rpg-strategy-cards`](skills/unity-genre-rpg-strategy-cards/SKILL.md) | JRPG por turnos/ATB, Tactical RPG/SRPG, RTS (*marquee*), Tower Defense, Auto-Battler, Deckbuilder (*Slay the Spire*/*Balatro*) | *"Crea un Deckbuilder roguelike con mazo, mano, energía y descarte."* |
| [`unity-genre-horror-stealth-narrative`](skills/unity-genre-horror-stealth-narrative/SKILL.md) | Survival Horror, Psychological/FPS Horror, Stealth, Walking Sim, Point & Click/Escape Room, Visual Novel | *"Haz un Survival Horror con linterna/batería o sigilo con ruido y sospecha."* |
| [`unity-genre-survival-sim-sandbox`](skills/unity-genre-survival-sim-sandbox/SKILL.md) | Survival & Crafting atómico, Base/City Builder, Colony Sim, Farming/Cozy Sim, Tycoon/Idle (offline UTC), Open World/Sandbox | *"Crea un Farming Sim con estaciones, riego y cultivos por día."* |
| [`unity-genre-racing-puzzle-rhythm-sports`](skills/unity-genre-racing-puzzle-rhythm-sports/SKILL.md) | Racing Arcade/Drift/Simcade, Puzzle (Match-3/Sokoban + Undo/Redo), Rhythm (`AudioSettings.dspTime`), Sports/Party Split-Screen, Flight 6-DOF | *"Implementa carreras con drift/checkpoints o ritmo con dspTime."* |

### 3. Mecánicas Core y Animación (`gameplay`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-input-and-camera`](skills/unity-input-and-camera/SKILL.md) | New Input System (`InputReaderSO`), soporte gamepad y Cinemachine 3/2 | *"Configura teclado/mando y una cámara 2D suave con shake."* |
| [`unity-player-controller`](skills/unity-player-controller/SKILL.md) | Controladores 2D platformer, top-down, TPS 3D y FPS con *game feel* | *"Haz un salto con coyote time, jump buffer y caída ágil."* |
| [`unity-combat-and-gameplay`](skills/unity-combat-and-gameplay/SKILL.md) | `IDamageable`, `IInteractable`, `HealthComponent`, melee `NonAlloc` y `ObjectPool` | *"Añade vida con i-frames, espada y disparos con pool."* |
| [`unity-ai-and-enemies`](skills/unity-ai-and-enemies/SKILL.md) | FSM modular en C# puro, `NavMeshSurface`, sensores de visión y oleadas | *"Crea enemigos que patrullen, vean al jugador y persigan."* |
| [`unity-animation-and-rigging`](skills/unity-animation-and-rigging/SKILL.md) | `Animator` con hashes, Blend Trees, `AvatarMask`, IK y retargeting Mixamo | *"Conecta mi personaje MPFB 2 a Blend Trees y animaciones Mixamo."* |

### 4. Pipeline 3D: IA + Blender MCP + MPFB 2 (`3d-pipeline`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-ai-3d-assets`](skills/unity-ai-3d-assets/SKILL.md) | Generación 3D con **Tripo AI**, **Meshy AI** y **Poly Haven CC0** vía MCP | *"Genera con Tripo/Meshy un cofre medieval y tráelo a Blender."* |
| [`unity-blender-modeling-prep`](skills/unity-blender-modeling-prep/SKILL.md) | Kits modulares y limpieza `bpy`: escala métrica, pivote base, decimate y LOD0/1/2 | *"Limpia este GLB en Blender, bájalo a 5k tris y crea 3 LODs."* |
| [`unity-mpfb2-characters`](skills/unity-mpfb2-characters/SKILL.md) | Humanos realistas/hiperrealistas con **MPFB 2**, rig `GameEngine`, Export Copy y SSS | *"Crea un humano hiperrealista en MPFB 2 listo para Unity 6."* |
| [`unity-3d-import-pipeline`](skills/unity-3d-import-pipeline/SKILL.md) | Exportación FBX vs GLB/`glTFast`, Roughness→Smoothness y `AssetPostprocessor` | *"Exporta estos props a Unity 6 y arma sus LODs y colliders solos."* |

### 5. Sistemas, UI, Red y Narrativa (`systems`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-ui-and-hud`](skills/unity-ui-and-hud/SKILL.md) | UI Toolkit (UXML/USS) y uGUI + TextMeshPro reactivos, pausa y Safe Area | *"Crea un HUD limpio con barra de vida y menú de pausa."* |
| [`unity-inventory-and-save`](skills/unity-inventory-and-save/SKILL.md) | Inventario `ItemDataSO` testeable + guardado JSON atómico (`.tmp` + `.bak`) | *"Implementa inventario apilable y guardado JSON seguro."* |
| [`unity-dialogue-and-quests`](skills/unity-dialogue-and-quests/SKILL.md) | Diálogos ramificados (`DialogueSO`) y misiones (`QuestTracker` + `ISaveable`) | *"Añade diálogos con opciones y misiones guardables en JSON."* |
| [`unity-multiplayer-netcode`](skills/unity-multiplayer-netcode/SKILL.md) | **Netcode for GameObjects 2.x** (`NetworkVariable`, `[Rpc(SendTo.*)]`, Virtual Players) | *"Sincroniza jugador y vida en multijugador con Netcode 2."* |
| [`unity-localization-and-accessibility`](skills/unity-localization-and-accessibility/SKILL.md) | Unity Localization, subtítulos, escala de texto, rebinding y reduce flashes | *"Añade español/inglés en vivo y remapeo de teclas."* |

### 6. Arte Técnico, Niveles, Audio y Polish (`visuals-audio`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-level-design-and-lighting`](skills/unity-level-design-and-lighting/SKILL.md) | Grayboxing ProBuilder/Tilemaps, **Adaptive Probe Volumes (APV)** y ACES Bloom | *"Ilumina este dungeon oscuro en URP con APV y niebla."* |
| [`unity-procedural-generation`](skills/unity-procedural-generation/SKILL.md) | Dungeons BSP y mapas Perlin 100% deterministas por semilla (`seed`) | *"Genera dungeons roguelike conectados por semilla."* |
| [`unity-shaders-and-vfx`](skills/unity-shaders-and-vfx/SKILL.md) | Shaders HLSL URP SRP-Batcher, hit-flash/dissolve y Render Graph | *"Crea un shader URP de dissolve y hit-flash sin clonar materiales."* |
| [`unity-audio-and-juice`](skills/unity-audio-and-juice/SKILL.md) | `SoundCueSO`, pool de `AudioSource`, `AudioMixer` (dB), hitstop y squash & stretch | *"Añade SFX con pool, hitstop y squash & stretch al saltar."* |

### 7. Calidad, Rendimiento y Publicación (`quality-release`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-testing-and-debugging`](skills/unity-testing-and-debugging/SKILL.md) | Unity Test Framework (EditMode/PlayMode), `GameLog` y tabla de diagnóstico | *"Escribe tests EditMode para inventario y guardado."* |
| [`unity-performance-optimization`](skills/unity-performance-optimization/SKILL.md) | Profiler primero, C# Zero-GC, URP GPU Resident Drawer y `ASTC`/`BC7` | *"Optimiza estos scripts para 0 GC en Update y 60 FPS móvil."* |
| [`unity-build-and-release`](skills/unity-build-and-release/SKILL.md) | `BuildPipeline` CLI, IL2CPP, `.gitignore`/Git LFS y GitHub Actions (GameCI) | *"Prepara builds automáticos para PC, Android AAB y WebGL."* |

---

## Estructura del repositorio

```text
unity-agent-skills/
├── package.json               # Manifiesto npm/npx v2.1.0 (cero dependencias)
├── bin/cli.mjs                # CLI universal (install, list, doctor, export)
├── .agents/skills.json        # Descubrimiento nativo en Antigravity
├── adapters/                  # Reglas para AGENTS.md, CLAUDE.md, GEMINI.md, Cursor, Copilot, Windsurf, Cline
├── docs/images/               # Vistas previas de gameplay 2D y 3D para el README
├── mcp-templates/             # Configuraciones listas para Blender MCP, Tripo, Meshy y Unity MCP
├── scripts/
│   ├── install.sh             # Instalador offline (Linux / macOS / WSL)
│   ├── install.ps1            # Instalador offline (Windows PowerShell)
│   ├── validate_skills.py     # Validador agentskills.io + catálogo + mcp-templates + GENRES.md + package.json
│   └── export_prompt_pack.py  # Exportador Markdown con Python
├── skills/                    # 30 habilidades (SKILL.md + references/*.md)
├── CATALOG.json               # Índice legible por máquina (v2.1.0)
├── GENRES.md                  # Mapa maestro de 45+ géneros y subgéneros
├── PROMPTS.md                 # Recetario de prompts cortos listos para copiar
├── AGENTS.md                  # Reglas del repositorio para agentes
└── CONTRIBUTING.md            # Guía para crear nuevas habilidades
```

---

## Validación y contribución

```bash
python3 scripts/validate_skills.py
node --check bin/cli.mjs
bash -n scripts/install.sh
```

Consulta [`CONTRIBUTING.md`](CONTRIBUTING.md) para agregar nuevas habilidades, [`GENRES.md`](GENRES.md) para el mapa de géneros y [`PROMPTS.md`](PROMPTS.md) para recetas completas.

## Licencia

Distribuido bajo licencia [MIT](LICENSE).
