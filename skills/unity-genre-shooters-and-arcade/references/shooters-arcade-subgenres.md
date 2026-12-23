# Plantillas de Shooters, Roguelike y Arcade (Unity 6)

---

## 1. `WeaponDataSO.cs` y `HitscanWeaponController.cs`

```csharp
using System;
using Game.Combat;
using UnityEngine;

namespace Game.Genres.Shooters
{
    [CreateAssetMenu(menuName = "Game/Shooters/Weapon Data", fileName = "SO_Weapon_")]
    public sealed class WeaponDataSO : ScriptableObject
    {
        public string weaponId = "rifle_01";
        [Min(1f)] public float damage = 20f;
        [Min(0.05f)] public float fireInterval = 0.14f;
        [Min(1f)] public float range = 100f;
        [Min(1)] public int magazineSize = 30;
        [Min(0.1f)] public float reloadDuration = 1.4f;
        [Range(0f, 10f)] public float spreadDegrees = 1.2f;
        public LayerMask hitLayers;
    }

    public sealed class HitscanWeaponController : MonoBehaviour
    {
        [SerializeField] private WeaponDataSO config;
        [SerializeField] private Camera aimCamera;

        private int currentAmmo;
        private float nextFireTime;
        private float reloadEndTime;
        private bool isReloading;

        public int CurrentAmmo => currentAmmo;
        public int MagazineSize => config != null ? config.magazineSize : 0;
        public bool IsReloading => isReloading;

        public event Action<int, int> AmmoChanged;
        public event Action<Vector3, Vector3, bool> ShotFired; // hitPoint, normal, hitDamageable

        private void Awake()
        {
            if (aimCamera == null) aimCamera = Camera.main;
            if (config != null) currentAmmo = config.magazineSize;
        }

        private void Start()
        {
            AmmoChanged?.Invoke(currentAmmo, MagazineSize);
        }

        private void Update()
        {
            if (isReloading && Time.time >= reloadEndTime)
            {
                isReloading = false;
                currentAmmo = config.magazineSize;
                AmmoChanged?.Invoke(currentAmmo, MagazineSize);
            }
        }

        public bool TryFire()
        {
            if (config == null || aimCamera == null || isReloading || Time.time < nextFireTime)
            {
                return false;
            }

            if (currentAmmo <= 0)
            {
                TryReload();
                return false;
            }

            nextFireTime = Time.time + config.fireInterval;
            currentAmmo--;
            AmmoChanged?.Invoke(currentAmmo, MagazineSize);

            Ray centerRay = aimCamera.ViewportPointToRay(new Vector3(0.5f, 0.5f, 0f));
            Vector3 direction = ApplySpread(centerRay.direction, config.spreadDegrees);

            bool hitTarget = false;
            Vector3 hitPoint = centerRay.origin + direction * config.range;
            Vector3 hitNormal = -direction;

            if (Physics.Raycast(centerRay.origin, direction, out RaycastHit hit, config.range, config.hitLayers, QueryTriggerInteraction.Ignore))
            {
                hitPoint = hit.point;
                hitNormal = hit.normal;
                if (hit.collider.TryGetComponent(out IDamageable damageable))
                {
                    hitTarget = damageable.ApplyDamage(new DamageInfo(config.damage, hit.point, direction, 2f, gameObject));
                }
            }

            ShotFired?.Invoke(hitPoint, hitNormal, hitTarget);
            return true;
        }

        public void TryReload()
        {
            if (config == null || isReloading || currentAmmo >= config.magazineSize)
            {
                return;
            }

            isReloading = true;
            reloadEndTime = Time.time + config.reloadDuration;
        }

        private static Vector3 ApplySpread(Vector3 forward, float spreadDegrees)
        {
            if (spreadDegrees <= 0.001f)
            {
                return forward;
            }

            Vector2 jitter = UnityEngine.Random.insideUnitCircle * Mathf.Tan(spreadDegrees * Mathf.Deg2Rad);
            Quaternion basis = Quaternion.LookRotation(forward);
            return (basis * new Vector3(jitter.x, jitter.y, 1f)).normalized;
        }
    }
}
```

---

## 2. Bullet Hell / Shmup: `RadialBulletPatternEmitter.cs`

```csharp
using Game.Combat;
using UnityEngine;

namespace Game.Genres.Shooters
{
    public sealed class RadialBulletPatternEmitter : MonoBehaviour
    {
        [SerializeField] private ProjectilePool projectilePool;
        [SerializeField, Min(1)] private int bulletsPerBurst = 12;
        [SerializeField, Min(0.5f)] private float bulletSpeed = 8f;
        [SerializeField, Min(1f)] private float damage = 10f;
        [SerializeField, Min(0.5f)] private float lifetime = 4f;
        [SerializeField] private float spinDegreesPerBurst = 15f;
        [SerializeField] private LayerMask targetLayers;

        private float angleOffset;

        public void FireRadialBurst()
        {
            if (projectilePool == null)
            {
                return;
            }

            float step = 360f / bulletsPerBurst;
            for (int i = 0; i < bulletsPerBurst; i++)
            {
                float angle = angleOffset + step * i;
                Vector3 dir = Quaternion.Euler(0f, angle, 0f) * Vector3.forward;
                projectilePool.Spawn(transform.position, dir, bulletSpeed, damage, lifetime, targetLayers, gameObject);
            }

            angleOffset = (angleOffset + spinDegreesPerBurst) % 360f;
        }
    }
}
```

---

## 3. Survivors-like / Roguelike: `UpgradeDraftPool.cs` (C# puro)

```csharp
using System;
using System.Collections.Generic;

namespace Game.Genres.Shooters
{
    public sealed class UpgradeOption
    {
        public string Id { get; }
        public string Title { get; }
        public int Weight { get; }

        public UpgradeOption(string id, string title, int weight = 10)
        {
            Id = id;
            Title = title;
            Weight = Math.Max(1, weight);
        }
    }

    public static class UpgradeDraftPool
    {
        public static List<UpgradeOption> PickUnique(
            IReadOnlyList<UpgradeOption> pool,
            int count,
            Random rng)
        {
            var available = new List<UpgradeOption>(pool);
            var picked = new List<UpgradeOption>(Math.Min(count, available.Count));

            while (picked.Count < count && available.Count > 0)
            {
                int totalWeight = 0;
                for (int i = 0; i < available.Count; i++)
                {
                    totalWeight += available[i].Weight;
                }

                int roll = rng.Next(0, totalWeight);
                int acc = 0;
                int chosenIndex = 0;

                for (int i = 0; i < available.Count; i++)
                {
                    acc += available[i].Weight;
                    if (roll < acc)
                    {
                        chosenIndex = i;
                        break;
                    }
                }

                picked.Add(available[chosenIndex]);
                available.RemoveAt(chosenIndex);
            }

            return picked;
        }
    }
}
```
