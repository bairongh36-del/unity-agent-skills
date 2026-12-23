# Plantillas de Horror, Sigilo y Narrativa (Unity 6)

---

## 1. Sigilo: `NoiseEventBus.cs` (emisión desacoplada de ruido)

```csharp
using System;
using UnityEngine;

namespace Game.Genres.HorrorStealth
{
    public readonly struct NoiseEvent
    {
        public readonly Vector3 Position;
        public readonly float Radius;
        public readonly GameObject Source;

        public NoiseEvent(Vector3 position, float radius, GameObject source)
        {
            Position = position;
            Radius = Mathf.Max(0f, radius);
            Source = source;
        }
    }

    public static class NoiseEventBus
    {
        public static event Action<NoiseEvent> NoiseEmitted;

        public static void Emit(Vector3 position, float radius, GameObject source = null)
        {
            NoiseEmitted?.Invoke(new NoiseEvent(position, radius, source));
        }
    }
}
```

---

## 2. Sigilo: `StealthAwarenessMeter.cs` (`Unaware → Suspicious → Alert`)

```csharp
using System;
using UnityEngine;

namespace Game.Genres.HorrorStealth
{
    public enum AlertState
    {
        Unaware,
        Suspicious,
        Alert
    }

    public sealed class StealthAwarenessMeter : MonoBehaviour
    {
        [SerializeField, Min(0.1f)] private float fillPerSecond = 0.8f;
        [SerializeField, Min(0.05f)] private float decayPerSecond = 0.35f;
        [SerializeField, Range(0.1f, 0.9f)] private float suspiciousThreshold = 0.35f;

        private float awareness;
        public float Value => awareness;
        public AlertState State { get; private set; } = AlertState.Unaware;

        public event Action<float> AwarenessChanged;
        public event Action<AlertState> StateChanged;

        public void TickDetection(bool perceivesPlayer, float intensityMultiplier, float deltaTime)
        {
            float delta = perceivesPlayer
                ? fillPerSecond * Mathf.Max(0.1f, intensityMultiplier) * deltaTime
                : -decayPerSecond * deltaTime;

            SetAwareness(Mathf.Clamp01(awareness + delta));
        }

        public void AddInstantSuspicion(float amount)
        {
            SetAwareness(Mathf.Clamp01(awareness + amount));
        }

        private void SetAwareness(float next)
        {
            if (Mathf.Approximately(awareness, next))
            {
                return;
            }

            awareness = next;
            AwarenessChanged?.Invoke(awareness);

            AlertState nextState = awareness >= 0.999f
                ? AlertState.Alert
                : (awareness >= suspiciousThreshold ? AlertState.Suspicious : AlertState.Unaware);

            if (nextState != State)
            {
                State = nextState;
                StateChanged?.Invoke(State);
            }
        }
    }
}
```

---

## 3. Horror: `FlashlightBatteryController.cs`

```csharp
using System;
using UnityEngine;

namespace Game.Genres.HorrorStealth
{
    public sealed class FlashlightBatteryController : MonoBehaviour
    {
        [SerializeField] private Light flashlight;
        [SerializeField, Min(1f)] private float maxBattery = 100f;
        [SerializeField, Min(0.1f)] private float drainPerSecond = 3.5f;
        [SerializeField] private bool startsOn = true;

        private float currentBattery;
        private bool isOn;

        public float Normalized => maxBattery > 0f ? currentBattery / maxBattery : 0f;
        public bool IsOn => isOn;

        public event Action<float> BatteryChanged;
        public event Action<bool> Toggled;

        private void Awake()
        {
            currentBattery = maxBattery;
            isOn = startsOn && flashlight != null;
            if (flashlight != null) flashlight.enabled = isOn;
        }

        private void Update()
        {
            if (!isOn)
            {
                return;
            }

            currentBattery = Mathf.Max(0f, currentBattery - drainPerSecond * Time.deltaTime);
            BatteryChanged?.Invoke(Normalized);

            if (currentBattery <= 0f)
            {
                SetOn(false);
            }
        }

        public void Toggle()
        {
            if (isOn)
            {
                SetOn(false);
            }
            else if (currentBattery > 0.5f)
            {
                SetOn(true);
            }
        }

        public void Recharge(float amount)
        {
            currentBattery = Mathf.Clamp(currentBattery + amount, 0f, maxBattery);
            BatteryChanged?.Invoke(Normalized);
        }

        private void SetOn(bool enabledState)
        {
            isOn = enabledState;
            if (flashlight != null) flashlight.enabled = isOn;
            Toggled?.Invoke(isOn);
        }
    }
}
```

---

## 4. Narrativa / Escape Room / VN: `StoryFlagsStore.cs` (`ISaveable`)

```csharp
using System;
using System.Collections.Generic;
using Game.Save;
using UnityEngine;

namespace Game.Genres.HorrorStealth
{
    [Serializable]
    public sealed class StoryFlagsDto
    {
        public List<string> flags = new();
    }

    public sealed class StoryFlagsStore : ISaveable
    {
        private readonly HashSet<string> activeFlags = new(StringComparer.Ordinal);

        public string SaveKey => "story_flags";
        public event Action<string, bool> FlagChanged;

        public bool Has(string flagId) => !string.IsNullOrEmpty(flagId) && activeFlags.Contains(flagId);

        public void Set(string flagId, bool value = true)
        {
            if (string.IsNullOrEmpty(flagId))
            {
                return;
            }

            bool changed = value ? activeFlags.Add(flagId) : activeFlags.Remove(flagId);
            if (changed)
            {
                FlagChanged?.Invoke(flagId, value);
            }
        }

        public string CaptureJson()
        {
            var dto = new StoryFlagsDto();
            dto.flags.AddRange(activeFlags);
            return JsonUtility.ToJson(dto);
        }

        public void RestoreJson(string json)
        {
            activeFlags.Clear();
            if (string.IsNullOrWhiteSpace(json))
            {
                return;
            }

            StoryFlagsDto dto = JsonUtility.FromJson<StoryFlagsDto>(json);
            if (dto?.flags == null)
            {
                return;
            }

            foreach (string f in dto.flags)
            {
                if (!string.IsNullOrEmpty(f))
                {
                    activeFlags.Add(f);
                }
            }
        }
    }
}
```
