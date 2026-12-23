---
name: unity-dialogue-and-quests
description: >-
  Implementa sistemas de diálogos ramificados (DialogueGraphSO con nodos, hablantes, opciones y eventos) y misiones (QuestDataSO + QuestTracker en C# puro compatible con ISaveable) integrados con IInteractable en Unity 6. Úsala cuando el usuario pida diálogos, NPCs, conversaciones con opciones, misiones, quests u objetivos (dialogue, NPC, quests, branching story, ScriptableObject).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.0.0"
  category: "systems"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Dialogue & Quests

Construye narrativa interactiva y misiones **basadas en datos (`ScriptableObject`)**, testeables en EditMode y listas para guardarse con `AtomicJsonSaveService`.

## Prompts simples que activan esta skill

- "Crea un sistema de diálogos con NPCs y opciones de respuesta."
- "Añade un sistema de misiones (quests) con objetivos de recolectar y derrotar enemigos."
- "Integra el progreso de misiones con el sistema de guardado JSON."
- "Build a data-driven DialogueSO and QuestTracker compatible with ISaveable."

## Reglas de oro (Unity 6 + LTS)

1. **Datos en `ScriptableObject`, progreso en C# puro**:
   - `DialogueSO` y `QuestDataSO` definen el contenido estático (inmutable en runtime).
   - `QuestTracker` vive en C# puro (`Dictionary<string, QuestProgress>`) usando IDs estables (`questId`, `objectiveId`) y emite eventos hacia la UI.
2. **Prohibido guardar texto traducible como clave**: usa IDs invariantes (`"q_find_relic"`, `"obj_collect_gems"`), nunca `"Encuentra la reliquia"`.
3. **Diálogo sin lógica acoplada**: los nodos emiten `actionTag` (ej. `"start_quest:q_intro"`, `"give_item:potion_01"`) que un listener resuelve; `DialogueRunner` nunca importa directamente inventario ni combate.
4. **Control de estado e input al conversar**: al abrir un diálogo, cambia a input `UI` (`InputReaderSO.EnableUIInput()`), pausa movimiento del jugador y restaura `Gameplay` al cerrar.
5. **Persistencia simple**: `QuestTracker` implementa `ISaveable` (`unity-inventory-and-save`) serializando un DTO con `[Serializable]`.

### Anti-patrones prohibidos

- Escribir diálogos enteros con `if/else` y corrutinas de `WaitForSeconds` incrustados en el script del NPC.
- Modificar contadores dentro de un `ScriptableObject` `QuestDataSO` durante Play Mode (contamina el asset en el Editor).
- Dejar al jugador capaz de atacar o caminar mientras elige una opción de diálogo.

## Flujo de trabajo paso a paso

### Paso 1: Crear `DialogueSO` y `DialogueRunner`

Usa la plantilla en [references/dialogue-quest-templates.md](references/dialogue-quest-templates.md):
- Cada `DialogueNode` tiene `nodeId`, `speakerName`, `text`, `nextNodeId`, `actionTag` y una lista de `DialogueChoice` (`choiceText`, `targetNodeId`, `actionTag`).
- `DialogueRunner` expone eventos `NodeChanged(DialogueNode)` y `ConversationEnded()`.

### Paso 2: Crear `QuestDataSO` y `QuestTracker`

- Cada `QuestDataSO` define `questId`, `title`, `description` y una lista de `QuestObjectiveDefinition` (`objectiveId`, `description`, `requiredCount`).
- `QuestTracker` gestiona `StartQuest`, `ReportProgress(objectiveId, delta)`, `GetState(questId)` y dispara `QuestUpdated` / `QuestCompleted`.

### Paso 3: Conectar con `IInteractable` y la UI

- Crea un `NpcDialogueInteractable : MonoBehaviour, IInteractable` que llame `dialogueRunner.StartDialogue(dialogue)`.
- La UI (`unity-ui-and-hud`) escucha `NodeChanged` para pintar hablante/texto/botones con foco automático para teclado/mando.
- Para juegos en varios idiomas, enlaza los textos mediante `unity-localization-and-accessibility`.

### Paso 4: Validar con EditMode Tests

- Prueba avance de objetivo, límite superior (`current <= required`), idempotencia de completar una quest solo una vez y ciclo `CaptureJson → RestoreJson`.

## Checklist de verificación

- [ ] `DialogueSO` y `QuestDataSO` son inmutables en runtime (sin mutar assets).
- [ ] Todos los identificadores (`questId`, `objectiveId`, `nodeId`) son strings estables.
- [ ] `QuestTracker` es C# puro testeable y soporta `ISaveable`.
- [ ] `DialogueRunner` desacopla acciones externas mediante evento `ActionTriggered(string actionTag)`.
- [ ] Se bloquea el movimiento/ataque mientras el diálogo está activo.

## Referencias

- Implementaciones C# completas (`DialogueSO`, `DialogueRunner`, `QuestDataSO` y `QuestTracker` con `ISaveable`) en [references/dialogue-quest-templates.md](references/dialogue-quest-templates.md).
