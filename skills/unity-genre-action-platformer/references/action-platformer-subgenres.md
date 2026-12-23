# Plantillas de Acción y Plataformas por Subgénero (Unity 6)

---

## 1. Metroidvania: `AbilityGateFlags` (bitmask persistente)

```csharp
using System;
using UnityEngine;

namespace Game.Genres.ActionPlatformer
{
    [Flags]
    public enum PlayerAbilityFlags
    {
        None = 0,
        DoubleJump = 1 << 0,
        AirDash = 1 << 1,
        WallJump = 1 << 2,
        HeavySlam = 1 << 3,
        Grapple = 1 << 4
    }

    public sealed class AbilityUnlocks : MonoBehaviour
    {
        [SerializeField] private PlayerAbilityFlags unlockedAbilities;

        public PlayerAbilityFlags Unlocked => unlockedAbilities;
        public event Action<PlayerAbilityFlags> AbilitiesChanged;

        public bool Has(PlayerAbilityFlags required)
        {
            return (unlockedAbilities & required) == required;
        }

        public void Unlock(PlayerAbilityFlags ability)
        {
            if (Has(ability))
            {
                return;
            }

            unlockedAbilities |= ability;
            AbilitiesChanged?.Invoke(unlockedAbilities);
        }

        public int ExportMask() => (int)unlockedAbilities;

        public void RestoreMask(int mask)
        {
            unlockedAbilities = (PlayerAbilityFlags)mask;
            AbilitiesChanged?.Invoke(unlockedAbilities);
        }
    }
}
```

---

## 2. Soulslike: `StaminaSystem.cs` (coste + delay de regeneración)

```csharp
using System;
using UnityEngine;

namespace Game.Genres.ActionPlatformer
{
    public sealed class StaminaSystem : MonoBehaviour
    {
        [SerializeField, Min(1f)] private float maxStamina = 100f;
        [SerializeField, Min(1f)] private float regenPerSecond = 28f;
        [SerializeField, Min(0f)] private float regenDelaySeconds = 0.85f;

        private float currentStamina;
        private float regenResumeTime;

        public float Current => currentStamina;
        public float Max => maxStamina;
        public float Normalized => maxStamina > 0f ? currentStamina / maxStamina : 0f;

        public event Action<float, float> StaminaChanged;

        private void Awake()
        {
            currentStamina = maxStamina;
        }

        private void Update()
        {
            if (currentStamina >= maxStamina || Time.time < regenResumeTime)
            {
                return;
            }

            currentStamina = Mathf.Min(maxStamina, currentStamina + regenPerSecond * Time.deltaTime);
            StaminaChanged?.Invoke(currentStamina, maxStamina);
        }

        public bool TryConsume(float amount)
        {
            if (amount <= 0f)
            {
                return true;
            }

            if (currentStamina < amount)
            {
                return false;
            }

            currentStamina -= amount;
            regenResumeTime = Time.time + regenDelaySeconds;
            StaminaChanged?.Invoke(currentStamina, maxStamina);
            return true;
        }

        public void RestoreFull()
        {
            currentStamina = maxStamina;
            regenResumeTime = 0f;
            StaminaChanged?.Invoke(currentStamina, maxStamina);
        }
    }
}
```

---

## 3. Soulslike / Hack & Slash: `LockOnTargetFinder.cs` (Zero-Alloc)

```csharp
using UnityEngine;

namespace Game.Genres.ActionPlatformer
{
    public sealed class LockOnTargetFinder : MonoBehaviour
    {
        [SerializeField, Min(1f)] private float maxRange = 18f;
        [SerializeField, Range(20f, 180f)] private float coneAngleDegrees = 90f;
        [SerializeField] private LayerMask targetLayers;

        private readonly Collider[] buffer = new Collider[24];
        public Transform CurrentTarget { get; private set; }

        public Transform ToggleLockOn(Transform cameraTransform)
        {
            if (CurrentTarget != null)
            {
                CurrentTarget = null;
                return null;
            }

            CurrentTarget = FindBestTarget(cameraTransform);
            return CurrentTarget;
        }

        public Transform FindBestTarget(Transform cameraTransform)
        {
            if (cameraTransform == null)
            {
                return null;
            }

            int count = Physics.OverlapSphereNonAlloc(transform.position, maxRange, buffer, targetLayers);
            float cosHalf = Mathf.Cos(coneAngleDegrees * 0.5f * Mathf.Deg2Rad);
            float bestScore = float.MaxValue;
            Transform best = null;

            for (int i = 0; i < count; i++)
            {
                Collider col = buffer[i];
                if (col == null) continue;

                Vector3 toTarget = col.transform.position - cameraTransform.position;
                float sqrDist = toTarget.sqrMagnitude;
                if (sqrDist < 0.01f) continue;

                float dot = Vector3.Dot(cameraTransform.forward, toTarget.normalized);
                if (dot < cosHalf) continue;

                // Combina cercanía y alineación al centro de la cámara.
                float score = sqrDist * (2f - dot);
                if (score < bestScore)
                {
                    bestScore = score;
                    best = col.transform;
                }
            }

            return best;
        }
    }
}
```

---

## 4. Boss fights: `BossPhaseDriver.cs`

```csharp
using System;
using Game.Combat;
using UnityEngine;

namespace Game.Genres.ActionPlatformer
{
    [RequireComponent(typeof(HealthComponent))]
    public sealed class BossPhaseDriver : MonoBehaviour
    {
        [Tooltip("Umbrales descendentes de vida normalizada (ej. 0.66, 0.33).")]
        [SerializeField] private float[] phaseThresholds = { 0.66f, 0.33f };

        private HealthComponent health;
        public int CurrentPhase { get; private set; } = 1;
        public event Action<int> PhaseChanged;

        private void Awake()
        {
            health = GetComponent<HealthComponent>();
        }

        private void OnEnable() => health.HealthChanged += HandleHealthChanged;
        private void OnDisable() => health.HealthChanged -= HandleHealthChanged;

        private void HandleHealthChanged(float current, float max)
        {
            if (max <= 0f || phaseThresholds == null)
            {
                return;
            }

            float normalized = current / max;
            int nextPhase = 1;
            for (int i = 0; i < phaseThresholds.Length; i++)
            {
                if (normalized <= phaseThresholds[i])
                {
                    nextPhase = i + 2;
                }
            }

            if (nextPhase > CurrentPhase)
            {
                CurrentPhase = nextPhase;
                PhaseChanged?.Invoke(CurrentPhase);
            }
        }
    }
}
```
