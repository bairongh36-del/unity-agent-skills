# Unity Agent Skills

**Un repositorio universal de 14 habilidades listas para usar en Unity 6 (`6000.x` + `2022.3 LTS`) que permite desarrollar videojuegos completos con prompts simples desde cualquier agente de IA.**

Basado en el estándar abierto [`agentskills.io`](https://agentskills.io/specification) y [`AGENTS.md`](https://agents.md/), diseñado para activarse con **divulgación progresiva** (solo carga el contexto que la tarea necesita) en español o inglés.

---

## Inicio rápido en 30 segundos (con `npx`)

> Este repositorio es **privado**: `npx` reutiliza automáticamente tus credenciales de Git (`gh auth login`, Git Credential Manager o llave SSH). En **npm 12+** se requiere `--allow-git=all` para paquetes Git (en npm ≤ 11 puedes omitir esa bandera).

### Opción A — Instalador completo con `npx` (skills + reglas de todos los agentes)

```bash
# Desde la raíz de tu proyecto Unity (instala las 14 skills + AGENTS.md/CLAUDE.md/reglas)
npx --allow-git=all github:bairongh36-del/unity-agent-skills

# Especificando ruta de proyecto y agentes concretos
npx --allow-git=all github:bairongh36-del/unity-agent-skills --target /ruta/a/tu-proyecto-unity --agent all
npx --allow-git=all github:bairongh36-del/unity-agent-skills --agent claude,cursor --skills unity-game-director,unity-player-controller

# Con SSH (recomendado si usas llaves SSH en repositorios privados)
npx --allow-git=all git+ssh://git@github.com/bairongh36-del/unity-agent-skills.git --target /ruta/a/tu-proyecto-unity --agent all

# Instalación global de usuario
npx --allow-git=all github:bairongh36-del/unity-agent-skills --global --agent universal,claude,codex

# Ver la lista de skills
npx --allow-git=all github:bairongh36-del/unity-agent-skills list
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
npx --allow-git=all github:bairongh36-del/unity-agent-skills export --all --include-references --output prompt-pack.md
```

### Opción D — Instaladores locales (offline)

Si ya clonaste el repositorio:

```bash
# Linux / macOS / WSL / Git Bash
./scripts/install.sh --target /ruta/a/tu-proyecto-unity --agent all

# Windows (PowerShell)
.\scripts\install.ps1 -Target "C:\Ruta\A\TuProyectoUnity" -Agent all
```

---

## Compatibilidad universal de agentes

El mismo núcleo (`skills/<nombre>/SKILL.md`) funciona sin modificaciones en todos estos entornos:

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
| **ChatGPT / Claude.ai / Gemini Web** | Prompt Pack Markdown | Incluido en cabecera | `export_prompt_pack.py` |

> **Protección no destructiva**: los instaladores **nunca** sobrescriben un `AGENTS.md` u otro archivo de reglas modificado por ti sin pasar `--force` (y cuando usas `--force`, guardan un respaldo `*.bak`).

---

## Flujo de creación de un juego

```mermaid
flowchart LR
    P["Prompt simple (1 frase)"] --> D["unity-game-director"]
    D --> F["Fase 1: Arquitectura y .asmdef"]
    F --> C["Fase 2: Input, Cámara y Controlador"]
    C --> G["Fase 3: Combate, IA y Editor Builder"]
    G --> U["Fase 4: UI, Audio, Juice, Shaders y Save"]
    U --> Q["Fase 5: Tests, Profiler y Build CI/CD"]
```

---

## Catálogo de las 14 habilidades

### 1. Arquitectura y Fundación (`foundation`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-game-director`](skills/unity-game-director/SKILL.md) | Convierte una idea de 1 frase en un Vertical Slice jugable en 5 fases | *"Crea un platformer 2D estilo Celeste con dash y monedas."* |
| [`unity-project-architecture`](skills/unity-project-architecture/SKILL.md) | Carpetas `Assets/_Project/`, `.asmdef`, eventos `ScriptableObject` y `Awaitable` | *"Organiza la arquitectura modular de este proyecto Unity."* |
| [`unity-editor-automation`](skills/unity-editor-automation/SKILL.md) | Construye escenas, prefabs, layers y assets con `[MenuItem]` sin tocar YAML | *"Arma la escena inicial jugable desde un menú Tools."* |

### 2. Mecánicas Core (`gameplay`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-input-and-camera`](skills/unity-input-and-camera/SKILL.md) | New Input System (`InputReaderSO`), soporte gamepad y Cinemachine 3/2 | *"Configura teclado/mando y una cámara 2D suave con shake."* |
| [`unity-player-controller`](skills/unity-player-controller/SKILL.md) | Controladores 2D platformer, top-down, TPS 3D y FPS con *game feel* | *"Haz un salto con coyote time, jump buffer y caída ágil."* |
| [`unity-combat-and-gameplay`](skills/unity-combat-and-gameplay/SKILL.md) | `IDamageable`, `IInteractable`, `HealthComponent`, melee `NonAlloc` y `ObjectPool` | *"Añade vida con i-frames, espada y disparos con pool."* |
| [`unity-ai-and-enemies`](skills/unity-ai-and-enemies/SKILL.md) | FSM modular en C# puro, `NavMeshSurface`, sensores de visión y oleadas | *"Crea enemigos que patrullen, vean al jugador y persigan."* |

### 3. Sistemas y UI (`systems`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-ui-and-hud`](skills/unity-ui-and-hud/SKILL.md) | UI Toolkit (UXML/USS) y uGUI + TextMeshPro reactivos, pausa y Safe Area | *"Crea un HUD limpio con barra de vida y menú de pausa."* |
| [`unity-inventory-and-save`](skills/unity-inventory-and-save/SKILL.md) | Inventario `ItemDataSO` testeable + guardado JSON atómico (`.tmp` + `.bak`) | *"Implementa inventario apilable y guardado JSON seguro."* |

### 4. Arte Técnico, Audio y Polish (`visuals-audio`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-shaders-and-vfx`](skills/unity-shaders-and-vfx/SKILL.md) | Shaders HLSL URP SRP-Batcher, hit-flash/dissolve y Render Graph | *"Crea un shader URP de dissolve y hit-flash sin clonar materiales."* |
| [`unity-audio-and-juice`](skills/unity-audio-and-juice/SKILL.md) | `SoundCueSO`, pool de `AudioSource`, `AudioMixer` (dB), hitstop y squash & stretch | *"Añade SFX con pool, hitstop y squash & stretch al saltar."* |

### 5. Calidad, Rendimiento y Publicación (`quality-release`)

| Skill | Qué resuelve | Ejemplo de prompt simple |
| --- | --- | --- |
| [`unity-testing-and-debugging`](skills/unity-testing-and-debugging/SKILL.md) | Unity Test Framework (EditMode/PlayMode), `GameLog` y tabla de diagnóstico | *"Escribe tests EditMode para inventario y guardado."* |
| [`unity-performance-optimization`](skills/unity-performance-optimization/SKILL.md) | Profiler primero, C# Zero-GC, URP GPU Resident Drawer y `ASTC`/`BC7` | *"Optimiza estos scripts para 0 GC en Update y 60 FPS móvil."* |
| [`unity-build-and-release`](skills/unity-build-and-release/SKILL.md) | `BuildPipeline` CLI, IL2CPP, `.gitignore`/Git LFS y GitHub Actions (GameCI) | *"Prepara builds automáticos para PC, Android AAB y WebGL."* |

---

## Tu primer juego en 5 prompts simples

Mira el recetario completo en [`PROMPTS.md`](PROMPTS.md). Un ejemplo real:

1. `Crea un platformer 2D en Unity 6 estilo Celeste: correr, salto responsivo y recoger 5 cristales hasta la meta.`
2. `Añade un menú de Editor que arme la escena jugable, plataformas, cámara Cinemachine con límites y prefabs en un clic.`
3. `Agrega un HUD minimalista en UI Toolkit con contador de cristales, menú de pausa con Esc y botón Restart.`
4. `Añade audio con pool de AudioSources, squash & stretch al saltar/aterrizar y hit-flash al tocar pinchos.`
5. `Escribe tests EditMode para la lógica de puntuación/checkpoint y prepara el script de build CLI para PC y WebGL.`

---

## Estructura del repositorio

```text
unity-agent-skills/
├── package.json               # Manifiesto npm/npx (cero dependencias)
├── bin/cli.mjs                # CLI universal (install, list, export) para npx
├── .agents/skills.json        # Descubrimiento nativo en Antigravity
├── adapters/                  # Reglas para AGENTS.md, CLAUDE.md, GEMINI.md, Cursor, Copilot, Windsurf, Cline
├── scripts/
│   ├── install.sh             # Instalador offline (Linux / macOS / WSL)
│   ├── install.ps1            # Instalador offline (Windows PowerShell)
│   ├── validate_skills.py     # Validador automático agentskills.io + catálogo + package.json
│   └── export_prompt_pack.py  # Exportador Markdown con Python
├── skills/                    # 14 habilidades (SKILL.md + references/*.md)
├── CATALOG.json               # Índice legible por máquina
├── PROMPTS.md                 # Recetario de prompts cortos listos para copiar
├── AGENTS.md                  # Reglas del repositorio para agentes
└── CONTRIBUTING.md            # Guía para crear nuevas habilidades
```

---

## Validación y contribución

Para verificar que todas las skills cumplen con `agentskills.io`, que no hay enlaces rotos ni archivos huérfanos y que `CATALOG.json` está sincronizado:

```bash
python3 scripts/validate_skills.py
```

Consulta [`CONTRIBUTING.md`](CONTRIBUTING.md) para agregar nuevas habilidades.

## Licencia

Distribuido bajo licencia [MIT](LICENSE).
