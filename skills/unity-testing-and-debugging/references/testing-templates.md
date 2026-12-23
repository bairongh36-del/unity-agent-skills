# Plantillas de Testing (NUnit) y Diagnóstico Rápido (Unity 6)

---

## 1. Assembly Definitions de Tests

### `Assets/_Project/Scripts/Tests/EditMode/Game.Tests.EditMode.asmdef`

```json
{
  "name": "Game.Tests.EditMode",
  "rootNamespace": "Game.Tests.EditMode",
  "references": [
    "UnityEngine.TestRunner",
    "UnityEditor.TestRunner",
    "Game.Runtime"
  ],
  "includePlatforms": [
    "Editor"
  ],
  "excludePlatforms": [],
  "allowUnsafeCode": false,
  "overrideReferences": true,
  "precompiledReferences": [
    "nunit.framework.dll"
  ],
  "autoReferenced": false,
  "defineConstraints": [
    "UNITY_INCLUDE_TESTS"
  ],
  "versionDefines": [],
  "noEngineReferences": false
}
```

### `Assets/_Project/Scripts/Tests/PlayMode/Game.Tests.PlayMode.asmdef`

```json
{
  "name": "Game.Tests.PlayMode",
  "rootNamespace": "Game.Tests.PlayMode",
  "references": [
    "UnityEngine.TestRunner",
    "UnityEditor.TestRunner",
    "Game.Runtime"
  ],
  "includePlatforms": [],
  "excludePlatforms": [],
  "allowUnsafeCode": false,
  "overrideReferences": true,
  "precompiledReferences": [
    "nunit.framework.dll"
  ],
  "autoReferenced": false,
  "defineConstraints": [
    "UNITY_INCLUDE_TESTS"
  ],
  "versionDefines": [],
  "noEngineReferences": false
}
```

---

## 2. Test EditMode (`InventoryModelTests.cs`)

```csharp
using Game.Inventory;
using NUnit.Framework;

namespace Game.Tests.EditMode
{
    public sealed class InventoryModelTests
    {
        [Test]
        public void TryAdd_SplitsAcrossStacksAndReportsOverflow()
        {
            var inventory = new InventoryModel(capacity: 2);

            bool fitAll = inventory.TryAdd("potion_hp", maxStack: 5, amount: 12, out int remaining);

            Assert.IsFalse(fitAll);
            Assert.AreEqual(2, remaining);
            Assert.AreEqual(10, inventory.GetCount("potion_hp"));
        }

        [Test]
        public void TryRemove_ReturnsFalseWhenInsufficient()
        {
            var inventory = new InventoryModel(capacity: 2);
            inventory.TryAdd("coin", maxStack: 99, amount: 3, out _);

            bool removed = inventory.TryRemove("coin", 5);

            Assert.IsFalse(removed);
            Assert.AreEqual(3, inventory.GetCount("coin"));
        }
    }
}
```

---

## 3. Test PlayMode (`HealthComponentPlayModeTests.cs`)

```csharp
using System.Collections;
using Game.Combat;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.TestTools;

namespace Game.Tests.PlayMode
{
    public sealed class HealthComponentPlayModeTests
    {
        private GameObject testObject;
        private HealthComponent health;

        [SetUp]
        public void SetUp()
        {
            testObject = new GameObject("TestTarget");
            health = testObject.AddComponent<HealthComponent>();
        }

        [TearDown]
        public void TearDown()
        {
            if (testObject != null)
            {
                Object.Destroy(testObject);
            }
            Time.timeScale = 1f;
        }

        [UnityTest]
        public IEnumerator ApplyDamage_RespectsInvulnerabilityAndTriggersDeathOnce()
        {
            int deathEvents = 0;
            health.Died += () => deathEvents++;

            var bigHit = new DamageInfo(60f, Vector3.zero, Vector3.forward, 0f, null);
            Assert.IsTrue(health.ApplyDamage(bigHit));
            Assert.IsFalse(health.ApplyDamage(bigHit), "El segundo golpe inmediato debe ser bloqueado por i-frames.");

            yield return new WaitForSeconds(0.30f);

            Assert.IsTrue(health.ApplyDamage(bigHit));
            Assert.IsTrue(health.IsDead);
            Assert.AreEqual(1, deathEvents);
        }
    }
}
```

---

## 4. Logging condicional sin coste en Release (`GameLog.cs`)

```csharp
using System.Diagnostics;
using UnityEngine;

namespace Game.Core
{
    public static class GameLog
    {
        [Conditional("UNITY_EDITOR"), Conditional("DEVELOPMENT_BUILD")]
        public static void Info(string message, Object context = null)
        {
            UnityEngine.Debug.Log(message, context);
        }

        [Conditional("UNITY_EDITOR"), Conditional("DEVELOPMENT_BUILD")]
        public static void Warn(string message, Object context = null)
        {
            UnityEngine.Debug.LogWarning(message, context);
        }

        public static void Error(string message, Object context = null)
        {
            UnityEngine.Debug.LogError(message, context);
        }
    }
}
```

---

## 5. Tabla rápida de diagnóstico de bugs en Unity

| Síntoma | Causa más frecuente | Qué revisar / solución |
| --- | --- | --- |
| `OnTriggerEnter` / `OnTriggerEnter2D` no dispara | Ninguno tiene `Rigidbody`/`Rigidbody2D`, capa deshabilitada o `Is Trigger` mal marcado | Añade `Rigidbody` (puede ser Kinematic) a uno de los objetos y revisa *Physics Collision Matrix* |
| `NullReferenceException` al iniciar Play | Referencia `[SerializeField]` vacía en Inspector o acceso antes de `Awake` | Inicializa dependencias propias en `Awake` y externas en `Start`; valida referencias en el Editor builder |
| `MissingReferenceException` | Callback/evento sigue suscrito a un objeto ya destruido | Desuscribe siempre en `OnDisable()` / `OnDestroy()` |
| El archivo JSON sale vacío `{}` | Clase sin `[Serializable]` o propiedades en lugar de campos serializables | Usa campos públicos o `[SerializeField] private` en un DTO `[Serializable]` |
| El personaje se congela después de pausar o golpear | `Time.timeScale` quedó en `0` tras cambiar escena o destruir el servicio | Restaura `Time.timeScale = 1f` en `OnDisable`/`OnDestroy` y antes de `LoadScene` |
| *Input* no responde tras actualizar a Unity 6 | *Active Input Handling* quedó en *Old* o el `InputActionAsset` nunca llamó `Enable()` | Configura *Both* o *Input System Package (New)* y llama `Enable()` en `OnEnable()` |
