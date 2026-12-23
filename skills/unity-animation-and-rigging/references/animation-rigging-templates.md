# Plantillas de Animación, Blend Trees e IK (Unity 6)

---

## 1. `CharacterAnimatorBridge.cs` (Zero-String Hot Path)

```csharp
using UnityEngine;

namespace Game.Animation
{
    public sealed class CharacterAnimatorBridge : MonoBehaviour
    {
        private static readonly int SpeedHash = Animator.StringToHash("Speed");
        private static readonly int MoveXHash = Animator.StringToHash("MoveX");
        private static readonly int MoveYHash = Animator.StringToHash("MoveY");
        private static readonly int IsGroundedHash = Animator.StringToHash("IsGrounded");
        private static readonly int JumpHash = Animator.StringToHash("Jump");
        private static readonly int AttackHash = Animator.StringToHash("Attack");
        private static readonly int HitHash = Animator.StringToHash("Hit");
        private static readonly int IsDeadHash = Animator.StringToHash("IsDead");

        [SerializeField] private Animator animator;
        [SerializeField, Min(0.01f)] private float speedDampTime = 0.08f;

        private void Awake()
        {
            if (animator == null)
            {
                animator = GetComponentInChildren<Animator>();
            }
        }

        public void SetLocomotion(float normalizedSpeed, bool isGrounded)
        {
            if (animator == null)
            {
                return;
            }

            animator.SetFloat(SpeedHash, normalizedSpeed, speedDampTime, Time.deltaTime);
            animator.SetBool(IsGroundedHash, isGrounded);
        }

        public void SetStrafe(Vector2 localMove, bool isGrounded)
        {
            if (animator == null)
            {
                return;
            }

            animator.SetFloat(MoveXHash, localMove.x, speedDampTime, Time.deltaTime);
            animator.SetFloat(MoveYHash, localMove.y, speedDampTime, Time.deltaTime);
            animator.SetBool(IsGroundedHash, isGrounded);
        }

        public void TriggerJump() => animator?.SetTrigger(JumpHash);
        public void TriggerAttack() => animator?.SetTrigger(AttackHash);
        public void TriggerHit() => animator?.SetTrigger(HitHash);
        public void SetDead(bool dead) => animator?.SetBool(IsDeadHash, dead);
    }
}
```

---

## 2. `FootstepEventRelay.cs` (seguro en hijos con `Animator`)

```csharp
using System;
using UnityEngine;

namespace Game.Animation
{
    /// <summary>
    /// Coloca este componente en el mismo GameObject que el Animator.
    /// Los Animation Events llaman a estos métodos sin acoplar el clip al AudioManager o Combat.
    /// </summary>
    public sealed class FootstepEventRelay : MonoBehaviour
    {
        public event Action Footstep;
        public event Action AttackWindowOpened;
        public event Action AttackWindowClosed;

        public void OnFootstep() => Footstep?.Invoke();
        public void OnAttackWindowOpen() => AttackWindowOpened?.Invoke();
        public void OnAttackWindowClose() => AttackWindowClosed?.Invoke();
    }
}
```

---

## 3. Checklist rápido: Mixamo → Personaje Humanoid (MPFB 2)

1. Descarga de Mixamo:
   - Formato: **`FBX for Unity`**.
   - `Skin`: **`Without Skin`** (si ya tienes tu personaje de MPFB 2 o propio).
   - `Frames per second`: `30` (suficiente y ligero).
2. En Unity, selecciona cada FBX de animación → pestaña **Rig**:
   - `Animation Type`: **`Humanoid`**.
   - `Avatar Definition`: `Create From This Model` (o `Copy From Other Avatar` apuntando al avatar del héroe si comparten esqueleto).
3. Pestaña **Animation**:
   - En `Idle`, `Walk`, `Run`, `Strafe`: marca **`Loop Time`**, **`Bake Into Pose`** en rotación/Y si usas `In-Place`.
   - En `Attack`, `Jump`, `Hit`, `Die`: deja `Loop Time = OFF`.
4. Pulsa **Apply** y asigna los clips al Blend Tree 1D (`Speed`: `0 = Idle`, `0.5 = Walk`, `1.0 = Run`).

---

## 4. Receta de `Animation Rigging` (LookAt de cabeza + IK de mano)

1. Instala `com.unity.animation.rigging` desde Package Manager.
2. En la raíz del personaje (junto al `Animator`), añade el componente **`Rig Builder`**.
3. Crea un hijo vacío llamado `Rig_UpperBody` y añade el componente **`Rig`**. Asígnalo a `Rig Builder → Rig Layers`.
4. Para **mirada hacia objetivo**: añade un hijo `HeadAim` con **`Multi-Aim Constraint`** (`Constrained Object = Head`, `Aim Axis = Z`, `Source Objects = TargetTransform`, peso `0.6–0.8`).
5. Para **mano en agarre de arma**: añade un hijo `LeftHandIK` con **`Two Bone IK Constraint`** (`Root = LeftUpperArm`, `Mid = LeftLowerArm`, `Tip = LeftHand`, `Target = WeaponGripTarget`).
6. En muerte o ragdoll, baja `rig.weight` a `0f` con `Mathf.MoveTowards` para evitar tirones de huesos.
