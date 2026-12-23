# Plantillas de Localización y Accesibilidad (Unity 6)

---

## 1. `AccessibilitySettingsSO.cs`

```csharp
using System;
using UnityEngine;

namespace Game.Accessibility
{
    public enum ColorblindPreset
    {
        None,
        Deuteranopia,
        Protanopia,
        Tritanopia
    }

    [CreateAssetMenu(menuName = "Game/Settings/Accessibility Settings", fileName = "SO_AccessibilitySettings")]
    public sealed class AccessibilitySettingsSO : ScriptableObject
    {
        [Range(0.85f, 1.4f)] public float textScale = 1.0f;
        public bool subtitlesEnabled = true;
        [Range(0f, 1f)] public float screenShakeScale = 1.0f;
        public bool reduceFlashes;
        public ColorblindPreset colorblindPreset = ColorblindPreset.None;

        public event Action Changed;

        public void SetTextScale(float value)
        {
            textScale = Mathf.Clamp(value, 0.85f, 1.4f);
            Changed?.Invoke();
        }

        public void SetSubtitlesEnabled(bool enabled)
        {
            subtitlesEnabled = enabled;
            Changed?.Invoke();
        }

        public void SetScreenShakeScale(float value)
        {
            screenShakeScale = Mathf.Clamp01(value);
            Changed?.Invoke();
        }

        public void SetReduceFlashes(bool enabled)
        {
            reduceFlashes = enabled;
            Changed?.Invoke();
        }

        public void NotifyChanged() => Changed?.Invoke();
    }
}
```

---

## 2. `InputRebindHelper.cs` (New Input System con persistencia JSON)

```csharp
using System;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Game.Accessibility
{
    public static class InputRebindHelper
    {
        private const string OverridesPrefsKey = "input.binding.overrides";

        public static void StartRebind(
            InputAction action,
            int bindingIndex,
            Action<string> onComplete,
            Action onCancel = null)
        {
            if (action == null || bindingIndex < 0 || bindingIndex >= action.bindings.Count)
            {
                onCancel?.Invoke();
                return;
            }

            bool wasEnabled = action.enabled;
            action.Disable();

            action.PerformInteractiveRebinding(bindingIndex)
                .WithCancelingThrough("<Keyboard>/escape")
                .WithControlsExcluding("Mouse/position")
                .WithControlsExcluding("Mouse/delta")
                .OnCancel(op =>
                {
                    op.Dispose();
                    if (wasEnabled) action.Enable();
                    onCancel?.Invoke();
                })
                .OnComplete(op =>
                {
                    op.Dispose();
                    if (wasEnabled) action.Enable();
                    SaveOverrides(action.actionMap?.asset);
                    onComplete?.Invoke(action.GetBindingDisplayString(bindingIndex));
                })
                .Start();
        }

        public static void SaveOverrides(InputActionAsset asset)
        {
            if (asset == null)
            {
                return;
            }

            string json = asset.SaveBindingOverridesAsJson();
            PlayerPrefs.SetString(OverridesPrefsKey, json);
            PlayerPrefs.Save();
        }

        public static void LoadOverrides(InputActionAsset asset)
        {
            if (asset == null || !PlayerPrefs.HasKey(OverridesPrefsKey))
            {
                return;
            }

            string json = PlayerPrefs.GetString(OverridesPrefsKey);
            if (!string.IsNullOrEmpty(json))
            {
                asset.LoadBindingOverridesFromJson(json);
            }
        }

        public static void ResetOverrides(InputActionAsset asset)
        {
            asset?.RemoveAllBindingOverrides();
            PlayerPrefs.DeleteKey(OverridesPrefsKey);
            PlayerPrefs.Save();
        }
    }
}
```

---

## 3. `LocalizedTextBinder.cs` (`com.unity.localization` + `TextMeshProUGUI`)

> Añade `Unity.Localization` a las referencias de `Game.Runtime.asmdef` solo si `com.unity.localization` está instalado en `Packages/manifest.json`.

```csharp
using TMPro;
using UnityEngine;
using UnityEngine.Localization;

namespace Game.Accessibility
{
    [RequireComponent(typeof(TextMeshProUGUI))]
    public sealed class LocalizedTextBinder : MonoBehaviour
    {
        [SerializeField] private LocalizedString localizedText;
        private TextMeshProUGUI targetText;

        private void Awake()
        {
            targetText = GetComponent<TextMeshProUGUI>();
        }

        private void OnEnable()
        {
            if (localizedText != null)
            {
                localizedText.StringChanged += HandleStringChanged;
                localizedText.RefreshString();
            }
        }

        private void OnDisable()
        {
            if (localizedText != null)
            {
                localizedText.StringChanged -= HandleStringChanged;
            }
        }

        private void HandleStringChanged(string value)
        {
            if (targetText != null)
            {
                targetText.text = value;
            }
        }
    }
}
```
