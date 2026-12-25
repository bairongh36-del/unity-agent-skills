---
name: unity-animation-and-rigging
description: >-
  Configura Animator Controllers limpios en Unity 6 con hashes cacheados (StringToHash), Blend Trees 1D/2D, capas con AvatarMask, Root Motion vs In-Place, Animation Rigging (IK de manos, pies y LookAt) y eventos de animación seguros para rigs MPFB 2 o Mixamo. Úsala cuando el usuario pida animaciones, Animator, Blend Tree, IK, Root Motion, pasos sincronizados o retargeting Humanoid (animation, Animator, Blend Tree, IK, Mixamo, MPFB2).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.2.0"
  category: "gameplay"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Animation and Rigging

Conecta personajes 3D (MPFB 2, Mixamo o personalizados) y sprites 2D a un sistema de animación **responsivo, cero strings en `Update` y fácil de depurar**.

## Prompts simples que activan esta skill

- "Conecta mi controlador de jugador a un Animator con Blend Tree Idle/Walk/Run."
- "Configura retargeting Humanoid de Mixamo en un personaje de MPFB 2."
- "Añade IK de cabeza (LookAt) y mano con Animation Rigging."
- "Create a clean CharacterAnimatorBridge using cached Animator.StringToHash IDs."

## Reglas de oro (Unity 6 + LTS)

1. **Hashes siempre cacheados**: usa `private static readonly int SpeedHash = Animator.StringToHash("Speed");`. Prohibido llamar `animator.SetFloat("Speed", ...)` con strings en `Update()`.
2. **Desacopla gameplay de animación**: `CharacterAnimatorBridge` lee eventos/velocidad del controlador y actualiza el `Animator`; el controlador nunca conoce nombres de estados del Animator.
3. **Elige `In-Place` vs `Root Motion` con intención**:
   - **`In-Place` (recomendado para la mayoría de juegos)**: el `CharacterController` / `Rigidbody` mueve al personaje (respuesta instantánea, fácil de sincronizar en red).
   - **`Root Motion`**: solo para cinemáticas, ataques con *lunge* exacto o juegos tipo *Souls* muy dependientes de la animación.
4. **Capas con `AvatarMask`**: pon locomoción en `Base Layer` y ataques/apuntado/recarga en una capa `UpperBody` con peso suavizado (`Lerp`) para que el personaje pueda correr y atacar a la vez.
5. **Animation Rigging (`com.unity.animation.rigging`)**: coloca `RigBuilder` en el personaje y crea un hijo `Rig` con `MultiAimConstraint` (cabeza/ojos) o `TwoBoneIKConstraint` (manos en arma, pies en suelo).
6. **Eventos de animación seguros**: no hagas `AudioSource` ni daño directo dentro del callback del clip; usa un relay (`FootstepEventRelay`) que emita un evento C# escuchado por `AudioPoolService` o `MeleeHitbox`.

### Anti-patrones prohibidos

- Dejar `Has Exit Time = ON` en transiciones que deberían ser inmediatas (ej. pasar de `Idle` a `Jump` o `Attack`).
- Crear 20 líneas de `if/else` de transiciones de estado cuando un **Blend Tree 1D/2D** resuelve locomoción suavemente.
- Activar `Apply Root Motion` sin implementar `OnAnimatorMove()` cuando un `CharacterController` controla gravedad/colisiones.

## Flujo de trabajo paso a paso

### Paso 1: Verificar rig e importación

- Si el personaje viene de **MPFB 2**, verifica que use `GameEngine` rig o `Mixamo` Unity rig (`unity-mpfb2-characters`).
- Para retargeting: importa los clips de Mixamo (`Without Skin` si ya tienes tu malla) con `Animation Type: Humanoid` y `Loop Time = ON` en Idle/Walk/Run.

### Paso 2: Estructurar el `AnimatorController`

- Parámetros recomendados: `Speed` (Float, damped), `MoveX`/`MoveY` (Float para strafe 2D), `IsGrounded` (Bool), `Jump` (Trigger), `Attack` (Trigger), `Hit` (Trigger), `IsDead` (Bool).
- `Base Layer`: Blend Tree de locomoción + estados `Jump`, `Fall`, `Land`, `Die`.
- `UpperBody Layer` (opcional): `AvatarMask` de cintura para arriba para combate o recarga.

### Paso 3: Conectar `CharacterAnimatorBridge` y `FootstepEventRelay`

Usa las plantillas en [references/animation-rigging-templates.md](references/animation-rigging-templates.md).

### Paso 4: Añadir IK con Animation Rigging (opcional)

- Añade `RigBuilder` y un `Rig` hijo.
- Ajusta pesos (`rig.weight`) suavemente para apagar el IK al morir, caer o reproducir cinemáticas.

### Paso 5: Compatibilidad con **MPFB 2 AI Edition** (facial y ropa modular)

- **Huesos faciales (*AI Headshot CPU*)**: en `Rig → Configure... → Head`, verifica `LeftEye`, `RightEye` y `Jaw` en verde; evita animar simultáneamente hueso y *blendshape* (`Visemes`) para la misma expresión facial.
- **Ropa modular (*AI Wearable Outfit System*)**: cuando las prendas se exporten como `SkinnedMeshRenderer` separados compartiendo el mismo `Armature`, usa `ModularOutfitBinder` para remapear huesos en runtime sin duplicar esqueletos ni animators.

## Checklist de verificación

- [ ] Todos los parámetros del `Animator` usan `Animator.StringToHash` cacheado.
- [ ] Transiciones de acción (`Jump`, `Attack`, `Hit`) tienen `Has Exit Time = OFF`.
- [ ] Clips de locomoción (`Idle`, `Walk`, `Run`) tienen `Loop Time = ON`.
- [ ] Se definió claramente `In-Place` vs `Root Motion`.
- [ ] Los eventos de animación (`OnFootstep`, `OnAttackHitStart`) pasan por un relay desacoplado.
- [ ] Si usa **MPFB 2 AI Edition**: huesos `LeftEye`/`RightEye`/`Jaw` verificados sin conflicto con *Visemes* y prendas modulares enlazadas con `ModularOutfitBinder`.

## Referencias

- Código C# completo de `CharacterAnimatorBridge`, `FootstepEventRelay`, `ModularOutfitBinder` y checklist de *Humanoid Retargeting* + *Animation Rigging* en [references/animation-rigging-templates.md](references/animation-rigging-templates.md).
