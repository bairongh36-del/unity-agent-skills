---
name: unity-multiplayer-netcode
description: >-
  Implementa multijugador en Unity 6 con Netcode for GameObjects 2.x (NetworkObject, NetworkBehaviour, NetworkVariable, atributo [Rpc(SendTo.Server)] / [Rpc(SendTo.ClientsAndHost)]), autoridad de servidor, Multiplayer Play Mode (Virtual Players) y Unity Multiplayer Services (Lobby/Relay). Úsala cuando el usuario pida multijugador, cooperativo, PvP, sincronización en red o RPCs (multiplayer, co-op, Netcode, NGO, NetworkVariable, RPC, Relay).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.0.0"
  category: "systems"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Multiplayer (Netcode for GameObjects 2.x)

Construye multijugador **autoritativo, estable y fácil de probar** en Unity 6 usando **Netcode for GameObjects (NGO) 2.x** y **Multiplayer Play Mode**.

## Prompts simples que activan esta skill

- "Convierte mi jugador y sistema de vida a multijugador con Netcode for GameObjects 2."
- "Sincroniza ataques y puntuación con autoridad de servidor usando NetworkVariable y Rpc."
- "Explícame cómo probar 2 jugadores a la vez con Multiplayer Play Mode en Unity 6."
- "Set up a basic Host/Client/Server bootstrap with UnityTransport."

## Reglas de oro (Unity 6 + NGO 2.x)

1. **Verifica la versión de `com.unity.netcode.gameobjects` en `Packages/manifest.json`**:
   - **NGO 2.x (Unity 6)**: usa el atributo unificado **`[Rpc(SendTo.Server)]`**, **`[Rpc(SendTo.ClientsAndHost)]`**, **`[Rpc(SendTo.Owner)]`**.
   - **NGO 1.x (2022.3 LTS)**: usa `[ServerRpc]` y `[ClientRpc]`.
2. **Servidor autoritativo en estado crítico**: vida, munición, inventario, daño y victoria solo los modifica el servidor (`if (!IsServer) return;` o dentro de `[Rpc(SendTo.Server)]`).
3. **`NetworkVariable<T>` para estado vs `[Rpc]` para eventos**:
   - **Estado persistente** (vida, nombre, puntuaciones, fase de ronda): usa `NetworkVariable<T>` (sincroniza automáticamente a jugadores que se unen tarde).
   - **Eventos puntuales** (disparar VFX, sonido, hitstop): usa `[Rpc(SendTo.ClientsAndHost)]` o `NotServer`.
4. **Propiedad estricta (`IsOwner`)**: en el prefab del jugador, **solo** el propietario (`if (!IsOwner) return;`) lee `InputReaderSO` y activa su `CinemachineCamera`/`AudioListener`.
5. **No spawnees jugadores manualmente en la escena**: asigna el prefab con `NetworkObject` al `Default Player Prefab` de `NetworkManager`.
6. **Usa `Multiplayer Play Mode` (`com.unity.multiplayer.playmode`)**: prueba Host + Virtual Player 2 dentro del mismo Editor antes de compilar ejecutables externos.

### Anti-patrones prohibidos

- Dejar que un cliente se reste vida o se sume monedas a sí mismo y confíe en que el servidor lo acepte.
- Usar un `[Rpc]` en bucle cada frame para sincronizar vida o posición (usa `NetworkVariable` o `NetworkTransform`).
- Leer `Input` o activar `Camera` sin comprobar `if (!IsOwner)`.
- Editar el valor de una `NetworkVariable` antes de `OnNetworkSpawn()` (fuera de `Awake`/inicialización).

## Flujo de trabajo paso a paso

### Paso 1: Configurar `NetworkManager`

1. Añade `NetworkManager` + `UnityTransport` en la escena inicial.
2. Asigna el prefab de jugador (con `NetworkObject` y `NetworkTransform`) en `Default Player Prefab`.
3. Registra otros prefabs instanciables en `Network Prefabs List`.

### Paso 2: Separar dueño (`IsOwner`) y servidor (`IsServer`)

Usa las plantillas en [references/netcode-ngo2-templates.md](references/netcode-ngo2-templates.md):
- **`NetworkPlayerController`**: solo el dueño procesa input y solicita acciones al servidor vía `[Rpc(SendTo.Server)]`.
- **`NetworkHealth`**: `NetworkVariable<float> CurrentHealth` con permiso de escritura `NetworkVariableWritePermission.Server` y evento `OnValueChanged` para actualizar UI/VFX en todos los clientes.
- **`SessionBootstrap`**: botones rápidos `StartHost()`, `StartClient()`, `StartServer()`.

### Paso 3: Probar con 2 jugadores virtuales

1. Instala `com.unity.multiplayer.playmode` desde Package Manager.
2. Abre `Window → Multiplayer Play Mode` y activa `Player 2`.
3. Pulsa Play: inicia `Host` en la ventana principal y `Client` en `Player 2`.

### Paso 4: Salir a Internet (Relay + Lobby / Sessions)

- En producción (detrás de routers NAT), sustituye IP local `127.0.0.1` de `UnityTransport` por **Unity Relay** / **Multiplayer Services Sessions** (`com.unity.services.multiplayer`).

## Checklist de verificación

- [ ] Se verificó NGO `2.x` (`[Rpc(SendTo.*)]`) vs `1.x` (`[ServerRpc]`/`[ClientRpc]`).
- [ ] Solo el propietario (`IsOwner`) controla input, cámara y `AudioListener`.
- [ ] Estado persistente usa `NetworkVariable<T>` con escritura `Server` y eventos `OnValueChanged`.
- [ ] Suscripciones a `OnValueChanged` se limpian en `OnNetworkDespawn()`.
- [ ] El prefab de jugador tiene `NetworkObject` y se asigna en `Default Player Prefab`.

## Referencias

- Código C# de `NetworkHealth`, `NetworkPlayerInputGate`, `SessionBootstrap` y checklist de debugging de red en [references/netcode-ngo2-templates.md](references/netcode-ngo2-templates.md).
