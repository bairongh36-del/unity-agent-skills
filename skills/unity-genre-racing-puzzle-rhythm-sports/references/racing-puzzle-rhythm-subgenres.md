# Plantillas de Racing, Puzzle y Rhythm (Unity 6)

---

## 1. Racing Arcade: `ArcadeVehicleController.cs` (Unity 6)

> **Unity 2022.3 LTS**: reemplaza `rb.linearVelocity` por `rb.velocity`.

```csharp
using UnityEngine;

namespace Game.Genres.RacingPuzzle
{
    [RequireComponent(typeof(Rigidbody))]
    public sealed class ArcadeVehicleController : MonoBehaviour
    {
        [SerializeField, Min(1f)] private float acceleration = 28f;
        [SerializeField, Min(1f)] private float maxSpeed = 24f;
        [SerializeField, Min(10f)] private float steeringDegreesPerSec = 110f;
        [SerializeField, Range(0f, 1f)] private float lateralGrip = 0.88f;

        private Rigidbody rb;
        private float throttleInput;
        private float steerInput;

        public float CurrentSpeed => Vector3.Dot(rb.linearVelocity, transform.forward);

        private void Awake()
        {
            rb = GetComponent<Rigidbody>();
            rb.centerOfMass = new Vector3(0f, -0.35f, 0f);
        }

        public void SetInputs(float throttle, float steer)
        {
            throttleInput = Mathf.Clamp(throttle, -1f, 1f);
            steerInput = Mathf.Clamp(steer, -1f, 1f);
        }

        private void FixedUpdate()
        {
            // Impulso longitudinal
            if (Mathf.Abs(throttleInput) > 0.01f)
            {
                rb.AddForce(transform.forward * (throttleInput * acceleration), ForceMode.Acceleration);
            }

            // Giro proporcional a la velocidad (evita girar en el sitio como tanque)
            float forwardSpeed = Vector3.Dot(rb.linearVelocity, transform.forward);
            float speedFactor = Mathf.Clamp01(Mathf.Abs(forwardSpeed) / 3.5f);
            float directionSign = forwardSpeed >= -0.1f ? 1f : -1f;
            float yawDelta = steerInput * steeringDegreesPerSec * speedFactor * directionSign * Time.fixedDeltaTime;
            rb.MoveRotation(rb.rotation * Quaternion.Euler(0f, yawDelta, 0f));

            // Cancelación parcial de derrape lateral (drift controlable)
            Vector3 velocity = rb.linearVelocity;
            Vector3 lateralVel = Vector3.Project(velocity, transform.right);
            Vector3 forwardVel = Vector3.Project(velocity, transform.forward);
            if (forwardVel.magnitude > maxSpeed)
            {
                forwardVel = forwardVel.normalized * maxSpeed;
            }

            Vector3 verticalVel = new Vector3(0f, velocity.y, 0f);
            rb.linearVelocity = forwardVel + lateralVel * (1f - lateralGrip) + verticalVel;
        }
    }
}
```

---

## 2. Racing: `LapCheckpointTracker.cs` (anti-atajos)

```csharp
using System;

namespace Game.Genres.RacingPuzzle
{
    public sealed class LapCheckpointTracker
    {
        public int TotalCheckpoints { get; }
        public int TotalLaps { get; }
        public int CurrentLap { get; private set; } = 1;
        public int NextCheckpointIndex { get; private set; }
        public bool IsFinished { get; private set; }

        public event Action<int> LapCompleted;
        public event Action RaceFinished;

        public LapCheckpointTracker(int totalCheckpoints, int totalLaps)
        {
            TotalCheckpoints = Math.Max(1, totalCheckpoints);
            TotalLaps = Math.Max(1, totalLaps);
        }

        public bool RegisterCheckpoint(int checkpointIndex)
        {
            if (IsFinished || checkpointIndex != NextCheckpointIndex)
            {
                return false;
            }

            NextCheckpointIndex++;
            if (NextCheckpointIndex >= TotalCheckpoints)
            {
                NextCheckpointIndex = 0;
                LapCompleted?.Invoke(CurrentLap);

                if (CurrentLap >= TotalLaps)
                {
                    IsFinished = true;
                    RaceFinished?.Invoke();
                }
                else
                {
                    CurrentLap++;
                }
            }

            return true;
        }
    }
}
```

---

## 3. Rhythm: `DspRhythmConductor.cs` (exacto con `AudioSettings.dspTime`)

```csharp
using UnityEngine;

namespace Game.Genres.RacingPuzzle
{
    public enum HitGrade { Miss, Good, Great, Perfect }

    public sealed class DspRhythmConductor : MonoBehaviour
    {
        [SerializeField] private AudioSource musicSource;
        [SerializeField, Min(1f)] private float bpm = 120f;
        [SerializeField] private double firstBeatOffsetSeconds;
        [SerializeField] private double calibrationOffsetSeconds;

        private double dspSongStartTime;
        private bool isPlaying;

        public double SecondsPerBeat => 60.0 / Mathf.Max(1f, bpm);
        public double SongPositionSeconds => isPlaying
            ? (AudioSettings.dspTime - dspSongStartTime - firstBeatOffsetSeconds - calibrationOffsetSeconds)
            : 0.0;
        public double SongPositionInBeats => SongPositionSeconds / SecondsPerBeat;

        public void StartSong(double leadInSeconds = 0.25)
        {
            if (musicSource == null || musicSource.clip == null)
            {
                return;
            }

            dspSongStartTime = AudioSettings.dspTime + leadInSeconds;
            musicSource.PlayScheduled(dspSongStartTime);
            isPlaying = true;
        }

        public HitGrade JudgeHit(double noteTargetTimeSeconds)
        {
            double absErrorMs = System.Math.Abs(SongPositionSeconds - noteTargetTimeSeconds) * 1000.0;
            if (absErrorMs <= 45.0) return HitGrade.Perfect;
            if (absErrorMs <= 90.0) return HitGrade.Great;
            if (absErrorMs <= 140.0) return HitGrade.Good;
            return HitGrade.Miss;
        }
    }
}
```

---

## 4. Puzzle: `UndoCommandStack.cs` (Command Pattern puro)

```csharp
using System.Collections.Generic;

namespace Game.Genres.RacingPuzzle
{
    public interface IReversibleCommand
    {
        void Execute();
        void Undo();
    }

    public sealed class UndoCommandStack
    {
        private readonly Stack<IReversibleCommand> history = new();
        private readonly Stack<IReversibleCommand> redoStack = new();

        public int UndoCount => history.Count;
        public int RedoCount => redoStack.Count;

        public void Do(IReversibleCommand command)
        {
            if (command == null)
            {
                return;
            }

            command.Execute();
            history.Push(command);
            redoStack.Clear();
        }

        public bool Undo()
        {
            if (history.Count == 0)
            {
                return false;
            }

            IReversibleCommand cmd = history.Pop();
            cmd.Undo();
            redoStack.Push(cmd);
            return true;
        }

        public bool Redo()
        {
            if (redoStack.Count == 0)
            {
                return false;
            }

            IReversibleCommand cmd = redoStack.Pop();
            cmd.Execute();
            history.Push(cmd);
            return true;
        }

        public void Clear()
        {
            history.Clear();
            redoStack.Clear();
        }
    }
}
```
