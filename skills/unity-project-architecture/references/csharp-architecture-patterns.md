# Patrones de Arquitectura C# y `.asmdef` (Unity 6)

Plantillas compilables para `Assets/_Project/Scripts/Runtime/Core/` y archivos `.asmdef`.

---

## 1. Plantillas `.asmdef`

### `Assets/_Project/Scripts/Runtime/Game.Runtime.asmdef`

```json
{
  "name": "Game.Runtime",
  "rootNamespace": "Game",
  "references": [
    "Unity.InputSystem",
    "Unity.Cinemachine",
    "Unity.TextMeshPro"
  ],
  "includePlatforms": [],
  "excludePlatforms": [],
  "allowUnsafeCode": false,
  "overrideReferences": false,
  "precompiledReferences": [],
  "autoReferenced": true,
  "defineConstraints": [],
  "versionDefines": [],
  "noEngineReferences": false
}
```

> **Importante**: incluye en `references` únicamente los assemblies de paquetes presentes en `Packages/manifest.json` para evitar errores de compilación. En Cinemachine 2 el nombre puede ser `Cinemachine` en lugar de `Unity.Cinemachine`.

### `Assets/_Project/Scripts/Editor/Game.Editor.asmdef`

```json
{
  "name": "Game.Editor",
  "rootNamespace": "Game.Editor",
  "references": [
    "Game.Runtime"
  ],
  "includePlatforms": [
    "Editor"
  ],
  "excludePlatforms": [],
  "allowUnsafeCode": false,
  "overrideReferences": false,
  "precompiledReferences": [],
  "autoReferenced": false,
  "defineConstraints": [],
  "versionDefines": [],
  "noEngineReferences": false
}
```

---

## 2. Canal de Eventos sin Payload (`VoidEventChannelSO.cs`)

```csharp
using System;
using UnityEngine;

namespace Game.Core
{
    [CreateAssetMenu(menuName = "Game/Events/Void Event Channel", fileName = "Ev_Void")]
    public sealed class VoidEventChannelSO : ScriptableObject
    {
        public event Action Raised;

        public void Raise()
        {
            Raised?.Invoke();
        }
    }
}
```

---

## 3. Canal de Eventos Genérico (`EventChannelSO.cs`)

Unity serializa subclases concretas en el Inspector. Crea un archivo por tipo necesario (ej. `FloatEventChannelSO.cs`, `IntEventChannelSO.cs`).

```csharp
using System;
using UnityEngine;

namespace Game.Core
{
    public abstract class EventChannelSO<T> : ScriptableObject
    {
        public event Action<T> Raised;

        public void Raise(T value)
        {
            Raised?.Invoke(value);
        }
    }

    [CreateAssetMenu(menuName = "Game/Events/Float Event Channel", fileName = "Ev_Float")]
    public sealed class FloatEventChannelSO : EventChannelSO<float> { }

    [CreateAssetMenu(menuName = "Game/Events/Int Event Channel", fileName = "Ev_Int")]
    public sealed class IntEventChannelSO : EventChannelSO<int> { }
}
```

---

## 4. Variable Compartida Reactiva (`FloatVariableSO.cs`)

```csharp
using System;
using UnityEngine;

namespace Game.Core
{
    [CreateAssetMenu(menuName = "Game/Variables/Float Variable", fileName = "Var_Float")]
    public sealed class FloatVariableSO : ScriptableObject
    {
        [SerializeField] private float initialValue;
        [NonSerialized] private float runtimeValue;

        public event Action<float> Changed;

        public float Value
        {
            get => runtimeValue;
            set
            {
                if (Mathf.Approximately(runtimeValue, value))
                {
                    return;
                }

                runtimeValue = value;
                Changed?.Invoke(runtimeValue);
            }
        }

        private void OnEnable()
        {
            runtimeValue = initialValue;
        }

        public void ResetToInitial()
        {
            runtimeValue = initialValue;
            Changed?.Invoke(runtimeValue);
        }
    }
}
```

---

## 5. Controlador de Estado de Juego (`GameStateController.cs`)

```csharp
using System;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Game.Core
{
    public enum GameState
    {
        MainMenu,
        Playing,
        Paused,
        Victory,
        GameOver
    }

    public sealed class GameStateController : MonoBehaviour
    {
        [SerializeField] private GameState startingState = GameState.Playing;
        [SerializeField] private bool lockCursorDuringPlay;

        public GameState CurrentState { get; private set; }
        public event Action<GameState> StateChanged;

        private void Start()
        {
            SetState(startingState);
        }

        private void OnDestroy()
        {
            // Evita dejar timeScale en 0 al cambiar de escena o salir de Play Mode.
            Time.timeScale = 1f;
        }

        public void SetState(GameState newState)
        {
            CurrentState = newState;

            bool isPlaying = newState == GameState.Playing;
            Time.timeScale = newState == GameState.Paused ? 0f : 1f;

            if (lockCursorDuringPlay)
            {
                Cursor.lockState = isPlaying ? CursorLockMode.Locked : CursorLockMode.None;
                Cursor.visible = !isPlaying;
            }

            StateChanged?.Invoke(newState);
        }

        public void TogglePause()
        {
            if (CurrentState == GameState.Playing)
            {
                SetState(GameState.Paused);
            }
            else if (CurrentState == GameState.Paused)
            {
                SetState(GameState.Playing);
            }
        }

        public void RestartActiveScene()
        {
            Time.timeScale = 1f;
            Scene current = SceneManager.GetActiveScene();
            SceneManager.LoadScene(current.buildIndex);
        }
    }
}
```

---

## 6. Ejemplo de `Awaitable` seguro en Unity 6

```csharp
using System;
using System.Threading;
using UnityEngine;

namespace Game.Core
{
    public sealed class DelayedTriggerExample : MonoBehaviour
    {
        [SerializeField] private float delaySeconds = 1.5f;

        public async Awaitable TriggerAfterDelayAsync(Action callback)
        {
            CancellationToken ct = destroyCancellationToken;
            try
            {
                await Awaitable.WaitForSecondsAsync(delaySeconds, ct);
                callback?.Invoke();
            }
            catch (OperationCanceledException)
            {
                // El objeto fue destruido antes de completar la espera.
            }
        }
    }
}
```

> **Compatibilidad Unity 2022.3 LTS**: si el proyecto no es Unity 6 (`6000.x`), reemplaza `Awaitable` por `IEnumerator` + `WaitForSeconds` (`StartCoroutine`).
