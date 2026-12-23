# Contratos e Implementaciones de Combate (Unity 6)

---

## 1. Contratos desacoplados (`CombatContracts.cs`)

```csharp
using UnityEngine;

namespace Game.Combat
{
    public readonly struct DamageInfo
    {
        public readonly float Amount;
        public readonly Vector3 HitPoint;
        public readonly Vector3 KnockbackDirection;
        public readonly float KnockbackForce;
        public readonly GameObject Instigator;

        public DamageInfo(
            float amount,
            Vector3 hitPoint,
            Vector3 knockbackDirection,
            float knockbackForce,
            GameObject instigator)
        {
            Amount = Mathf.Max(0f, amount);
            HitPoint = hitPoint;
            KnockbackDirection = knockbackDirection.sqrMagnitude > 0.0001f
                ? knockbackDirection.normalized
                : Vector3.zero;
            KnockbackForce = knockbackForce;
            Instigator = instigator;
        }
    }

    public interface IDamageable
    {
        bool IsDead { get; }
        bool ApplyDamage(in DamageInfo damage);
    }

    public interface IInteractable
    {
        string InteractionPrompt { get; }
        bool CanInteract(GameObject interactor);
        void Interact(GameObject interactor);
    }
}
```

---

## 2. `HealthComponent.cs`

```csharp
using System;
using UnityEngine;

namespace Game.Combat
{
    public sealed class HealthComponent : MonoBehaviour, IDamageable
    {
        [SerializeField, Min(1f)] private float maxHealth = 100f;
        [SerializeField, Min(0f)] private float invulnerabilityDuration = 0.25f;

        private float currentHealth;
        private float invulnerableUntil;

        public float CurrentHealth => currentHealth;
        public float MaxHealth => maxHealth;
        public float Normalized => maxHealth > 0f ? currentHealth / maxHealth : 0f;
        public bool IsDead => currentHealth <= 0f;
        public bool IsInvulnerable => Time.time < invulnerableUntil;

        public event Action<float, float> HealthChanged;
        public event Action<DamageInfo> Damaged;
        public event Action Died;

        private void Awake()
        {
            currentHealth = maxHealth;
        }

        private void Start()
        {
            HealthChanged?.Invoke(currentHealth, maxHealth);
        }

        public bool ApplyDamage(in DamageInfo damage)
        {
            if (IsDead || IsInvulnerable || damage.Amount <= 0f)
            {
                return false;
            }

            currentHealth = Mathf.Max(0f, currentHealth - damage.Amount);
            invulnerableUntil = Time.time + invulnerabilityDuration;

            Damaged?.Invoke(damage);
            HealthChanged?.Invoke(currentHealth, maxHealth);

            if (IsDead)
            {
                Died?.Invoke();
            }

            return true;
        }

        public void Heal(float amount)
        {
            if (IsDead || amount <= 0f)
            {
                return;
            }

            currentHealth = Mathf.Min(maxHealth, currentHealth + amount);
            HealthChanged?.Invoke(currentHealth, maxHealth);
        }

        public void ResetHealth()
        {
            currentHealth = maxHealth;
            invulnerableUntil = 0f;
            HealthChanged?.Invoke(currentHealth, maxHealth);
        }
    }
}
```

---

## 3. `MeleeHitbox3D.cs` (`OverlapSphereNonAlloc` + anti doble golpe)

```csharp
using System.Collections.Generic;
using UnityEngine;

namespace Game.Combat
{
    public sealed class MeleeHitbox3D : MonoBehaviour
    {
        [SerializeField] private Transform hitOrigin;
        [SerializeField, Min(0.1f)] private float radius = 1.15f;
        [SerializeField, Min(1f)] private float damageAmount = 25f;
        [SerializeField, Min(0f)] private float knockbackForce = 6f;
        [SerializeField] private LayerMask targetLayers;
        [SerializeField] private GameObject owner;

        private readonly Collider[] hitBuffer = new Collider[16];
        private readonly HashSet<int> hitIdsThisSwing = new();
        private bool isActive;

        public void BeginSwing()
        {
            hitIdsThisSwing.Clear();
            isActive = true;
        }

        public void EndSwing()
        {
            isActive = false;
        }

        private void FixedUpdate()
        {
            if (!isActive)
            {
                return;
            }

            Vector3 origin = hitOrigin != null ? hitOrigin.position : transform.position;
            int count = Physics.OverlapSphereNonAlloc(origin, radius, hitBuffer, targetLayers, QueryTriggerInteraction.Collide);

            for (int i = 0; i < count; i++)
            {
                Collider col = hitBuffer[i];
                if (col == null)
                {
                    continue;
                }

                GameObject root = col.attachedRigidbody != null ? col.attachedRigidbody.gameObject : col.gameObject;
                if (owner != null && root == owner)
                {
                    continue;
                }

                int id = root.GetInstanceID();
                if (!hitIdsThisSwing.Add(id))
                {
                    continue;
                }

                if (!col.TryGetComponent(out IDamageable target) &&
                    (col.attachedRigidbody == null || !col.attachedRigidbody.TryGetComponent(out target)))
                {
                    continue;
                }

                Vector3 hitPoint = col.ClosestPoint(origin);
                Vector3 dir = (col.transform.position - origin);
                dir.y = 0f;

                var info = new DamageInfo(damageAmount, hitPoint, dir, knockbackForce, owner != null ? owner : gameObject);
                target.ApplyDamage(info);
            }
        }

        private void OnDrawGizmosSelected()
        {
            Vector3 origin = hitOrigin != null ? hitOrigin.position : transform.position;
            Gizmos.color = isActive ? Color.red : new Color(1f, 0.4f, 0.1f, 0.6f);
            Gizmos.DrawWireSphere(origin, radius);
        }
    }
}
```

---

## 4. `ProjectilePool.cs` (`UnityEngine.Pool.ObjectPool<T>`)

```csharp
using UnityEngine;
using UnityEngine.Pool;

namespace Game.Combat
{
    public sealed class PooledProjectile : MonoBehaviour
    {
        private Vector3 direction;
        private float speed;
        private float damage;
        private float remainingLife;
        private GameObject instigator;
        private LayerMask hitLayers;
        private IObjectPool<PooledProjectile> pool;
        private bool isReleased;

        public void Launch(
            IObjectPool<PooledProjectile> ownerPool,
            Vector3 position,
            Vector3 moveDirection,
            float moveSpeed,
            float damageAmount,
            float lifetime,
            LayerMask targetLayers,
            GameObject shooter)
        {
            pool = ownerPool;
            transform.SetPositionAndRotation(position, Quaternion.LookRotation(moveDirection, Vector3.up));
            direction = moveDirection.normalized;
            speed = moveSpeed;
            damage = damageAmount;
            remainingLife = lifetime;
            hitLayers = targetLayers;
            instigator = shooter;
            isReleased = false;
        }

        private void Update()
        {
            if (isReleased)
            {
                return;
            }

            float step = speed * Time.deltaTime;
            if (Physics.Raycast(transform.position, direction, out RaycastHit hit, step, hitLayers, QueryTriggerInteraction.Ignore))
            {
                if (hit.collider.TryGetComponent(out IDamageable target))
                {
                    target.ApplyDamage(new DamageInfo(damage, hit.point, direction, 2f, instigator));
                }

                Release();
                return;
            }

            transform.position += direction * step;
            remainingLife -= Time.deltaTime;
            if (remainingLife <= 0f)
            {
                Release();
            }
        }

        public void Release()
        {
            if (isReleased || pool == null)
            {
                return;
            }

            isReleased = true;
            pool.Release(this);
        }
    }

    public sealed class ProjectilePool : MonoBehaviour
    {
        [SerializeField] private PooledProjectile prefab;
        [SerializeField] private int defaultCapacity = 24;
        [SerializeField] private int maxSize = 128;

        private ObjectPool<PooledProjectile> pool;

        private void Awake()
        {
            pool = new ObjectPool<PooledProjectile>(
                createFunc: () => Instantiate(prefab, transform),
                actionOnGet: p => p.gameObject.SetActive(true),
                actionOnRelease: p => p.gameObject.SetActive(false),
                actionOnDestroy: p => Destroy(p.gameObject),
                collectionCheck: false,
                defaultCapacity: defaultCapacity,
                maxSize: maxSize
            );
        }

        public PooledProjectile Spawn(
            Vector3 position,
            Vector3 direction,
            float speed,
            float damage,
            float lifetime,
            LayerMask hitLayers,
            GameObject shooter)
        {
            PooledProjectile proj = pool.Get();
            proj.Launch(pool, position, direction, speed, damage, lifetime, hitLayers, shooter);
            return proj;
        }
    }
}
```
