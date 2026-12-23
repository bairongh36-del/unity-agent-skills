# Recetas de Controladores de Jugador (Unity 6)

---

## 1. Tabla de valores iniciales de "Game Feel" (Platformer 2D)

| Parámetro | Valor inicial | Efecto |
| --- | --- | --- |
| `maxSpeed` | `8.5` | Velocidad horizontal base |
| `groundAcceleration` | `65` | Respuesta rápida al arrancar |
| `groundDeceleration` | `75` | Parada precisa sin resbalar |
| `airAcceleration` | `40` | Buen control en aire |
| `jumpSpeed` | `14.5` | Impulso vertical del salto |
| `fallGravityMultiplier` | `1.9` | Caída ágil y contundente |
| `jumpCutMultiplier` | `0.5` | Salto corto al soltar rápido |
| `coyoteTime` | `0.12` s | Perdón tras salir de un borde |
| `jumpBufferTime` | `0.12` s | Perdón al pulsar salto antes de aterrizar |
| `maxFallSpeed` | `20` | Evita atravesar suelos finos |

---

## 2. `MovementConfigSO.cs`

```csharp
using UnityEngine;

namespace Game.Player
{
    [CreateAssetMenu(menuName = "Game/Player/Movement Config", fileName = "SO_MovementConfig")]
    public sealed class MovementConfigSO : ScriptableObject
    {
        [Header("Horizontal")]
        [Min(0.1f)] public float maxSpeed = 8.5f;
        [Min(0.1f)] public float groundAcceleration = 65f;
        [Min(0.1f)] public float groundDeceleration = 75f;
        [Min(0.1f)] public float airAcceleration = 40f;

        [Header("Jump (2D / 3D)")]
        [Min(0.1f)] public float jumpSpeed = 14.5f;
        [Min(1f)] public float fallGravityMultiplier = 1.9f;
        [Range(0.1f, 1f)] public float jumpCutMultiplier = 0.5f;
        [Min(0f)] public float coyoteTime = 0.12f;
        [Min(0f)] public float jumpBufferTime = 0.12f;
        [Min(1f)] public float maxFallSpeed = 20f;

        [Header("3D Rotation & Gravity")]
        [Min(0.01f)] public float rotationSmoothTime = 0.10f;
        public float gravity = -25f;
    }
}
```

---

## 3. `Platformer2DController.cs` (Unity 6)

> **Unity 2022.3 LTS**: sustituye `rb.linearVelocity` por `rb.velocity`.

```csharp
using System;
using Game.Input;
using UnityEngine;

namespace Game.Player
{
    [RequireComponent(typeof(Rigidbody2D))]
    public sealed class Platformer2DController : MonoBehaviour
    {
        [SerializeField] private InputReaderSO inputReader;
        [SerializeField] private MovementConfigSO config;
        [SerializeField] private Transform groundCheck;
        [SerializeField] private Vector2 groundCheckSize = new(0.65f, 0.15f);
        [SerializeField] private LayerMask groundLayer;

        private Rigidbody2D rb;
        private float baseGravityScale;
        private float coyoteTimer;
        private float jumpBufferTimer;
        private bool isGrounded;
        private bool wasGrounded;
        private float horizontalInput;

        public event Action Jumped;
        public event Action Landed;

        public bool IsGrounded => isGrounded;
        public int FacingDirection { get; private set; } = 1;

        private void Awake()
        {
            rb = GetComponent<Rigidbody2D>();
            rb.freezeRotation = true;
            baseGravityScale = rb.gravityScale;
        }

        private void OnEnable()
        {
            if (inputReader == null)
            {
                return;
            }

            inputReader.MoveChanged += HandleMove;
            inputReader.JumpPressed += HandleJumpPressed;
            inputReader.JumpReleased += HandleJumpReleased;
        }

        private void OnDisable()
        {
            if (inputReader == null)
            {
                return;
            }

            inputReader.MoveChanged -= HandleMove;
            inputReader.JumpPressed -= HandleJumpPressed;
            inputReader.JumpReleased -= HandleJumpReleased;
        }

        private void Update()
        {
            if (coyoteTimer > 0f)
            {
                coyoteTimer -= Time.deltaTime;
            }

            if (jumpBufferTimer > 0f)
            {
                jumpBufferTimer -= Time.deltaTime;
            }
        }

        private void FixedUpdate()
        {
            CheckGround();
            ApplyHorizontalMovement();
            TryExecuteJump();
            ApplyBetterGravity();
        }

        private void HandleMove(Vector2 input)
        {
            horizontalInput = Mathf.Clamp(input.x, -1f, 1f);
            if (Mathf.Abs(horizontalInput) > 0.01f)
            {
                FacingDirection = horizontalInput > 0f ? 1 : -1;
            }
        }

        private void HandleJumpPressed()
        {
            jumpBufferTimer = config.jumpBufferTime;
        }

        private void HandleJumpReleased()
        {
            Vector2 velocity = rb.linearVelocity;
            if (velocity.y > 0f)
            {
                rb.linearVelocity = new Vector2(velocity.x, velocity.y * config.jumpCutMultiplier);
            }
        }

        private void CheckGround()
        {
            Vector2 origin = groundCheck != null ? groundCheck.position : transform.position;
            isGrounded = Physics2D.OverlapBox(origin, groundCheckSize, 0f, groundLayer) != null;

            if (isGrounded)
            {
                coyoteTimer = config.coyoteTime;
                if (!wasGrounded)
                {
                    Landed?.Invoke();
                }
            }

            wasGrounded = isGrounded;
        }

        private void ApplyHorizontalMovement()
        {
            Vector2 velocity = rb.linearVelocity;
            float targetSpeed = horizontalInput * config.maxSpeed;
            float accel = isGrounded
                ? (Mathf.Abs(targetSpeed) > 0.01f ? config.groundAcceleration : config.groundDeceleration)
                : config.airAcceleration;

            velocity.x = Mathf.MoveTowards(velocity.x, targetSpeed, accel * Time.fixedDeltaTime);
            rb.linearVelocity = velocity;
        }

        private void TryExecuteJump()
        {
            if (jumpBufferTimer <= 0f || coyoteTimer <= 0f)
            {
                return;
            }

            Vector2 velocity = rb.linearVelocity;
            velocity.y = config.jumpSpeed;
            rb.linearVelocity = velocity;

            jumpBufferTimer = 0f;
            coyoteTimer = 0f;
            Jumped?.Invoke();
        }

        private void ApplyBetterGravity()
        {
            Vector2 velocity = rb.linearVelocity;
            rb.gravityScale = velocity.y < -0.05f
                ? baseGravityScale * config.fallGravityMultiplier
                : baseGravityScale;

            if (velocity.y < -config.maxFallSpeed)
            {
                velocity.y = -config.maxFallSpeed;
                rb.linearVelocity = velocity;
            }
        }

        private void OnDrawGizmosSelected()
        {
            Vector3 origin = groundCheck != null ? groundCheck.position : transform.position;
            Gizmos.color = isGrounded ? Color.green : Color.yellow;
            Gizmos.DrawWireCube(origin, groundCheckSize);
        }
    }
}
```

---

## 4. `ThirdPersonController.cs` (Unity 6 `CharacterController`)

```csharp
using System;
using Game.Input;
using UnityEngine;

namespace Game.Player
{
    [RequireComponent(typeof(CharacterController))]
    public sealed class ThirdPersonController : MonoBehaviour
    {
        [SerializeField] private InputReaderSO inputReader;
        [SerializeField] private MovementConfigSO config;
        [SerializeField] private Transform cameraTransform;

        private CharacterController controller;
        private Vector2 moveInput;
        private float verticalVelocity;
        private float turnVelocity;
        private float coyoteTimer;
        private float jumpBufferTimer;

        public event Action Jumped;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
        }

        private void Start()
        {
            if (cameraTransform == null && Camera.main != null)
            {
                cameraTransform = Camera.main.transform;
            }
        }

        private void OnEnable()
        {
            if (inputReader == null)
            {
                return;
            }

            inputReader.MoveChanged += HandleMove;
            inputReader.JumpPressed += HandleJumpPressed;
        }

        private void OnDisable()
        {
            if (inputReader == null)
            {
                return;
            }

            inputReader.MoveChanged -= HandleMove;
            inputReader.JumpPressed -= HandleJumpPressed;
        }

        private void Update()
        {
            UpdateTimers();
            Vector3 horizontalMove = ComputeCameraRelativeDirection() * config.maxSpeed;
            UpdateVerticalMotion();
            controller.Move((horizontalMove + Vector3.up * verticalVelocity) * Time.deltaTime);
        }

        private void HandleMove(Vector2 input) => moveInput = Vector2.ClampMagnitude(input, 1f);
        private void HandleJumpPressed() => jumpBufferTimer = config.jumpBufferTime;

        private void UpdateTimers()
        {
            if (controller.isGrounded)
            {
                coyoteTimer = config.coyoteTime;
                if (verticalVelocity < 0f)
                {
                    verticalVelocity = -2f;
                }
            }
            else if (coyoteTimer > 0f)
            {
                coyoteTimer -= Time.deltaTime;
            }

            if (jumpBufferTimer > 0f)
            {
                jumpBufferTimer -= Time.deltaTime;
            }
        }

        private Vector3 ComputeCameraRelativeDirection()
        {
            if (moveInput.sqrMagnitude < 0.001f)
            {
                return Vector3.zero;
            }

            float camYaw = cameraTransform != null ? cameraTransform.eulerAngles.y : 0f;
            float targetAngle = Mathf.Atan2(moveInput.x, moveInput.y) * Mathf.Rad2Deg + camYaw;
            float smoothAngle = Mathf.SmoothDampAngle(
                transform.eulerAngles.y,
                targetAngle,
                ref turnVelocity,
                config.rotationSmoothTime
            );

            transform.rotation = Quaternion.Euler(0f, smoothAngle, 0f);
            return Quaternion.Euler(0f, targetAngle, 0f) * Vector3.forward;
        }

        private void UpdateVerticalMotion()
        {
            if (jumpBufferTimer > 0f && coyoteTimer > 0f)
            {
                verticalVelocity = Mathf.Sqrt(2f * Mathf.Abs(config.gravity) * Mathf.Max(0.5f, config.jumpSpeed * 0.25f));
                jumpBufferTimer = 0f;
                coyoteTimer = 0f;
                Jumped?.Invoke();
            }

            float gravityFactor = verticalVelocity < 0f ? config.fallGravityMultiplier : 1f;
            verticalVelocity += config.gravity * gravityFactor * Time.deltaTime;
            verticalVelocity = Mathf.Max(verticalVelocity, -config.maxFallSpeed);
        }
    }
}
```
