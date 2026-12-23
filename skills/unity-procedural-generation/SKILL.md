---
name: unity-procedural-generation
description: >-
  Genera niveles, dungeons BSP, mapas con ruido Perlin/FBM y distribución de props de forma 100% determinista por semilla (seed) en C# puro testeable en EditMode, integrando NavMeshSurface post-generación en Unity 6. Úsala cuando el usuario pida generación procedural, roguelike, dungeons aleatorios, semillas, ruido Perlin o scatter de vegetación/props (procedural generation, BSP dungeon, seed, Perlin noise, roguelike).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.0.0"
  category: "visuals-audio"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Procedural Generation

Crea mundos y dungeons rejugables, **reproducibles por semilla (`seed`)** y libres de salas inaccesibles separando los datos geométricos del instanciado en Unity.

## Prompts simples que activan esta skill

- "Genera dungeons roguelike aleatorios por semilla con salas conectadas."
- "Crea un generador de mapas con ruido Perlin por octavas para biomas."
- "Distribuye árboles, rocas y cofres sin solaparse y reconstruye el NavMesh."
- "Build a deterministic BSP dungeon generator in pure C# testable in EditMode."

## Reglas de oro (Unity 6 + LTS)

1. **Determinismo total por semilla (`int seed`)**:
   - Usa una instancia local `new System.Random(seed)` dentro del generador.
   - **Prohibido** usar `UnityEngine.Random` global dentro de algoritmos que deben ser reproducibles (un script externo puede consumir su secuencia y romper la semilla).
2. **Separación Modelo → Vista**: el algoritmo produce una grilla/estructura en C# puro (`bool[,] walkable`, lista de `RoomRect`) verificable en EditMode; un `MonoBehaviour` aparte instancia Tilemaps o prefabs modulares (`4 m` de `unity-blender-modeling-prep`).
3. **Conectividad garantizada**: toda sala generada en un dungeon debe tener al menos un camino válido desde la sala inicial (pasillos BSP o *flood fill* de verificación).
4. **Spawn seguro del jugador y meta**: coloca al jugador en el centro de la primera sala y el jefe/salida en la sala más lejana (distancia Manhattan/BFS).
5. **Reconstruye `NavMeshSurface` después de generar** (en 3D) y usa `ObjectPool<T>` / un único contenedor raíz para limpiar y regenerar niveles en un clic.

### Anti-patrones prohibidos

- Mezclar `Instantiate(prefab)` dentro de los bucles de `Split()` / `Perlin`.
- Generar 10,000 `GameObject` de suelo individual con `MeshCollider` cuando un Tilemap 2D o mallas agrupadas resuelven el nivel mejor.
- Depender de "esperar suerte" para que el jugador no aparezca encerrado en una pared.

## Flujo de trabajo paso a paso

### Paso 1: Crear `LevelSeedConfigSO`

Define parámetros de diseño (semilla opcional fija o aleatoria, ancho/alto, tamaño mínimo de sala, octavas/escala de ruido, prefabs de suelo/muro/prop) en un `ScriptableObject`.

### Paso 2: Elegir el algoritmo

Consulta las plantillas en [references/procedural-gen-templates.md](references/procedural-gen-templates.md):
- **Dungeon / Roguelike (salas + pasillos)**: `BspDungeonGenerator` (BSP recursivo + conexión por centros garantiza que todas las salas estén unidas).
- **Terrenos / Islas / Biomas**: `PerlinMapGenerator` (ruido fractal por octavas normalizado `0..1` + semilla por offsets).
- **Prop Scatter**: filtra por distancia mínima (`sqrMagnitude`), capa de suelo y probabilidad pesada antes de instanciar props de `unity-ai-3d-assets`.

### Paso 3: Construir la vista y probar conectividad

- Instancia solo lo visible/borde (por ejemplo muros únicamente en celdas adyacentes a suelo libre para reducir draw calls).
- Si usas enemigos con `NavMeshAgent` (`unity-ai-and-enemies`), invoca `navMeshSurface.BuildNavMesh()` tras instanciar el suelo/muros.

### Paso 4: Tests en EditMode

- Test 1: misma `seed` produce **exactamente** la misma matriz de salas/valores.
- Test 2: todas las celdas de suelo son alcanzables desde `StartPosition` (BFS).

## Checklist de verificación

- [ ] Usa `System.Random(seed)` local (no `UnityEngine.Random` global).
- [ ] El algoritmo vive en C# puro sin depender de `MonoBehaviour`.
- [ ] Las salas están conectadas y `StartRoom` / `ExitRoom` siempre son transitables.
- [ ] Se regenera `NavMeshSurface` después de construir la geometría 3D.
- [ ] Incluye al menos un test de determinismo en EditMode.

## Referencias

- Implementaciones C# puras de `LevelSeedConfigSO`, `BspDungeonGenerator` y `PerlinMapGenerator` en [references/procedural-gen-templates.md](references/procedural-gen-templates.md).
