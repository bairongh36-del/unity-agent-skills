# PROMPTS.md — Recetario de Prompts Simples para Unity + Géneros + Pipeline 3D

No necesitas escribir párrafos largos. Con las **30 skills** instaladas (ver mapa completo de **45+ géneros y subgéneros** en [`GENRES.md`](GENRES.md)), una sola frase clara activa las reglas del género, el pipeline 3D y las validaciones correctas.

## La fórmula de 1 línea

```text
[Acción] + [Género/Subgénero, asset o sistema] + [2 detalles clave]
```

---

## Receta 1: Platformer 2D / Metroidvania en 5 prompts

1. *"Crea un Metroidvania 2D en Unity 6 con salto responsivo, coyote time y doble salto desbloqueable."*
2. *"Añade `AbilityUnlocks` con `PlayerAbilityFlags` y una puerta que solo se abra con `DoubleJump`."*
3. *"Genera un menú `Tools/GameSetup/Build Vertical Slice` que cree los prefabs, salas conectadas, cámara Cinemachine con límites y registre la escena."*
4. *"Agrega HUD en UI Toolkit, pausa con mando/teclado, `SoundCueSO` con pool y hit-flash + squash & stretch."*
5. *"Agrega tests EditMode para checkpoint/habilidades y un `BuildAutomation.cs` para PC y WebGL."*

---

## Receta 2: Survivors-like / Roguelike Top-Down 2D en 5 prompts

1. *"Planifica un Survivors-like / roguelike top-down 2D en Unity 6 con dungeons por semilla, oleadas y game over rápido."*
2. *"Crea `BspDungeonGenerator` determinista por semilla en C# puro y test de conectividad en EditMode."*
3. *"Implementa movimiento top-down con dash e i-frames, `HealthComponent` y proyectiles con `ObjectPool<T>`."*
4. *"Crea una FSM modular para enemigos, `WaveSpawner` y `UpgradeDraftPool` ponderado (1 de 3 mejoras sin duplicados)."*
5. *"Optimiza spawns/colisiones (`NonAlloc`), añade screen shake y shader URP de dissolve al morir."*

---

## Receta 3: Soulslike / Acción 3D en Tercera Persona (TPS) en 5 prompts

1. *"Crea el MVP de un Soulslike 3D en Unity 6 URP con combate cuerpo a cuerpo y una arena con 2 enemigos."*
2. *"Configura `InputReaderSO` con teclado/mando, cámara orbital Cinemachine 3, `StaminaSystem` y `LockOnTargetFinder`."*
3. *"Implementa `MeleeHitbox3D` (`OverlapSphereNonAlloc`), `BossPhaseDriver`, `IDamageable` y enemigos con `NavMeshAgent`."*
4. *"Crea un Editor builder para armar la arena 3D, iluminación con APV y `Global Volume` ACES + hitstop."*
5. *"Añade guardado JSON atómico, `.gitignore` + Git LFS y workflow de GitHub Actions."*

---

## Receta 4: Juego / Humano AAA (MPFB 2 AI Edition + Blender MCP + Tripo/Meshy) en 6 prompts

1. **Humano AAA (prompt mínimo)**: *"Crea un humano para un juego AAA."* *(o con foto: *"Crea un doble digital desde esta foto con AI Headshot CPU y cabello 3D para Unity 6."`)*
2. **Personajes y ropa IA vía *Wrap* + *Outfit***: *"Convierte este GLB de Tripo/Meshy con **AI Character Wrap** y adapta su armadura con **AI Wearable Outfit** (sin clipping)."*
3. **Props y entorno vía IA + CC0**: *"Genera con **Tripo/Meshy** (o busca CC0 en Poly Haven vía Blender MCP) 3 props medievales game-ready sin sombras horneadas."*
4. **Limpieza y LODs en Blender**: *"Limpia los props estáticos en Blender con `bpy`: escala en metros, pivote en la base, máximo 6,000 triángulos y genera `LOD0/LOD1/LOD2` + `_Collider`."*
5. **Importación automática en Unity 6**: *"Exporta el personaje (`Export Copy` + texturas baked en PNG) y props a Unity 6 (FBX/GLB) y crea un `AssetPostprocessor` para `Humanoid`, `Lightmap UVs` y colliders."*
6. **Animaciones, iluminación y polish**: *"Conecta mi personaje a Blend Trees (`Mixamo` retarget), `LookAt` IK, `ModularOutfitBinder` (si la ropa es intercambiable) e iluminación **APV** + piel URP/HDRP SSS."*

---

## Prompts rápidos por género y tarea

| Género / Tarea | Prompt listo para copiar |
| --- | --- |
| **Metroidvania** | `"Crea un Metroidvania 2D con ability gates (bitmask) y guardado de salas descubiertas."` |
| **Soulslike** | `"Implementa stamina con regen retardada, dodge roll con i-frames y LockOnTargetFinder."` |
| **Survivors-like / Bullet Hell** | `"Crea un Bullet Hell con patrones radiales reciclados o un Survivors-like con draft 1 de 3."` |
| **Deckbuilder (*Slay the Spire*)** | `"Implementa DeckCycleModel en C# puro con Draw, Hand, Discard y rebarajado Fisher-Yates."` |
| **Survival Horror / FPS Horror** | `"Haz un FPS Horror con linterna/batería, audio 3D espacial e iluminación oscura APV."` |
| **Stealth / Infiltración** | `"Implementa NoiseEventBus y StealthAwarenessMeter gradual (Unaware → Suspicious → Alert)."` |
| **Survival / Crafting** | `"Crea SurvivalVitalsModel (hambre/sed) y CraftingService con validación atómica de recetas."` |
| **Farming / Cozy Sim** | `"Implementa DayNightCalendarClock con estaciones y parcelas CropPlotModel regables."` |
| **Racing Arcade / Drift** | `"Crea ArcadeVehicleController con drift controlable y LapCheckpointTracker anti-atajos."` |
| **Rhythm / Musical** | `"Construye DspRhythmConductor con AudioSettings.dspTime y ventanas Perfect/Great/Good/Miss."` |
| **Puzzle (Sokoban / Match-3)** | `"Crea un puzle en grilla con Undo/Redo usando Command Pattern y tests EditMode."` |
| **Humano AAA (prompt mínimo)** | `"Crea un humano para un juego AAA."` |
| **Doble digital desde foto (CPU)** | `"Crea un personaje realista desde esta foto con AI Headshot CPU y cabello 3D para Unity 6."` |
| **Personaje / Ropa IA riggeada** | `"Convierte este GLB de Tripo/Meshy con AI Character Wrap y adapta su armadura con AI Wearable Outfit."` |
| **Multijugador NGO 2.x** | `"Sincroniza vida y daño con autoridad de servidor usando Netcode 2 (NetworkVariable y [Rpc(SendTo.Server)])."` |
| **CI/CD y Release** | `"Añade BuildAutomation.cs para Android AAB y PC, más un workflow game-ci en GitHub Actions."` |

---

## Consejo para agentes web (ChatGPT / Claude.ai / Gemini Web)

Como el repositorio es público, puedes compartir directamente el enlace del archivo `skills/<nombre>/SKILL.md` que necesites o copiar su contenido al inicio de tu conversación.
