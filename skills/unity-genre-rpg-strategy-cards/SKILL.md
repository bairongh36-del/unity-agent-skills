---
name: unity-genre-rpg-strategy-cards
description: >-
  Guía la arquitectura en C# puro para juegos RPG, estrategia y cartas en Unity 6: JRPG por turnos/ATB, Tactical RPG/SRPG (grilla/hexágonos, AP), RTS (selección marquee, órdenes, recursos), Tower Defense, Auto-Battler y Deckbuilder Roguelike/Card Game (Slay the Spire, Balatro). Úsala cuando el usuario pida RPG, JRPG, SRPG, estrategia, RTS, tower defense, auto-battler o juegos de cartas (RPG, turn-based, tactical, RTS, tower defense, deckbuilder, card game).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.1.0"
  category: "genres"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Genre: RPG, Strategy & Cards

Diseña sistemas profundos de **turnos, tácticas en grilla, RTS, Tower Defense, Auto-Battler y Deckbuilders** con la lógica **100% en C# puro testeable en EditMode**.

## Prompts simples que activan esta skill

- "Crea un Deckbuilder roguelike estilo Slay the Spire con mazo, mano, energía y descarte."
- "Implementa un sistema de combate JRPG por turnos ordenado por velocidad."
- "Haz un RTS básico con selección de caja (marquee) y órdenes de mover/atacar."
- "Build a Tower Defense targeting selector (First, Strongest, Closest) in Unity."

## Subgéneros cubiertos y skills core que combina

| Subgénero | Mecánicas distintivas | Skills core a encadenar |
| --- | --- | --- |
| **RPG / JRPG por turnos** | Cola de turnos por velocidad / ATB, stats base + modificadores, debilidades elementales, party | `unity-inventory-and-save` + `unity-dialogue-and-quests` + `unity-ui-and-hud` |
| **Tactical RPG / SRPG** | Grilla cuadrada o hexagonal, rango de movimiento (BFS/A*), puntos de acción (AP), altura/cobertura | `unity-procedural-generation` + `unity-animation-and-rigging` + `unity-ui-and-hud` |
| **RTS (Real-Time Strategy)** | Cámara cenital con pan/zoom, selección *marquee*, grupo de órdenes, economía y *fog of war* | `unity-ai-and-enemies` + `unity-input-and-camera` + `unity-performance-optimization` |
| **Tower Defense / Auto-Battler** | Prioridad de blanco (`First`, `Strongest`, `Closest`), sinergias, oleadas, venta/mejora | `unity-combat-and-gameplay` + `unity-ai-and-enemies` + `unity-ui-and-hud` |
| **Deckbuilder / Card Game** | Ciclo `Draw → Hand → Play → Discard → Reshuffle`, energía por turno, cola de resolución de efectos | `unity-testing-and-debugging` + `unity-ui-and-hud` + `unity-audio-and-juice` |

## Reglas de oro del género

1. **Separa simulación (C# puro) de presentación (Unity)**:
   - Turnos, daño elemental, robo de cartas, economía y pathfinding de grilla viven en clases sin `MonoBehaviour`.
   - Así puedes escribir tests EditMode que simulan 1,000 partidas en segundos.
2. **Usa cola de comandos/eventos para efectos**: en juegos de cartas y JRPG, encola las animaciones de ataque/robo/daño para evitar que 2 cartas simultáneas corrompan el estado.
3. **Economía y balance en `ScriptableObject`**: costes de cartas, tablas elementales, mejoras de torretas y curvas de XP se ajustan en assets, nunca en código.
4. **Legibilidad táctica**: muestra siempre rangos de ataque/movimiento, intención del enemigo (*intent icons* en Deckbuilders), progreso de ruta y tooltips claros.
5. **Determinismo en Deckbuilders y SRPG**: usa `System.Random(seed)` local para barajar (`Fisher-Yates`) y reproducir partidas o errores.

### Anti-patrones prohibidos

- Guardar el mazo/mano directamente como lista de `GameObject` en la escena (el modelo es una lista de DTOs/IDs; la vista reacciona a sus eventos).
- Llamar `Instantiate`/`Destroy` por cada flecha de Tower Defense o cada unidad de RTS.
- Permitir entradas del jugador mientras la fase de resolución de IA o animación está a medio ejecutar.

## Flujo de trabajo paso a paso

1. **Define el modelo de datos** (`CardDataSO`, `UnitStatsSO`, `TowerDataSO` o `SkillDataSO`).
2. **Implementa la máquina de fases** del subgénero (`PlayerTurn → Resolving → EnemyTurn → Victory/Defeat`, o `Prep → Wave`).
3. **Usa las plantillas puras de [references/rpg-strategy-card-subgenres.md](references/rpg-strategy-card-subgenres.md)**:
   - `TurnOrderQueue` (JRPG / SRPG)
   - `DeckCycleModel<TCard>` con *Fisher-Yates shuffle* y rebarajado automático (Deckbuilder)
   - `TargetPrioritySelector` (Tower Defense / Auto-Battler)
   - `MarqueeSelectionUtility` (RTS)
4. **Conecta UI reactiva** (`unity-ui-and-hud`) para mano de cartas, cola de turnos o panel de construcción.
5. **Protege el núcleo con EditMode tests** (`unity-testing-and-debugging`).

## Checklist de verificación

- [ ] La lógica principal (turnos, mazo, prioridades, selección) es C# puro testeable.
- [ ] El barajado usa `System.Random(seed)` y *Fisher-Yates*.
- [ ] Se bloquean acciones duplicadas durante la fase de resolución/turno enemigo.
- [ ] Los parámetros de balance residen en ScriptableObjects.
- [ ] Existe al menos 1 test EditMode de la regla central (ej. rebarajar descarte o prioridad de blanco).

## Referencias

- Implementaciones C# puras (`TurnOrderQueue`, `DeckCycleModel<TCard>`, `TargetPrioritySelector` y `MarqueeSelectionUtility`) en [references/rpg-strategy-card-subgenres.md](references/rpg-strategy-card-subgenres.md).
