---
name: unity-ai-and-enemies
description: >-
  Implementa IA de enemigos modular en Unity con Máquina de Estados Finita (FSM) en C# puro, navegación NavMesh (com.unity.ai.navigation), sensores de visión sin allocaciones y WaveSpawner por ScriptableObject. Úsala cuando el usuario pida enemigos, patrulla, persecución, visión, oleadas o jefes (enemy AI, FSM, NavMesh, wave spawner, stealth vision).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "gameplay"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity AI and Enemies

Crea enemigos predecibles, legibles para el jugador y fáciles de ampliar con una **FSM modular** en lugar de `switch` gigantes dentro de `Update`.

## Prompts simples que activan esta skill

- "Crea enemigos que patrullen, detecten al jugador por visión y lo persigan."
- "Configura NavMesh y un enemigo cuerpo a cuerpo en Unity 6."
- "Implementa un sistema de oleadas configurable por ScriptableObject."
- "Build a modular FSM enemy brain with gizmos for sight cone and attack range."

## Reglas de oro (Unity 6 + LTS)

1. **FSM en clases C# puras (`IState` + `StateMachine`)**: cada estado (`PatrolState`, `ChaseState`, `AttackState`) tiene `Enter()`, `Tick(float dt)` y `Exit()`.
2. **Navegación moderna**: usa el paquete `com.unity.ai.navigation` (`NavMeshSurface` en el suelo + `NavMeshAgent` en enemigos). Verifica siempre `agent.isOnNavMesh` antes de llamar `SetDestination`.
3. **No recalcules rutas cada frame**: actualiza `agent.SetDestination(...)` con un intervalo (`repathInterval = 0.2f – 0.35f`) o solo si el objetivo se movió más de cierto umbral.
4. **Sensores baratos y sin allocaciones**: usa `Physics.OverlapSphereNonAlloc` (o comparación directa de distancia al `Transform` del jugador si solo hay 1 jugador) + ángulo (`Vector3.Dot`) + `Physics.Raycast` de línea de visión.
5. **Telegrafía justa**: todo ataque enemigo debe tener una fase de *windup* (aviso visual/sonoro) antes del impacto real para que el jugador pueda esquivar.
6. **Gizmos siempre visibles**: dibuja el radio de detección, el cono de visión y el rango de ataque en `OnDrawGizmosSelected()`.

### Anti-patrones prohibidos

- Poner toda la IA de todos los enemigos en un solo `switch (state)` de 400 líneas dentro de `Update()`.
- Llamar `GameObject.FindWithTag("Player")` dentro del `Update()` de cada enemigo.
- Llamar `agent.SetDestination` en `Update()` cuando hay 50+ enemigos simultáneos.
- Olvidar desactivar `NavMeshAgent` y colisiones cuando el enemigo muere.

## Flujo de trabajo paso a paso

### Paso 1: Verificar `com.unity.ai.navigation` (si es 3D)

- Revisa `Packages/manifest.json`. Si el proyecto es **2D**, usa movimiento por waypoints o steering simple en `Rigidbody2D` en lugar de `NavMeshAgent`.
- Si es **3D**, asegura un `NavMeshSurface` en la escena y recuerda indicar (o ejecutar en el Editor script) `surface.BuildNavMesh()`.

### Paso 2: Crear `IState`, `StateMachine` y `EnemyConfigSO`

Usa las plantillas en [references/enemy-fsm-templates.md](references/enemy-fsm-templates.md):
- `EnemyConfigSO`: `sightRange`, `sightAngle`, `attackRange`, `attackCooldown`, `moveSpeed`, `chaseSpeed`, `damage`, `repathInterval`.

### Paso 3: Crear el sensor de visión (`VisionSensor`)

- Evalúa distancia al cuadrado (`sqrMagnitude` evita `Mathf.Sqrt`).
- Evalúa ángulo mediante producto escalar (`Vector3.Dot(forward, dirToTarget) >= cosHalfAngle`).
- Confirma línea de visión con `Physics.Raycast` filtrando únicamente la capa de obstáculos.

### Paso 4: Construir los estados y `EnemyBrain`

- **`PatrolState`**: recorre waypoints cíclicos; cambia a `ChaseState` si detecta al jugador.
- **`ChaseState`**: actualiza `SetDestination` cada `repathInterval`; entra a `AttackState` dentro de `attackRange`, o vuelve a `PatrolState` si pierde al jugador tras `loseSightDelay`.
- **`AttackState`**: detiene al agente, gira suavemente hacia el jugador, espera `windup`, aplica daño vía `IDamageable` y respeta `attackCooldown`.
- **`EnemyBrain`**: conecta `HealthComponent.Died` para detener la FSM, desactivar `NavMeshAgent`/`Collider` y notificar al `WaveSpawner`.

### Paso 5: Añadir `WaveSpawner` (opcional)

- Define `WaveConfigSO` (lista de entradas: prefab, cantidad, intervalo de spawn).
- Mantiene un contador de enemigos vivos escuchando el evento de muerte; cuando llega a 0, avanza a la siguiente oleada o emite `AllWavesCleared`.

## Checklist de verificación

- [ ] Cada comportamiento de IA está encapsulado en su propia clase `IState`.
- [ ] `SetDestination` se limita con `repathInterval` y verifica `agent.isOnNavMesh`.
- [ ] El daño al jugador se aplica mediante `IDamageable` con fase de aviso (*windup*).
- [ ] Los sensores usan `sqrMagnitude`, `Vector3.Dot` y `NonAlloc` / referencia directa.
- [ ] `OnDrawGizmosSelected` dibuja el cono de visión y el rango de ataque.

## Referencias

- Implementaciones C# completas de `IState`, `StateMachine`, `EnemyConfigSO`, `VisionSensor`, `EnemyBrain` y estados en [references/enemy-fsm-templates.md](references/enemy-fsm-templates.md).
