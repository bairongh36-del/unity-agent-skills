# Plantillas de New Input System y Cinemachine 3 (Unity 6)

---

## 1. `InputReaderSO.cs` (compatible sin depender de la clase autogenerada)

Funciona en cuanto asignas un `InputActionAsset` desde el Inspector o desde un Editor builder.

```csharp
using System;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Game.Input
{
    [CreateAssetMenu(menuName = "Game/Input/Input Reader", fileName = "SO_InputReader")]
    public sealed class InputReaderSO : ScriptableObject
    {
        [SerializeField] private InputActionAsset actionsAsset;
        [SerializeField] private string gameplayMapName = "Gameplay";
        [SerializeField] private string uiMapName = "UI";

        private InputActionMap gameplayMap;
        private InputActionMap uiMap;

        private InputAction moveAction;
        private InputAction lookAction;
        private InputAction jumpAction;
        private InputAction attackAction;
        private InputAction dashAction;
        private InputAction interactAction;
        private InputAction pauseAction;
        private InputAction resumeAction;

        public Vector2 MoveValue { get; private set; }
        public Vector2 LookValue { get; private set; }

        public event Action<Vector2> MoveChanged;
        public event Action<Vector2> LookChanged;
        public event Action JumpPressed;
        public event Action JumpReleased;
        public event Action AttackPressed;
        public event Action DashPressed;
        public event Action InteractPressed;
        public event Action PausePressed;

        private void OnEnable()
        {
            if (actionsAsset == null)
            {
                return;
            }

            BindActions();
            EnableGameplayInput();
        }

        private void OnDisable()
        {
            UnbindActions();
            gameplayMap?.Disable();
            uiMap?.Disable();
        }

        public void Initialize(InputActionAsset asset)
        {
            UnbindActions();
            actionsAsset = asset;
            BindActions();
            EnableGameplayInput();
        }

        public void EnableGameplayInput()
        {
            uiMap?.Disable();
            gameplayMap?.Enable();
        }

        public void EnableUIInput()
        {
            MoveValue = Vector2.zero;
            LookValue = Vector2.zero;
            MoveChanged?.Invoke(Vector2.zero);
            gameplayMap?.Disable();
            uiMap?.Enable();
        }

        private void BindActions()
        {
            if (actionsAsset == null)
            {
                return;
            }

            gameplayMap = actionsAsset.FindActionMap(gameplayMapName, throwIfNotFound: false);
            uiMap = actionsAsset.FindActionMap(uiMapName, throwIfNotFound: false);

            if (gameplayMap != null)
            {
                moveAction = gameplayMap.FindAction("Move", false);
                lookAction = gameplayMap.FindAction("Look", false);
                jumpAction = gameplayMap.FindAction("Jump", false);
                attackAction = gameplayMap.FindAction("Attack", false);
                dashAction = gameplayMap.FindAction("Dash", false);
                interactAction = gameplayMap.FindAction("Interact", false);
                pauseAction = gameplayMap.FindAction("Pause", false);

                if (moveAction != null) { moveAction.performed += OnMove; moveAction.canceled += OnMove; }
                if (lookAction != null) { lookAction.performed += OnLook; lookAction.canceled += OnLook; }
                if (jumpAction != null) { jumpAction.started += OnJumpStarted; jumpAction.canceled += OnJumpCanceled; }
                if (attackAction != null) { attackAction.started += OnAttack; }
                if (dashAction != null) { dashAction.started += OnDash; }
                if (interactAction != null) { interactAction.started += OnInteract; }
                if (pauseAction != null) { pauseAction.started += OnPause; }
            }

            if (uiMap != null)
            {
                resumeAction = uiMap.FindAction("Cancel", false) ?? uiMap.FindAction("Resume", false);
                if (resumeAction != null) { resumeAction.started += OnPause; }
            }
        }

        private void UnbindActions()
        {
            if (moveAction != null) { moveAction.performed -= OnMove; moveAction.canceled -= OnMove; }
            if (lookAction != null) { lookAction.performed -= OnLook; lookAction.canceled -= OnLook; }
            if (jumpAction != null) { jumpAction.started -= OnJumpStarted; jumpAction.canceled -= OnJumpCanceled; }
            if (attackAction != null) { attackAction.started -= OnAttack; }
            if (dashAction != null) { dashAction.started -= OnDash; }
            if (interactAction != null) { interactAction.started -= OnInteract; }
            if (pauseAction != null) { pauseAction.started -= OnPause; }
            if (resumeAction != null) { resumeAction.started -= OnPause; }
        }

        private void OnMove(InputAction.CallbackContext ctx)
        {
            MoveValue = ctx.ReadValue<Vector2>();
            MoveChanged?.Invoke(MoveValue);
        }

        private void OnLook(InputAction.CallbackContext ctx)
        {
            LookValue = ctx.ReadValue<Vector2>();
            LookChanged?.Invoke(LookValue);
        }

        private void OnJumpStarted(InputAction.CallbackContext _) => JumpPressed?.Invoke();
        private void OnJumpCanceled(InputAction.CallbackContext _) => JumpReleased?.Invoke();
        private void OnAttack(InputAction.CallbackContext _) => AttackPressed?.Invoke();
        private void OnDash(InputAction.CallbackContext _) => DashPressed?.Invoke();
        private void OnInteract(InputAction.CallbackContext _) => InteractPressed?.Invoke();
        private void OnPause(InputAction.CallbackContext _) => PausePressed?.Invoke();
    }
}
```

---

## 2. Helper de Screen Shake (Cinemachine 3)

```csharp
using Unity.Cinemachine;
using UnityEngine;

namespace Game.CameraRig
{
    [RequireComponent(typeof(CinemachineImpulseSource))]
    public sealed class CameraShakeTrigger : MonoBehaviour
    {
        [SerializeField] private float defaultForce = 0.35f;
        private CinemachineImpulseSource impulseSource;

        private void Awake()
        {
            impulseSource = GetComponent<CinemachineImpulseSource>();
        }

        public void Shake(float multiplier = 1f)
        {
            impulseSource.GenerateImpulse(defaultForce * multiplier);
        }
    }
}
```

> **Compatibilidad Cinemachine 2**: cambia `using Unity.Cinemachine;` por `using Cinemachine;` si `manifest.json` tiene `com.unity.cinemachine` `2.x`.

---

## 3. Esquema recomendado de `InputActionAsset`

| Action Map | Acción | Tipo | Bindings Teclado/Ratón | Bindings Gamepad |
| --- | --- | --- | --- | --- |
| `Gameplay` | `Move` | Value (`Vector2`) | `WASD`, Flechas | `Left Stick` |
| `Gameplay` | `Look` | Value (`Vector2`) | `Mouse Delta` | `Right Stick` |
| `Gameplay` | `Jump` | Button | `Space` | `Button South (A / Cross)` |
| `Gameplay` | `Attack` | Button | `Left Mouse Button` / `J` | `Button West (X / Square)` o `RT` |
| `Gameplay` | `Dash` | Button | `Left Shift` / `K` | `Button East (B / Circle)` o `RB` |
| `Gameplay` | `Interact` | Button | `E` | `Button North (Y / Triangle)` |
| `Gameplay` | `Pause` | Button | `Escape` | `Start / Options` |
| `UI` | `Cancel` | Button | `Escape` | `Start / Button East` |

---

## 4. Recetas de configuración Cinemachine 3

### Platformer / Top-Down 2D
- `Main Camera`: proyección `Orthographic`, componente `CinemachineBrain` (`Update Method: Smart Update`).
- `CM_PlayerFollow`: `CinemachineCamera` con `Tracking Target = Player`:
  - `CinemachinePositionComposer`: `Damping = (0.35, 0.5, 0)`, `Dead Zone = (0.15, 0.2)`.
  - `CinemachineConfiner2D`: `Bounding Shape 2D = LevelBounds` (`PolygonCollider2D` marcado como `Is Trigger`).
  - `CinemachineImpulseListener`: añade respuesta automática a golpes/aterrizajes.

### Third-Person 3D
- `CM_ThirdPerson`: `CinemachineCamera` con `Tracking Target = PlayerCameraRoot`:
  - `CinemachineOrbitalFollow`: `Radius = 5`, `Target Offset = (0, 1.4, 0)`.
  - `CinemachineRotationComposer`: `Damping = (0.5, 0.5)`.
  - `CinemachineInputAxisController`: ligado a `Gameplay/Look`.
  - Añade `CinemachineDeoccluder` (antes `CinemachineCollider` en v2) para evitar atravesar paredes.
