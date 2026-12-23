---
name: unity-genre-horror-stealth-narrative
description: >-
  Guía la arquitectura de juegos de terror, sigilo y narrativa en Unity 6: Survival Horror (escasez, inventario limitado, salas seguras), Psychological/FPS Horror (linterna/batería, cordura, audio 3D), Stealth (ruido + cono de visión, estados Unaware/Suspicious/Alert), Walking Sim/Escape Room/Point & Click y Visual Novel (story flags, skip/auto/log). Úsala cuando el usuario pida terror, horror, sigilo, stealth, escape room, aventura o novela visual (horror, stealth, adventure, escape room, visual novel).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.1.0"
  category: "genres"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Genre: Horror, Stealth & Narrative

Construye experiencias de **tensión, infiltración, misterio e historia interactiva** en Unity 6 donde el ritmo, el sonido 3D y las banderas narrativas importan tanto como el combate.

## Prompts simples que activan esta skill

- "Crea un juego de terror en primera persona con linterna, batería y audio 3D ambiental."
- "Implementa un sistema de sigilo donde los enemigos detecten ruido y visión gradualmente."
- "Haz una novela visual con retratos, decisiones ramificadas, skip y story flags persistentes."
- "Build a survival horror safe room or escape room inspection loop."

## Subgéneros cubiertos y skills core que combina

| Subgénero | Mecánicas distintivas | Skills core a encadenar |
| --- | --- | --- |
| **Survival Horror** | Munición escasa, inventario limitado por slots, enemigos difíciles, salas seguras con guardado | `unity-inventory-and-save` + `unity-combat-and-gameplay` + `unity-level-design-and-lighting` |
| **Psychological / FPS Horror** | Linterna con batería recargable, medidor de tensión/cordura, audio 3D espacial, iluminación oscura APV | `unity-mpfb2-characters` + `unity-audio-and-juice` + `unity-level-design-and-lighting` |
| **Stealth / Infiltración** | Medidor de sospecha (`0..1`), ruido por superficie (`NoiseEventBus`), escondites, `Unaware → Suspicious → Alert` | `unity-ai-and-enemies` + `unity-player-controller` + `unity-ui-and-hud` |
| **Adventure / Walking Sim / Escape Room / Point & Click** | Inspección de objetos 3D (`IInteractable`), inventario de pistas/llaves, puzles secuenciales | `unity-dialogue-and-quests` + `unity-input-and-camera` + `unity-inventory-and-save` |
| **Visual Novel / Interactive Fiction** | Retratos y expresiones, **Story Flags** persistentes, historial (log), *auto-advance* y *skip* | `unity-dialogue-and-quests` + `unity-localization-and-accessibility` + `unity-ui-and-hud` |

## Reglas de oro del género

1. **En Horror, el sonido es el 50% del miedo**: usa `spatialBlend = 1.0`, oclusión simple y silencio táctico antes de un evento clave (`AudioPoolService`).
2. **En Stealth, la detección debe ser gradual y justa**: nunca pases de `0` a "Game Over instantáneo" al cruzar un píxel; usa `StealthAwarenessMeter` (`0..1` con *fill* y *decay*) y feedback visual/sonoro claro.
3. **Narrativa y Escape Rooms = `StoryFlagsStore`**: guarda decisiones, puertas abiertas y pistas vistas como strings estables en `ISaveable` para evitar contradicciones al cargar partida.
4. **Iluminación legible incluso en oscuridad**: en horror usa luz ambiental mínima y contraste focal (linterna, salida de emergencia, reflejos) para que el jugador no se pierda contra paredes negras.
5. **Visual Novel accesible**: incluye siempre velocidad de texto instantánea/rápida, botón *Skip* (solo ya leído si aplica) y *Backlog*.

### Anti-patrones prohibidos

- Hacer *jumpscares* aleatorios sin preparación sonora ni espacio seguro entre picos de tensión.
- Hacer que los enemigos en sigilo detecten a través de paredes sólidas (valida línea de visión con `Physics.Raycast` usando `occlusionMask`).
- Guardar booleanos narrativos dispersos en 15 `MonoBehaviour` distintos que se pierden al cambiar de escena.

## Flujo de trabajo paso a paso

1. **Elige el subgénero** y su nivel de realismo (ej. `unity-mpfb2-characters` + HDRP SSS para terror psicológico realista).
2. **Implementa el componente diferencial** desde [references/horror-stealth-narrative-subgenres.md](references/horror-stealth-narrative-subgenres.md):
   - Terror → `FlashlightBatteryController`.
   - Sigilo → `NoiseEventBus` + `StealthAwarenessMeter`.
   - Narrativa / Escape Room → `StoryFlagsStore` (`ISaveable`).
3. **Configura luz y atmósfera** con `unity-level-design-and-lighting` (preset *Dungeon / Interior Oscuro*, APV y niebla suave).
4. **Añade subtítulos y accesibilidad** con `unity-localization-and-accessibility` (crucial en terror/narrativa con audio diegético).
5. **Verifica el ritmo**: comprueba transiciones tensión → alivio (sala segura) y carga/guardado de banderas narrativas.

## Checklist de verificación

- [ ] En Stealth, la detección es progresiva (`0..1`) y respeta paredes (`occlusionMask`).
- [ ] En Horror, la linterna/tensión y el audio espacial 3D trabajan juntos sin dejar la pantalla ilegible.
- [ ] Las banderas narrativas (`StoryFlagsStore`) implementan `ISaveable` con IDs estables.
- [ ] Se consideró accesibilidad (subtítulos, reducción de flashes y ajuste de brillo).
- [ ] En Visual Novel existen controles básicos (`Advance`, `Skip`, `Log`).

## Referencias

- Plantillas C# (`NoiseEventBus`, `FlashlightBatteryController`, `StealthAwarenessMeter` y `StoryFlagsStore`) en [references/horror-stealth-narrative-subgenres.md](references/horror-stealth-narrative-subgenres.md).
