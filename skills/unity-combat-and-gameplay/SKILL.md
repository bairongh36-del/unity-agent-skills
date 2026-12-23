---
name: unity-combat-and-gameplay
description: >-
  Diseña sistemas de combate y gameplay desacoplados en Unity con interfaces IDamageable e IInteractable, HealthComponent con i-frames, detección Hitbox/Hurtbox sin allocaciones (NonAlloc) y ObjectPool<T> para proyectiles. Úsala cuando el usuario pida vida, daño, ataques cuerpo a cuerpo, disparos, combos, interacciones o pooling (combat, health, damage, hitbox, projectiles, object pool).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "gameplay"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Combat and Gameplay

Construye combates responsivos y extensibles donde **jugador, enemigos, barriles explosivos y jefes** comparten los mismos contratos de daño e interacción.

## Prompts simples que activan esta skill

- "Añade un sistema de vida, daño e invulnerabilidad temporal (i-frames)."
- "Crea un ataque cuerpo a cuerpo con hitbox y empuje (knockback)."
- "Implementa disparos con ObjectPool para no generar basura en memoria."
- "Build decoupled IDamageable and IInteractable gameplay systems."

## Reglas de oro (Unity 6 + LTS)

1. **Contratos antes que clases concretas**: todo ataque habla con `IDamageable` usando un `struct DamageInfo` (cantidad, punto de impacto, dirección de knockback, fuente). Nunca escribas `if (other.TryGetComponent<Enemy>...)`.
2. **Interacciones unificadas**: puertas, cofres, NPCs y palancas implementan `IInteractable`.
3. **Proyectiles siempre con `UnityEngine.Pool.ObjectPool<T>`**: prohibido hacer `Instantiate` y `Destroy` en cada disparo o ráfaga.
4. **Detección por capas + APIs `NonAlloc`**:
   - Configura la *Physics Collision Matrix* (`PlayerHitbox` solo colisiona con `EnemyHurtbox`, etc.).
   - Usa un array buffer pre-asignado (`Collider[] hitBuffer = new Collider[16]`) con `Physics.OverlapSphereNonAlloc` o `ContactFilter2D` + `Physics2D.OverlapCircle`.
5. **Un golpe = una vez por blanco**: en ataques melee, mantén un `HashSet<int>` de `InstanceID` golpeados durante la ventana activa y límpialo al iniciar cada swing.
6. **Eventos para feedback**: `HealthComponent` solo cambia la vida y emite `Damaged`, `Healed` y `Died`; la UI, el sonido y los shaders escuchan esos eventos.

### Anti-patrones prohibidos

- Hacer `Destroy(gameObject)` dentro de `TakeDamage` sin dejar que `Died` dispare VFX, sonido o drop de loot.
- Permitir daño infinito por frame al mantenerse tocando un pincho o enemigo (usa `invulnerabilityDuration` / i-frames).
- Usar `CompareTag` como único filtro de colisión cuando existen *LayerMasks* compilados como enteros.
- Olvidar reiniciar velocidad, timers y estado `isReleased` al devolver un proyectil al `ObjectPool`.

## Flujo de trabajo paso a paso

### Paso 1: Definir contratos en `Game.Combat`

Crea en `Assets/_Project/Scripts/Runtime/Combat/`:
- `DamageInfo` (`readonly struct`).
- `IDamageable` (`bool ApplyDamage(in DamageInfo info)`).
- `IInteractable` (`string Prompt { get; }`, `void Interact(GameObject interactor)`).

### Paso 2: Implementar `HealthComponent`

- Campos `[SerializeField]`: `maxHealth`, `invulnerabilityDuration`.
- Propiedades de solo lectura: `CurrentHealth`, `MaxHealth`, `Normalized`, `IsDead`, `IsInvulnerable`.
- Métodos: `ApplyDamage(in DamageInfo)`, `Heal(float)`, `ResetHealth()`.
- Eventos: `event Action<float, float> HealthChanged` (actual, máxima), `event Action<DamageInfo> Damaged`, `event Action Died`.

### Paso 3: Implementar ataque melee o proyectiles

Consulta [references/combat-interfaces.md](references/combat-interfaces.md):
- **Melee**: `MeleeHitbox` con ventana `BeginSwing()` / `EndSwing()`, buffer pre-asignado y `HashSet<int>` para no golpear dos veces al mismo objetivo en un solo tajo.
- **Ranged**: `Projectile` + `ProjectilePool` respaldado por `UnityEngine.Pool.ObjectPool<Projectile>` con `defaultCapacity`, `maxSize`, liberación por impacto o por `lifetime`.

### Paso 4: Integrar feedback y combos (opcional)

- Para combos de 2–3 golpes: usa un contador `comboStep` con una ventana de cancelación breve y un timer de reinicio.
- Dispara `hitstop` y `screen shake` desde el listener de `Damaged` (`unity-audio-and-juice` y `unity-input-and-camera`).

### Paso 5: Verificar casos límite

- ¿Qué ocurre si dos proyectiles matan al mismo enemigo en el mismo frame? (`if (IsDead) return false;` evita doble muerte y doble loot.)
- ¿Se devuelve un proyectil al pool exactamente una vez? (Protege con `bool activeInPool`.)

## Checklist de verificación

- [ ] `DamageInfo` y `IDamageable` eliminan dependencias directas entre jugador y enemigos.
- [ ] `HealthComponent` maneja i-frames, doble muerte y reinicio limpio.
- [ ] Proyectiles usan `UnityEngine.Pool.ObjectPool<T>` y limpian estado en `OnGet`/`OnRelease`.
- [ ] Detección melee usa `LayerMask` + `NonAlloc` y evita doble impacto por swing.
- [ ] Existe `OnDrawGizmosSelected` para visualizar el radio/alcance del golpe.

## Referencias

- Implementaciones C# completas de `DamageInfo`, `IDamageable`, `IInteractable`, `HealthComponent`, `MeleeHitbox` y `ProjectilePool` en [references/combat-interfaces.md](references/combat-interfaces.md).
