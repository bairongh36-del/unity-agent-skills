---
name: unity-game-director
description: >-
  Orquesta el desarrollo completo de un videojuego en Unity desde un prompt simple de una frase, definiendo un Vertical Slice jugable en 5 fases y encadenando las demás skills. Úsala cuando el usuario pida crear un juego, prototipo, MVP o vertical slice (e.g. "crea un platformer 2D", "make a roguelike", "build a 3D FPS prototype", "quiero hacer un juego en Unity").
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.2.0"
  category: "foundation"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Game Director

Transforma una idea breve en un plan ejecutable y un **Vertical Slice jugable** en Unity 6 (`6000.x` o `2022.3 LTS`), coordinando el resto de habilidades sin caer en sobre-ingeniería.

## Prompts simples que activan esta skill

- "Crea un platformer 2D estilo Celeste con dash y doble salto."
- "Quiero un roguelike top-down 2D de acción en Unity 6."
- "Build a 3D third-person action game prototype with melee combat."
- "Planifica y arma el MVP de un tower defense con oleadas."

## Reglas de oro (Unity 6 + LTS)

1. **Inspecciona antes de proponer**: lee `ProjectSettings/ProjectVersion.txt` y `Packages/manifest.json` antes de escribir una sola línea. No asumas qué paquetes están instalados.
2. **Jugable en 10 minutos primero**: construye siempre el *core loop* (mover → actuar → ganar/perder → reiniciar) con primitivas limpias antes de invertir tiempo en shaders, inventarios complejos o cinemáticas.
3. **Máximo 3 mecánicas núcleo en el MVP**: si el prompt menciona 10 ideas, sepáralas en **Vertical Slice (ahora)** y **Backlog (después)**.
4. **Cero edición manual de YAML**: nunca escribas archivos `.unity`, `.prefab` o `.asset` a mano; delega el montaje de escenas a `unity-editor-automation` usando scripts `[MenuItem]`.
5. **Respeta la versión del motor**:
   - Unity 6 (`6000.x`): `linearVelocity`, `FindFirstObjectByType<T>()`, `Awaitable`, `Unity.Cinemachine`.
   - Unity `2022.3 LTS`: `velocity`, corrutinas o UniTask, `Cinemachine` (v2) si así está en `manifest.json`.
6. **Entrega incremental verificable**: cada fase debe compilar sin errores y dejar un paso claro para que el usuario pulse Play y pruebe.

### Anti-patrones prohibidos

- Empezar por menús de opciones, tienda o guardado en la nube antes de que el jugador pueda moverse y completar el objetivo.
- Generar 30 scripts vacíos o interfaces innecesarias "por si acaso".
- Instalar paquetes pesados (`HDRP`, `Netcode`, `DOTS`) cuando `URP` + C# modular resuelven el problema.
- Reescribir sistemas existentes del usuario sin leer primero su carpeta `Assets/`.

## Flujo de trabajo paso a paso

### Paso 1: Diagnóstico rápido del proyecto

Verifica estos archivos (si no existen todavía porque es un proyecto vacío, pregunta la versión de Unity y si será 2D o 3D):

- `ProjectSettings/ProjectVersion.txt` → versión exacta del Editor.
- `Packages/manifest.json` → presencia de:
  - `com.unity.inputsystem`
  - `com.unity.cinemachine`
  - `com.unity.render-pipelines.universal`
  - `com.unity.ai.navigation`
  - `com.unity.test-framework`
- `Assets/` → estructura previa, namespaces existentes o plantilla de escena.

### Paso 2: Definir el contrato del Vertical Slice

Redacta un resumen compacto (máximo 15 líneas) con:

- **Género y fantasía central**: 1 frase clara.
- **Core loop**: `Acción -> Recompensa/Riesgo -> Condición de victoria/derrota -> Reinicio`.
- **Controles mínimos**: 2 a 4 acciones clave.
- **Criterio de éxito ("Done")**: qué verá el usuario al abrir la escena generada y presionar Play.

Consulta los blueprints por género en [references/vertical-slice-templates.md](references/vertical-slice-templates.md) y activa la skill de género correspondiente (`unity-genre-*`, resumida en `GENRES.md` si está en el repo) **antes** de diseñar las mecánicas.

### Paso 3: Orden exacto de ejecución en fases

Invoca las skills en este orden (ejecuta solo las necesarias para el alcance pedido):

| Fase | Objetivo | Skills a activar |
| --- | --- | --- |
| **0. Género** | Reglas, bucle central y feel propios del subgénero (ver `GENRES.md`) | `unity-genre-action-platformer` / `shooters-and-arcade` / `rpg-strategy-cards` / `horror-stealth-narrative` / `survival-sim-sandbox` / `racing-puzzle-rhythm-sports` |
| **1. Base** | Carpetas `Assets/_Project/`, `.asmdef`, eventos SO y GameState | `unity-project-architecture` |
| **2. Controles y Cámara** | `InputReaderSO`, cámara Cinemachine, controlador y animación/IK | `unity-input-and-camera` → `unity-player-controller` → `unity-animation-and-rigging` |
| **3. Núcleo Jugable** | Combate, IA/enemigos, red (si es online), procedural y escena | `unity-combat-and-gameplay` → `unity-ai-and-enemies` → `unity-procedural-generation` / `unity-multiplayer-netcode` → `unity-editor-automation` |
| **3B. Pipeline 3D (opcional)** | Assets IA (Tripo/Meshy), Blender `bpy`, humanos AAA **MPFB 2 AI Edition** (*Wrap*, *Outfit*, *Headshot CPU*) y export FBX/GLB | `unity-ai-3d-assets` → `unity-blender-modeling-prep` → `unity-mpfb2-characters` → `unity-3d-import-pipeline` |
| **4. Presentación y Sistemas** | Nivel/iluminación, HUD, diálogos/quests, audio/juice, shaders, save e i18n | `unity-level-design-and-lighting` → `unity-ui-and-hud` → `unity-dialogue-and-quests` → `unity-audio-and-juice` → `unity-shaders-and-vfx` → `unity-inventory-and-save` → `unity-localization-and-accessibility` |
| **5. Calidad y Entrega** | Tests clave, profiling Zero-GC y build automatizada | `unity-testing-and-debugging` → `unity-performance-optimization` → `unity-build-and-release` |

### Paso 4: Construir fase por fase

- Si el usuario pide **solo el prototipo jugable**, ejecuta **Fases 1, 2 y 3** más un HUD básico (Fase 4 mínima).
- Si el usuario pide un juego o **humano AAA / realista / hiperrealista** (incluso con un prompt mínimo de una línea sin detalles técnicos), activa de inmediato **Fase 3B** y **`unity-mpfb2-characters`** (**MPFB 2 / MPFB 2 AI Edition**) en modo autónomo AAA sin frenar con preguntas: *AI 3D Generator + AI Character Wrap* / *AI Headshot CPU* + *AI Wearable Outfit* para humanos, y **Tripo/Meshy + Blender MCP** para props/entornos con LODs.
- Si el usuario pide **un juego completo**, completa las fases en lotes pequeños y verifica cada lote antes de avanzar.
- Asegúrate de crear siempre un script de Editor (`Tools/GameSetup/Build Vertical Slice`) para armar escena, prefabs, iluminación y referencias con un solo clic.

### Paso 5: Cierre claro para el usuario

Al terminar cada entrega, presenta siempre:

1. Lista corta de archivos creados o modificados.
2. Paquetes que el usuario debe añadir desde *Window → Package Manager* (si falta alguno).
3. Ruta exacta del menú de Editor que debe ejecutar (ej. `Tools → GameSetup → Build Vertical Slice`).
4. Qué probar en Play Mode y cuál sería el siguiente prompt recomendado.

## Checklist de verificación

- [ ] Se leyó `ProjectVersion.txt` y `manifest.json` (o se documentó el supuesto si no existían).
- [ ] El Vertical Slice tiene un *core loop* completo con victoria/derrota y reinicio.
- [ ] La secuencia de skills evita trabajo prematuro (UI compleja, optimización especulativa, cloud save).
- [ ] Existe un camino automatizado (Editor script) para crear la escena jugable sin editar YAML.
- [ ] Se entregó un resumen claro de pruebas en Play Mode y el siguiente paso sugerido.

## Referencias

- Blueprints por género, paquetes mínimos y criterios de MVP en [references/vertical-slice-templates.md](references/vertical-slice-templates.md).
