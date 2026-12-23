# Plantillas de IA y Enemigos con FSM (Unity 6)

---

## 1. Máquina de Estados Finita pura (`StateMachine.cs`)

```csharp
namespace Game.AI
{
    public interface IState
    {
        void Enter();
        void Tick(float deltaTime);
        void Exit();
    }

    public sealed class StateMachine
    {
        private IState currentState;

        public IState CurrentState => currentState;

        public void ChangeState(IState nextState)
        {
            if (nextState == null || ReferenceEquals(currentState, nextState))
            {
                return;
            }

            currentState?.Exit();
            currentState = nextState;
            currentState.Enter();
        }

        public void Tick(float deltaTime)
        {
            currentState?.Tick(deltaTime);
        }

        public void Stop()
        {
            currentState?.Exit();
            currentState = null;
        }
    }
}
```

---

## 2. `EnemyConfigSO.cs`

```csharp
using UnityEngine;

namespace Game.AI
{
    [CreateAssetMenu(menuName = "Game/AI/Enemy Config", fileName = "SO_EnemyConfig")]
    public sealed class EnemyConfigSO : ScriptableObject
    {
        [Header("Perception")]
        [Min(0.5f)] public float sightRange = 12f;
        [Range(10f, 180f)] public float sightAngle = 110f;
        [Min(0f)] public float loseSightDelay = 2.5f;

        [Header("Movement")]
        [Min(0.1f)] public float patrolSpeed = 2.4f;
        [Min(0.1f)] public float chaseSpeed = 4.5f;
        [Min(0.05f)] public float repathInterval = 0.25f;

        [Header("Combat")]
        [Min(0.5f)] public float attackRange = 2.0f;
        [Min(0.05f)] public float attackWindup = 0.35f;
        [Min(0.1f)] public float attackCooldown = 1.25f;
        [Min(1f)] public float attackDamage = 15f;
    }
}
```

---

## 3. `VisionSensor.cs` (Zero-Alloc)

```csharp
using UnityEngine;

namespace Game.AI
{
    public sealed class VisionSensor : MonoBehaviour
    {
        [SerializeField] private Transform eyePoint;
        [SerializeField] private LayerMask occlusionMask;

        public bool CanSeeTarget(Transform target, float range, float fovAngleDegrees)
        {
            if (target == null)
            {
                return false;
            }

            Vector3 origin = eyePoint != null ? eyePoint.position : transform.position + Vector3.up * 1.4f;
            Vector3 targetCenter = target.position + Vector3.up * 1.0f;
            Vector3 toTarget = targetCenter - origin;

            if (toTarget.sqrMagnitude > range * range)
            {
                return false;
            }

            Vector3 forward = transform.forward;
            Vector3 flatToTarget = new Vector3(toTarget.x, 0f, toTarget.z).normalized;
            float cosHalfAngle = Mathf.Cos(fovAngleDegrees * 0.5f * Mathf.Deg2Rad);

            if (flatToTarget.sqrMagnitude > 0.0001f && Vector3.Dot(forward, flatToTarget) < cosHalfAngle)
            {
                return false;
            }

            float dist = toTarget.magnitude;
            return !Physics.Raycast(origin, toTarget / dist, dist, occlusionMask, QueryTriggerInteraction.Ignore);
        }
    }
}
```

---

## 4. `EnemyBrain.cs` + Estados (`Patrol`, `Chase`, `Attack`)

```csharp
using Game.Combat;
using UnityEngine;
using UnityEngine.AI;

namespace Game.AI
{
    [RequireComponent(typeof(NavMeshAgent), typeof(HealthComponent), typeof(VisionSensor))]
    public sealed class EnemyBrain : MonoBehaviour
    {
        [SerializeField] private EnemyConfigSO config;
        [SerializeField] private Transform[] patrolPoints;
        [SerializeField] private Transform target;

        private NavMeshAgent agent;
        private HealthComponent health;
        private VisionSensor sensor;
        private readonly StateMachine fsm = new();

        private PatrolState patrolState;
        private ChaseState chaseState;
        private AttackState attackState;

        public EnemyConfigSO Config => config;
        public NavMeshAgent Agent => agent;
        public VisionSensor Sensor => sensor;
        public Transform Target => target;
        public Transform[] PatrolPoints => patrolPoints;

        private void Awake()
        {
            agent = GetComponent<NavMeshAgent>();
            health = GetComponent<HealthComponent>();
            sensor = GetComponent<VisionSensor>();

            patrolState = new PatrolState(this, fsm, chaseStateRef: () => chaseState);
            chaseState = new ChaseState(this, fsm, () => patrolState, () => attackState);
            attackState = new AttackState(this, fsm, () => chaseState);
        }

        private void OnEnable()
        {
            health.Died += HandleDeath;
        }

        private void OnDisable()
        {
            health.Died -= HandleDeath;
        }

        private void Start()
        {
            if (target == null)
            {
                GameObject player = GameObject.FindWithTag("Player");
                if (player != null)
                {
                    target = player.transform;
                }
            }

            fsm.ChangeState(patrolState);
        }

        private void Update()
        {
            if (!health.IsDead)
            {
                fsm.Tick(Time.deltaTime);
            }
        }

        public void SetTarget(Transform newTarget)
        {
            target = newTarget;
        }

        public bool CanSeePlayer()
        {
            return sensor.CanSeeTarget(target, config.sightRange, config.sightAngle);
        }

        private void HandleDeath()
        {
            fsm.Stop();
            if (agent.isOnNavMesh)
            {
                agent.isStopped = true;
            }
            agent.enabled = false;

            if (TryGetComponent(out Collider col))
            {
                col.enabled = false;
            }
        }

        private void OnDrawGizmosSelected()
        {
            if (config == null)
            {
                return;
            }

            Gizmos.color = Color.yellow;
            Gizmos.DrawWireSphere(transform.position, config.sightRange);

            Vector3 leftRay = Quaternion.Euler(0f, -config.sightAngle * 0.5f, 0f) * transform.forward;
            Vector3 rightRay = Quaternion.Euler(0f, config.sightAngle * 0.5f, 0f) * transform.forward;
            Gizmos.color = new Color(1f, 0.8f, 0f, 0.9f);
            Gizmos.DrawLine(transform.position, transform.position + leftRay * config.sightRange);
            Gizmos.DrawLine(transform.position, transform.position + rightRay * config.sightRange);

            Gizmos.color = Color.red;
            Gizmos.DrawWireSphere(transform.position, config.attackRange);
        }
    }

    internal sealed class PatrolState : IState
    {
        private readonly EnemyBrain brain;
        private readonly StateMachine fsm;
        private readonly System.Func<IState> chaseStateRef;
        private int waypointIndex;

        public PatrolState(EnemyBrain brain, StateMachine fsm, System.Func<IState> chaseStateRef)
        {
            this.brain = brain;
            this.fsm = fsm;
            this.chaseStateRef = chaseStateRef;
        }

        public void Enter()
        {
            brain.Agent.speed = brain.Config.patrolSpeed;
            if (brain.Agent.isOnNavMesh)
            {
                brain.Agent.isStopped = false;
            }
            GoToCurrentWaypoint();
        }

        public void Tick(float deltaTime)
        {
            if (brain.CanSeePlayer())
            {
                fsm.ChangeState(chaseStateRef());
                return;
            }

            if (brain.PatrolPoints == null || brain.PatrolPoints.Length == 0 || !brain.Agent.isOnNavMesh)
            {
                return;
            }

            if (!brain.Agent.pathPending && brain.Agent.remainingDistance <= 0.5f)
            {
                waypointIndex = (waypointIndex + 1) % brain.PatrolPoints.Length;
                GoToCurrentWaypoint();
            }
        }

        public void Exit() { }

        private void GoToCurrentWaypoint()
        {
            if (brain.PatrolPoints == null || brain.PatrolPoints.Length == 0 || !brain.Agent.isOnNavMesh)
            {
                return;
            }

            Transform pt = brain.PatrolPoints[waypointIndex];
            if (pt != null)
            {
                brain.Agent.SetDestination(pt.position);
            }
        }
    }

    internal sealed class ChaseState : IState
    {
        private readonly EnemyBrain brain;
        private readonly StateMachine fsm;
        private readonly System.Func<IState> patrolStateRef;
        private readonly System.Func<IState> attackStateRef;
        private float repathTimer;
        private float lostSightTimer;

        public ChaseState(
            EnemyBrain brain,
            StateMachine fsm,
            System.Func<IState> patrolStateRef,
            System.Func<IState> attackStateRef)
        {
            this.brain = brain;
            this.fsm = fsm;
            this.patrolStateRef = patrolStateRef;
            this.attackStateRef = attackStateRef;
        }

        public void Enter()
        {
            brain.Agent.speed = brain.Config.chaseSpeed;
            if (brain.Agent.isOnNavMesh)
            {
                brain.Agent.isStopped = false;
            }
            repathTimer = 0f;
            lostSightTimer = 0f;
        }

        public void Tick(float deltaTime)
        {
            if (brain.Target == null)
            {
                fsm.ChangeState(patrolStateRef());
                return;
            }

            if (brain.CanSeePlayer())
            {
                lostSightTimer = 0f;
            }
            else
            {
                lostSightTimer += deltaTime;
                if (lostSightTimer >= brain.Config.loseSightDelay)
                {
                    fsm.ChangeState(patrolStateRef());
                    return;
                }
            }

            float sqrDist = (brain.Target.position - brain.transform.position).sqrMagnitude;
            if (sqrDist <= brain.Config.attackRange * brain.Config.attackRange)
            {
                fsm.ChangeState(attackStateRef());
                return;
            }

            repathTimer -= deltaTime;
            if (repathTimer <= 0f && brain.Agent.isOnNavMesh)
            {
                brain.Agent.SetDestination(brain.Target.position);
                repathTimer = brain.Config.repathInterval;
            }
        }

        public void Exit() { }
    }

    internal sealed class AttackState : IState
    {
        private readonly EnemyBrain brain;
        private readonly StateMachine fsm;
        private readonly System.Func<IState> chaseStateRef;
        private float timer;
        private bool struckThisCycle;

        public AttackState(EnemyBrain brain, StateMachine fsm, System.Func<IState> chaseStateRef)
        {
            this.brain = brain;
            this.fsm = fsm;
            this.chaseStateRef = chaseStateRef;
        }

        public void Enter()
        {
            if (brain.Agent.isOnNavMesh)
            {
                brain.Agent.isStopped = true;
            }
            timer = 0f;
            struckThisCycle = false;
        }

        public void Tick(float deltaTime)
        {
            if (brain.Target == null)
            {
                fsm.ChangeState(chaseStateRef());
                return;
            }

            Vector3 dir = brain.Target.position - brain.transform.position;
            dir.y = 0f;
            if (dir.sqrMagnitude > 0.001f)
            {
                brain.transform.rotation = Quaternion.Slerp(
                    brain.transform.rotation,
                    Quaternion.LookRotation(dir),
                    deltaTime * 10f
                );
            }

            timer += deltaTime;

            if (!struckThisCycle && timer >= brain.Config.attackWindup)
            {
                struckThisCycle = true;
                float sqrDist = (brain.Target.position - brain.transform.position).sqrMagnitude;
                float reach = brain.Config.attackRange + 0.5f;
                if (sqrDist <= reach * reach && brain.Target.TryGetComponent(out IDamageable target))
                {
                    target.ApplyDamage(new DamageInfo(brain.Config.attackDamage, brain.Target.position, dir, 4f, brain.gameObject));
                }
            }

            if (timer >= brain.Config.attackWindup + brain.Config.attackCooldown)
            {
                fsm.ChangeState(chaseStateRef());
            }
        }

        public void Exit() { }
    }
}
```
