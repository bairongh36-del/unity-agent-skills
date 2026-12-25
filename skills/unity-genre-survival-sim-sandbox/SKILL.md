---
name: unity-genre-survival-sim-sandbox
description: >-
  Guía la arquitectura de juegos de supervivencia, simulación y sandbox en Unity 6: Survival & Crafting (hambre/sed/temperatura, recetas), Base Building/City Builder/Colony Sim (colocación en grilla con ghost preview), Farming/Cozy Sim (ciclo día-noche, estaciones, cultivos), Management/Tycoon/Idle (progreso offline UTC) y Open World/Sandbox. Úsala cuando el usuario pida survival, crafting, city builder, farming, tycoon, idle o mundo abierto (survival, crafting, base building, farming sim, tycoon, idle, sandbox).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.2.1"
  category: "genres"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Genre: Survival, Sim & Sandbox

Construye sistemas persistentes de **supervivencia, construcción en grilla, granjas, gestión/tycoon, idle y sandbox** con modelos en C# puro que no se rompen al guardar y cargar.

## Prompts simples que activan esta skill

- "Crea un juego de supervivencia con hambre, sed, recolección y crafteo de ítems."
- "Implementa construcción de base en grilla con ghost preview verde/rojo."
- "Haz un Farming Sim estilo Stardew con reloj día/noche, estaciones y cultivos que crecen al regar."
- "Build an idle/tycoon offline progression calculator using UTC timestamps."

## Subgéneros cubiertos y skills core que combina

| Subgénero | Mecánicas distintivas | Skills core a encadenar |
| --- | --- | --- |
| **Survival & Crafting** | Vitales (hambre, sed, energía, temperatura), recolección, `CraftingRecipeSO`, durabilidad | `unity-inventory-and-save` + `unity-ui-and-hud` + `unity-level-design-and-lighting` |
| **Base Building / City Builder / Colony Sim** | Snap a grilla métrica, *ghost preview* válido/inválido, ticks de producción, caminos | `unity-editor-automation` + `unity-performance-optimization` + `unity-ai-3d-assets` |
| **Farming Sim / Cozy Life Sim** | Calendario (día, estación, año), parcelas (`Empty → Tilled → Watered → Grown`), amistad NPC | `unity-dialogue-and-quests` + `unity-inventory-and-save` + `unity-localization-and-accessibility` |
| **Management / Tycoon / Idle & Incremental** | Economía en bucle, mejoras multiplicativas, **progreso offline por timestamp UTC** (`double` / `BigNumber`) | `unity-inventory-and-save` + `unity-ui-and-hud` + `unity-testing-and-debugging` |
| **Open World / Sandbox** | Streaming de chunks con escenas aditivas, *fast travel*, POIs y guardado ligero de deltas | `unity-performance-optimization` + `unity-procedural-generation` + `unity-3d-import-pipeline` |

## Reglas de oro del género

1. **Tick de simulación separado del framerate**: vitales, fábricas y cultivos corren en **intervalos fijos** (`1.0 s`, `10 min` de juego o cambio de día), nunca con operaciones pesadas cada `Update()`.
2. **Colocación en grilla con validación clara**: el *ghost preview* comprueba ocupación (`HashSet<Vector2Int>`), pendiente/colisiones y coste de recursos antes de confirmar la construcción.
3. **Economía y crafting estrictamente atómicos**: `CraftingService.CanCraft` agrupa ingredientes duplicados y simula en un clon de inventario tanto el consumo como el espacio para la salida **antes** de mutar nada; `TryCraft` guarda snapshot (`ExportSnapshot()`), comprueba cada `TryRemove`/`TryAdd` (`remaining == 0`) y hace *rollback* (`RestoreSnapshot`) ante cualquier fallo.
4. **Progreso offline en Idle/Tycoon**: guarda `lastSavedUtcTicks` y al volver calcula `elapsed = clamp(nowUtc - lastUtc, 0, maxOfflineSeconds)` para evitar trampas por reloj hacia atrás o valores negativos.
5. **Open World sin monolitos**: divide el mapa en escenas aditivas o *chunks* activados por distancia para mantener el uso de memoria bajo control.

### Anti-patrones prohibidos

- Restar ingredientes del inventario uno por uno sin validar totales agregados ni espacio de salida, o ignorar el valor de retorno de `TryAdd` (destruye ítems con el inventario lleno).
- Depender de `DateTime.Now` local (cambios de horario de verano o zona horaria rompen Idle/Farming); usa siempre **`DateTime.UtcNow`**.
- Permitir guardar solo 1 archivo sin respaldo `.bak` en juegos de cientos de horas (`unity-inventory-and-save`).

## Flujo de trabajo paso a paso

1. **Identifica el subgénero** y define el ciclo principal (ej. `Recolectar → Craftear → Construir → Sobrevivir la noche`).
2. **Implementa los modelos C# puros de [references/survival-sim-sandbox-subgenres.md](references/survival-sim-sandbox-subgenres.md)**:
   - Survival → `SurvivalVitalsModel` + `CraftingRecipeSO`.
   - Base / City Builder → `GridPlacementValidator`.
   - Farming / Life Sim → `DayNightCalendarClock` + `CropPlotModel`.
3. **Conecta persistencia** con `AtomicJsonSaveService` (`ISaveable`) desde el primer día.
4. **Añade claridad visual**: color/icono del *ghost preview* (válido vs bloqueado), indicador de vitales bajos y progreso de cultivo/fábrica.
5. **Prueba casos límite en EditMode**: crafteo sin recursos suficientes, crafteo con **inventario lleno** (0 ítems perdidos tras rollback), cambio de estación (día 28 → día 1) y delta offline negativo.

## Checklist de verificación

- [ ] Crafting valida ingredientes agregados y espacio de salida en clon antes de mutar, y aplica rollback (`ExportSnapshot`/`RestoreSnapshot`) si falla `TryRemove` o `TryAdd`.
- [ ] Reloj y progreso offline usan `DateTime.UtcNow` con clamp seguro.
- [ ] La grilla de construcción previene solapamiento de celdas antes de instanciar.
- [ ] Vitales/cultivos corren en modelos C# puros independientes de la UI.
- [ ] Existe ruta clara de guardado/carga con `ISaveable`.

## Referencias

- Plantillas C# (`SurvivalVitalsModel`, `CraftingRecipeSO`, `GridPlacementValidator`, `DayNightCalendarClock` y `CropPlotModel`) en [references/survival-sim-sandbox-subgenres.md](references/survival-sim-sandbox-subgenres.md).
