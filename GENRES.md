# GENRES.md — Mapa Maestro de Géneros y Subgéneros (Unity 6)

Esta guía conecta **más de 45 géneros y subgéneros** con las **6 skills especializadas de `genres`** (`unity-genre-*`), las skills core que se combinan automáticamente y el pipeline visual recomendado (**2D**, **Tripo/Meshy + Blender MCP**, o **MPFB 2 hiperrealista**).

> **Cómo usarla**: simplemente di en 1 frase qué género y subgénero quieres (ej. *"Crea un Metroidvania 2D..."* o *"Haz un Survival Horror realista..."*). `unity-game-director` y los adaptadores (`AGENTS.md`, `CLAUDE.md`, Cursor, etc.) activarán la combinación correcta automáticamente.

---

## 1. Acción y Plataformas — [`unity-genre-action-platformer`](skills/unity-genre-action-platformer/SKILL.md)

| Género / Subgénero | Estilo / Pipeline 3D recomendado | Skills combinadas | Prompt simple de ejemplo |
| --- | --- | --- | --- |
| **Platformer 2D Precision** (*Celeste*) | 2D URP + Tilemap `CompositeCollider2D` | `player-controller`, `input-and-camera`, `audio-and-juice` | *"Crea un platformer 2D preciso con coyote time, wall jump y dash."* |
| **Platformer 2.5D / 3D Collectathon** | Tripo/Meshy + Blender LODs | `player-controller`, `input-and-camera`, `level-design-and-lighting` | *"Haz un platformer 3D collectathon con cámara orbital y 10 estrellas."* |
| **Platformer Cinemático** (*Inside / Limbo*) | 3D/2.5D + URP Fog + ACES | `level-design-and-lighting`, `animation-and-rigging`, `audio-and-juice` | *"Diseña un platformer 2.5D atmosférico con puzles físicos."* |
| **Metroidvania** (*Hollow Knight*) | 2D/2.5D + Salas conectadas | `player-controller`, `inventory-and-save`, `level-design-and-lighting` | *"Crea un Metroidvania 2D con ability gates, mapa de salas y guardado."* |
| **Soulslike / Action RPG** | **MPFB 2** (humanos) + Blender + APV | `combat-and-gameplay`, `animation-and-rigging`, `ai-and-enemies` | *"Prototipo Soulslike 3D con stamina, dodge roll i-frames, parry y lock-on."* |
| **Hack & Slash / Character Action** | Blender/Tripo + VFX URP | `combat-and-gameplay`, `shaders-and-vfx`, `audio-and-juice` | *"Haz un Hack & Slash con combo ligero/pesado cancelable y jefe por fases."* |
| **Beat 'em Up (Belt-scroller)** | 2.5D Sprites o Low-poly | `ai-and-enemies`, `input-and-camera`, `combat-and-gameplay` | *"Crea un Beat 'em Up 2.5D con zonas bloqueadas y oleadas de enemigos."* |
| **Fighting 2D / 3D** | 2D o MPFB 2 / Mixamo (60 Hz fijo) | `testing-and-debugging`, `animation-and-rigging`, `combat-and-gameplay` | *"Implementa fighting 2D a 60 Hz con startup/active/recovery y hitstun."* |

---

## 2. Shooters, Roguelike y Arcade — [`unity-genre-shooters-and-arcade`](skills/unity-genre-shooters-and-arcade/SKILL.md)

| Género / Subgénero | Estilo / Pipeline 3D recomendado | Skills combinadas | Prompt simple de ejemplo |
| --- | --- | --- | --- |
| **Arena / Boomer Shooter (FPS)** | Tripo/Meshy hard-surface + URP | `player-controller`, `combat-and-gameplay`, `audio-and-juice` | *"Crea un Boomer Shooter FPS veloz con escopeta hitscan y enemigos en arena."* |
| **Tactical / Mil-Sim FPS** | **MPFB 2** + HDRP/URP realista | `animation-and-rigging`, `mpfb2-characters`, `ai-and-enemies` | *"Haz un FPS táctico realista con recarga, spread, ADS y cobertura IA."* |
| **Looter / Extraction Shooter** | Meshy + Blender + Inventory/Save | `inventory-and-save`, `combat-and-gameplay`, `level-design-and-lighting` | *"Prototipo de extraction shooter con loot por rareza y zona de extracción."* |
| **TPS Over-the-Shoulder / Cover** | **MPFB 2** / Mixamo + Cinemachine 3 | `input-and-camera`, `animation-and-rigging`, `combat-and-gameplay` | *"Implementa un TPS al hombro con raycast central y snap a cobertura."* |
| **Top-Down / Twin-Stick Shooter** | 2D o 3D Estilizado | `input-and-camera`, `combat-and-gameplay`, `performance-optimization` | *"Crea un twin-stick shooter con ratón/stick derecho y ObjectPool."* |
| **Bullet Hell / Shmup** | 2D URP (Zero-GC estricto) | `combat-and-gameplay`, `performance-optimization`, `shaders-and-vfx` | *"Haz un Bullet Hell con patrones radiales reciclados y hitbox pequeña."* |
| **Action Roguelike / Roguelite** (*Hades*) | 2D o 3D + BSP procedural | `procedural-generation`, `combat-and-gameplay`, `inventory-and-save` | *"Crea un roguelite top-down con salas BSP y mejoras permanentes."* |
| **Survivors-like / Bullet Heaven** | 2D o 3D Low-poly (pool masivo) | `ai-and-enemies`, `performance-optimization`, `ui-and-hud` | *"Haz un Survivors-like con auto-ataque, XP y elegir 1 de 3 mejoras."* |
| **Endless Runner / Hypercasual** | Low-poly modular + Pool | `performance-optimization`, `ui-and-hud`, `audio-and-juice` | *"Crea un endless runner 3D de 3 carriles con chunks reciclados y récord."* |

---

## 3. RPG, Estrategia y Cartas — [`unity-genre-rpg-strategy-cards`](skills/unity-genre-rpg-strategy-cards/SKILL.md)

| Género / Subgénero | Estilo / Pipeline 3D recomendado | Skills combinadas | Prompt simple de ejemplo |
| --- | --- | --- | --- |
| **RPG / JRPG por turnos o ATB** | 2D, 3D estilizado o **MPFB 2** | `inventory-and-save`, `dialogue-and-quests`, `ui-and-hud` | *"Crea un combate JRPG por turnos ordenado por velocidad y debilidades."* |
| **Tactical RPG / SRPG (Grilla/Hex)** | 3D modular Blender + Cámara táctica | `procedural-generation`, `animation-and-rigging`, `testing-and-debugging` | *"Haz un SRPG en grilla con puntos de acción (AP) y rango de movimiento."* |
| **RTS (Real-Time Strategy)** | Low-poly / Meshy props + NavMesh | `ai-and-enemies`, `input-and-camera`, `performance-optimization` | *"Implementa selección marquee de unidades y órdenes de mover/atacar."* |
| **Tower Defense** | Tripo/Meshy torres + waypoints | `combat-and-gameplay`, `ai-and-enemies`, `ui-and-hud` | *"Crea un Tower Defense con prioridades First, Strongest y Closest."* |
| **Auto-Battler / Autochess** | Estilizado + UI Toolkit | `testing-and-debugging`, `ui-and-hud`, `audio-and-juice` | *"Prototipo de auto-battler en grilla con sinergias de 3 unidades."* |
| **Deckbuilder Roguelike / Card Game** | 2D UI Toolkit (C# puro) | `ui-and-hud`, `testing-and-debugging`, `audio-and-juice` | *"Crea un Deckbuilder estilo Slay the Spire con mazo, mano, energía y descarte."* |

---

## 4. Terror, Sigilo y Narrativa — [`unity-genre-horror-stealth-narrative`](skills/unity-genre-horror-stealth-narrative/SKILL.md)

| Género / Subgénero | Estilo / Pipeline 3D recomendado | Skills combinadas | Prompt simple de ejemplo |
| --- | --- | --- | --- |
| **Survival Horror** | **MPFB 2** + HDRP/URP oscuro + APV | `inventory-and-save`, `combat-and-gameplay`, `level-design-and-lighting` | *"Crea un Survival Horror con inventario limitado, munición escasa y sala segura."* |
| **Psychological / FPS Horror** | **MPFB 2** + HDRP SSS + Audio 3D | `mpfb2-characters`, `audio-and-juice`, `level-design-and-lighting` | *"Haz un horror en primera persona con linterna, batería y audio 3D espacial."* |
| **Stealth / Infiltración** | Blender modular + **MPFB 2** / Mixamo | `ai-and-enemies`, `player-controller`, `ui-and-hud` | *"Implementa sigilo con ruido, medidor de sospecha y estados Unaware/Alert."* |
| **Walking Sim / Adventure** | Poly Haven CC0 + APV | `dialogue-and-quests`, `level-design-and-lighting`, `localization-and-accessibility` | *"Diseña un walking simulator narrativo con objetos inspeccionables y subtítulos."* |
| **Point & Click / Escape Room** | Props Tripo/Meshy + UI Toolkit | `inventory-and-save`, `dialogue-and-quests`, `ui-and-hud` | *"Crea un Escape Room 3D con inspección de objetos y pistas guardables."* |
| **Visual Novel / Interactive Fiction** | 2D retratos + UI Toolkit | `dialogue-and-quests`, `localization-and-accessibility`, `ui-and-hud` | *"Haz una Visual Novel con story flags, skip, backlog y soporte ES/EN."* |

---

## 5. Supervivencia, Simulación y Sandbox — [`unity-genre-survival-sim-sandbox`](skills/unity-genre-survival-sim-sandbox/SKILL.md)

| Género / Subgénero | Estilo / Pipeline 3D recomendado | Skills combinadas | Prompt simple de ejemplo |
| --- | --- | --- | --- |
| **Survival & Crafting** | Poly Haven + Tripo/Meshy props | `inventory-and-save`, `ui-and-hud`, `level-design-and-lighting` | *"Crea supervivencia con hambre/sed, recolección y crafteo atómico de ítems."* |
| **Base Building / City Builder** | Kits modulares Blender `4 m` | `editor-automation`, `performance-optimization`, `ai-3d-assets` | *"Implementa construcción en grilla con ghost preview verde/rojo."* |
| **Colony Sim** | Estilizado + NavMesh + Ticks | `ai-and-enemies`, `inventory-and-save`, `performance-optimization` | *"Haz una simulación de colonia con tareas de recolección y necesidades."* |
| **Farming Sim / Cozy Life Sim** | 2D o 3D estilizado + Ciclo solar | `dialogue-and-quests`, `inventory-and-save`, `localization-and-accessibility` | *"Crea un Farming Sim con estaciones, riego y crecimiento diario de cultivos."* |
| **Management / Tycoon** | 3D/Isométrico + UI Toolkit | `ui-and-hud`, `inventory-and-save`, `testing-and-debugging` | *"Haz un tycoon con economía por tick y guardado automático con backup."* |
| **Idle / Incremental** | 2D UI Toolkit | `inventory-and-save`, `testing-and-debugging`, `ui-and-hud` | *"Implementa cálculo de progreso offline en UTC para un juego idle."* |
| **Open World / Sandbox** | Streaming aditivo + LODs/APV | `performance-optimization`, `procedural-generation`, `3d-import-pipeline` | *"Estructura un sandbox 3D por chunks con escenas aditivas y LODGroup."* |

---

## 6. Carreras, Puzles, Ritmo, Deportes y Espacio — [`unity-genre-racing-puzzle-rhythm-sports`](skills/unity-genre-racing-puzzle-rhythm-sports/SKILL.md)

| Género / Subgénero | Estilo / Pipeline 3D recomendado | Skills combinadas | Prompt simple de ejemplo |
| --- | --- | --- | --- |
| **Arcade Kart / Drift Racing** | Tripo/Meshy autos + Blender LODs | `input-and-camera`, `audio-and-juice`, `3d-import-pipeline` | *"Crea un juego de carreras arcade con drift, turbo, checkpoints y vueltas."* |
| **Simcade Racing / Time Trial** | Blender + `WheelCollider` + HDRP/URP | `level-design-and-lighting`, `ui-and-hud`, `3d-import-pipeline` | *"Haz un Time Trial con checkpoints anti-atajos y mejor tiempo guardado."* |
| **Puzzle (Sokoban / Grid / Logic)** | 2D o 3D minimalista | `testing-and-debugging`, `ui-and-hud`, `editor-automation` | *"Crea un Sokoban en grilla con Undo/Redo usando Command Pattern."* |
| **Match-3 / Physics Puzzle** | 2D URP + Pool + Juice | `audio-and-juice`, `shaders-and-vfx`, `testing-and-debugging` | *"Haz un Match-3 en C# puro con combos en cascada y tests EditMode."* |
| **Rhythm / Musical** | 2D/3D estilizado + `dspTime` | `audio-and-juice`, `localization-and-accessibility`, `ui-and-hud` | *"Crea un juego de ritmo con AudioSettings.dspTime y calibración de offset."* |
| **Sports / Party / Minigames** | Low-poly + Split-Screen local | `input-and-camera`, `multiplayer-netcode`, `audio-and-juice` | *"Haz un juego party local para 2-4 mandos con PlayerInputManager."* |
| **Flight / Space Sim (6-DOF)** | Meshy naves + URP Volumetric/Bloom | `player-controller`, `input-and-camera`, `shaders-and-vfx` | *"Implementa un controlador espacial 6-DOF con estabilización angular."* |
