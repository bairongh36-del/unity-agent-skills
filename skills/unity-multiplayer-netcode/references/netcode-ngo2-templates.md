# Plantillas de Netcode for GameObjects 2.x (Unity 6)

> **Compatibilidad NGO 1.x (Unity 2022.3 LTS)**: reemplaza `[Rpc(SendTo.Server)]` por `[ServerRpc]` y `[Rpc(SendTo.ClientsAndHost)]` por `[ClientRpc]` (y añade sufijo `ServerRpc` / `ClientRpc` al nombre del método).

---

## 1. `NetworkHealth.cs` (autoridad de servidor + `NetworkVariable`)

```csharp
using System;
using Unity.Netcode;
using UnityEngine;

namespace Game.Networking
{
    public sealed class NetworkHealth : NetworkBehaviour
    {
        [SerializeField, Min(1f)] private float maxHealth = 100f;

        private readonly NetworkVariable<float> currentHealth = new(
            value: 100f,
            readPerm: NetworkVariableReadPermission.Everyone,
            writePerm: NetworkVariableWritePermission.Server
        );

        public float CurrentHealth => currentHealth.Value;
        public float MaxHealth => maxHealth;
        public bool IsDead => currentHealth.Value <= 0f;

        public event Action<float, float> HealthChanged;
        public event Action Died;

        public override void OnNetworkSpawn()
        {
            currentHealth.OnValueChanged += HandleHealthChanged;

            if (IsServer)
            {
                currentHealth.Value = maxHealth;
            }

            HealthChanged?.Invoke(currentHealth.Value, maxHealth);
        }

        public override void OnNetworkDespawn()
        {
            currentHealth.OnValueChanged -= HandleHealthChanged;
        }

        [Rpc(SendTo.Server, InvokePermission = RpcInvokePermission.Everyone)]
        public void RequestDamageRpc(float amount)
        {
            ApplyDamageServer(amount);
        }

        public void ApplyDamageServer(float amount)
        {
            if (!IsServer || IsDead || amount <= 0f)
            {
                return;
            }

            currentHealth.Value = Mathf.Max(0f, currentHealth.Value - amount);
            if (currentHealth.Value <= 0f)
            {
                NotifyDiedRpc();
            }
        }

        [Rpc(SendTo.ClientsAndHost)]
        private void NotifyDiedRpc()
        {
            Died?.Invoke();
        }

        private void HandleHealthChanged(float previousValue, float newValue)
        {
            HealthChanged?.Invoke(newValue, maxHealth);
        }
    }
}
```

---

## 2. `NetworkPlayerInputGate.cs` (aislar cámara/input del dueño)

```csharp
using Unity.Netcode;
using UnityEngine;

namespace Game.Networking
{
    /// <summary>
    /// Desactiva componentes locales (input, cámara, listener) en avatares remotos.
    /// </summary>
    public sealed class NetworkPlayerInputGate : NetworkBehaviour
    {
        [SerializeField] private Behaviour[] localOnlyBehaviours;
        [SerializeField] private GameObject[] localOnlyObjects;

        public override void OnNetworkSpawn()
        {
            bool local = IsOwner;

            if (localOnlyBehaviours != null)
            {
                for (int i = 0; i < localOnlyBehaviours.Length; i++)
                {
                    if (localOnlyBehaviours[i] != null)
                    {
                        localOnlyBehaviours[i].enabled = local;
                    }
                }
            }

            if (localOnlyObjects != null)
            {
                for (int i = 0; i < localOnlyObjects.Length; i++)
                {
                    if (localOnlyObjects[i] != null)
                    {
                        localOnlyObjects[i].SetActive(local);
                    }
                }
            }
        }
    }
}
```

---

## 3. `SessionBootstrap.cs` (arranque limpio Host / Client / Server)

```csharp
using Unity.Netcode;
using UnityEngine;

namespace Game.Networking
{
    public sealed class SessionBootstrap : MonoBehaviour
    {
        public void StartHost()
        {
            if (NetworkManager.Singleton != null && !NetworkManager.Singleton.IsListening)
            {
                NetworkManager.Singleton.StartHost();
            }
        }

        public void StartClient()
        {
            if (NetworkManager.Singleton != null && !NetworkManager.Singleton.IsListening)
            {
                NetworkManager.Singleton.StartClient();
            }
        }

        public void StartServer()
        {
            if (NetworkManager.Singleton != null && !NetworkManager.Singleton.IsListening)
            {
                NetworkManager.Singleton.StartServer();
            }
        }

        public void Shutdown()
        {
            if (NetworkManager.Singleton != null && NetworkManager.Singleton.IsListening)
            {
                NetworkManager.Singleton.Shutdown();
            }
        }
    }
}
```

---

## 4. Checklist de errores frecuentes en NGO

| Problema | Causa probable | Solución |
| --- | --- | --- |
| El cliente controla el personaje del Host | Falta `if (!IsOwner) return;` o componentes no aislados | Usa `NetworkPlayerInputGate` |
| `NetworkVariable` no cambia desde un cliente | `writePerm` es `Server` (correcto) | Envía un `[Rpc(SendTo.Server)]` y valida/cambia en el servidor |
| "Prefab not registered" al hacer `Spawn()` | Falta en `NetworkPrefabsList` | Registra el prefab en el `NetworkManager` |
| Dos sonidos y dos cámaras al conectar 2 jugadores | `AudioListener` / `Camera` activos en jugadores remotos | Inclúyelos en `localOnlyBehaviours` / `localOnlyObjects` |
