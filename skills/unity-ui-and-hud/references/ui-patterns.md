# Plantillas de UI Toolkit y uGUI + TextMeshPro (Unity 6)

---

## 1. HUD reactivo con UI Toolkit

### `Assets/_Project/UI/Layouts/Hud.uxml`

```xml
<ui:UXML xmlns:ui="UnityEngine.UIElements">
    <ui:VisualElement name="hud-root" class="hud-root">
        <ui:VisualElement class="top-bar">
            <ui:VisualElement class="health-box">
                <ui:Label text="HP" class="label-small" />
                <ui:VisualElement class="health-track">
                    <ui:VisualElement name="health-fill" class="health-fill" />
                </ui:VisualElement>
            </ui:VisualElement>
            <ui:Label name="score-label" text="0" class="score-label" />
        </ui:VisualElement>

        <ui:VisualElement name="pause-panel" class="overlay-panel hidden">
            <ui:VisualElement class="modal-card">
                <ui:Label text="PAUSED" class="modal-title" />
                <ui:Button name="resume-button" text="Resume" class="primary-button" />
                <ui:Button name="restart-button" text="Restart" class="secondary-button" />
            </ui:VisualElement>
        </ui:VisualElement>
    </ui:VisualElement>
</ui:UXML>
```

### `Assets/_Project/UI/Styles/Hud.uss`

```css
.hud-root {
    flex-grow: 1;
    padding: 24px;
    picking-mode: ignore;
}

.top-bar {
    flex-direction: row;
    justify-content: space-between;
    align-items: center;
}

.health-box {
    flex-direction: row;
    align-items: center;
    background-color: rgba(15, 23, 42, 0.78);
    border-radius: 10px;
    padding: 8px 12px;
}

.label-small {
    color: rgb(226, 232, 240);
    font-size: 16px;
    -unity-font-style: bold;
    margin-right: 10px;
}

.health-track {
    width: 220px;
    height: 16px;
    background-color: rgba(255, 255, 255, 0.16);
    border-radius: 8px;
    overflow: hidden;
}

.health-fill {
    height: 100%;
    width: 100%;
    background-color: rgb(34, 197, 94);
    transition-property: width;
    transition-duration: 0.12s;
}

.score-label {
    color: white;
    font-size: 28px;
    -unity-font-style: bold;
    background-color: rgba(15, 23, 42, 0.78);
    border-radius: 10px;
    padding: 6px 16px;
}

.overlay-panel {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    bottom: 0;
    align-items: center;
    justify-content: center;
    background-color: rgba(2, 6, 23, 0.65);
}

.modal-card {
    width: 320px;
    padding: 28px;
    border-radius: 14px;
    background-color: rgb(30, 41, 59);
    align-items: stretch;
}

.modal-title {
    color: white;
    font-size: 26px;
    -unity-font-style: bold;
    -unity-text-align: middle-center;
    margin-bottom: 18px;
}

.primary-button,
.secondary-button {
    height: 44px;
    margin-bottom: 10px;
    border-radius: 8px;
    font-size: 16px;
}

.primary-button {
    background-color: rgb(59, 130, 246);
    color: white;
}

.hidden {
    display: none;
}
```

### `HudController.cs` (UI Toolkit Presenter)

```csharp
using System;
using UnityEngine;
using UnityEngine.UIElements;

namespace Game.UI
{
    [RequireComponent(typeof(UIDocument))]
    public sealed class HudController : MonoBehaviour
    {
        private UIDocument document;
        private VisualElement healthFill;
        private VisualElement pausePanel;
        private Label scoreLabel;
        private Button resumeButton;
        private Button restartButton;

        public event Action ResumeRequested;
        public event Action RestartRequested;

        private void Awake()
        {
            document = GetComponent<UIDocument>();
        }

        private void OnEnable()
        {
            VisualElement root = document.rootVisualElement;
            healthFill = root.Q<VisualElement>("health-fill");
            pausePanel = root.Q<VisualElement>("pause-panel");
            scoreLabel = root.Q<Label>("score-label");
            resumeButton = root.Q<Button>("resume-button");
            restartButton = root.Q<Button>("restart-button");

            if (resumeButton != null) resumeButton.clicked += HandleResumeClicked;
            if (restartButton != null) restartButton.clicked += HandleRestartClicked;
        }

        private void OnDisable()
        {
            if (resumeButton != null) resumeButton.clicked -= HandleResumeClicked;
            if (restartButton != null) restartButton.clicked -= HandleRestartClicked;
        }

        public void SetHealthNormalized(float normalized)
        {
            if (healthFill == null)
            {
                return;
            }

            float pct = Mathf.Clamp01(normalized) * 100f;
            healthFill.style.width = Length.Percent(pct);
        }

        public void SetScore(int score)
        {
            if (scoreLabel != null)
            {
                scoreLabel.text = score.ToString();
            }
        }

        public void SetPaused(bool paused)
        {
            if (pausePanel == null)
            {
                return;
            }

            pausePanel.EnableInClassList("hidden", !paused);
            if (paused)
            {
                resumeButton?.Focus();
            }
        }

        private void HandleResumeClicked() => ResumeRequested?.Invoke();
        private void HandleRestartClicked() => RestartRequested?.Invoke();
    }
}
```

---

## 2. Presentador uGUI + TextMeshPro (con `CanvasGroup` y cero GC)

```csharp
using TMPro;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace Game.UI
{
    public sealed class UguiHudPresenter : MonoBehaviour
    {
        [SerializeField] private Slider healthSlider;
        [SerializeField] private TextMeshProUGUI scoreText;
        [SerializeField] private CanvasGroup pauseGroup;
        [SerializeField] private Selectable firstPauseSelection;

        public void SetHealth(float current, float max)
        {
            if (healthSlider != null && max > 0f)
            {
                healthSlider.value = Mathf.Clamp01(current / max);
            }
        }

        public void SetScore(int value)
        {
            if (scoreText != null)
            {
                scoreText.SetText("{0}", value);
            }
        }

        public void SetPauseVisible(bool visible)
        {
            if (pauseGroup == null)
            {
                return;
            }

            pauseGroup.alpha = visible ? 1f : 0f;
            pauseGroup.interactable = visible;
            pauseGroup.blocksRaycasts = visible;

            if (visible && firstPauseSelection != null && EventSystem.current != null)
            {
                EventSystem.current.SetSelectedGameObject(firstPauseSelection.gameObject);
            }
        }
    }
}
```

---

## 3. `MobileSafeArea.cs` (para notch / islas dinámicas)

```csharp
using UnityEngine;

namespace Game.UI
{
    [RequireComponent(typeof(RectTransform))]
    public sealed class MobileSafeArea : MonoBehaviour
    {
        private RectTransform rectTransform;
        private Rect lastSafeArea;
        private Vector2Int lastScreenSize;

        private void Awake()
        {
            rectTransform = GetComponent<RectTransform>();
            Apply();
        }

        private void Update()
        {
            if (Screen.safeArea != lastSafeArea || Screen.width != lastScreenSize.x || Screen.height != lastScreenSize.y)
            {
                Apply();
            }
        }

        private void Apply()
        {
            Rect safe = Screen.safeArea;
            lastSafeArea = safe;
            lastScreenSize = new Vector2Int(Screen.width, Screen.height);

            if (Screen.width <= 0 || Screen.height <= 0)
            {
                return;
            }

            Vector2 anchorMin = safe.position;
            Vector2 anchorMax = safe.position + safe.size;
            anchorMin.x /= Screen.width;
            anchorMin.y /= Screen.height;
            anchorMax.x /= Screen.width;
            anchorMax.y /= Screen.height;

            rectTransform.anchorMin = anchorMin;
            rectTransform.anchorMax = anchorMax;
        }
    }
}
```
