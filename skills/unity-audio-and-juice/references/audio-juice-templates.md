# Plantillas de Audio y Game Juice (Unity 6)

---

## 1. `SoundCueSO.cs`

```csharp
using UnityEngine;
using UnityEngine.Audio;

namespace Game.Audio
{
    [CreateAssetMenu(menuName = "Game/Audio/Sound Cue", fileName = "SO_SFX_")]
    public sealed class SoundCueSO : ScriptableObject
    {
        [SerializeField] private AudioClip[] clips;
        [SerializeField] private AudioMixerGroup mixerGroup;
        [SerializeField, Range(0f, 1f)] private float minVolume = 0.85f;
        [SerializeField, Range(0f, 1f)] private float maxVolume = 1.0f;
        [SerializeField, Range(0.5f, 1.5f)] private float minPitch = 0.94f;
        [SerializeField, Range(0.5f, 1.5f)] private float maxPitch = 1.06f;
        [SerializeField, Range(0f, 1f)] private float spatialBlend;
        [SerializeField, Min(0f)] private float minIntervalSeconds = 0.04f;

        private int lastIndex = -1;

        public AudioMixerGroup MixerGroup => mixerGroup;
        public float SpatialBlend => spatialBlend;
        public float MinIntervalSeconds => minIntervalSeconds;

        public AudioClip PickRandomClip()
        {
            if (clips == null || clips.Length == 0)
            {
                return null;
            }

            if (clips.Length == 1)
            {
                return clips[0];
            }

            int index = Random.Range(0, clips.Length);
            if (index == lastIndex)
            {
                index = (index + 1) % clips.Length;
            }

            lastIndex = index;
            return clips[index];
        }

        public float PickVolume() => Random.Range(minVolume, Mathf.Max(minVolume, maxVolume));
        public float PickPitch() => Random.Range(minPitch, Mathf.Max(minPitch, maxPitch));
    }
}
```

---

## 2. `AudioPoolService.cs` (`ObjectPool<AudioSource>`)

```csharp
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Pool;

namespace Game.Audio
{
    public sealed class AudioPoolService : MonoBehaviour
    {
        [SerializeField] private int defaultCapacity = 12;
        [SerializeField] private int maxSize = 40;

        private ObjectPool<AudioSource> pool;
        private readonly Dictionary<int, float> lastPlayedAt = new();

        private void Awake()
        {
            pool = new ObjectPool<AudioSource>(
                createFunc: CreateSource,
                actionOnGet: src => src.gameObject.SetActive(true),
                actionOnRelease: src =>
                {
                    src.Stop();
                    src.clip = null;
                    src.gameObject.SetActive(false);
                },
                actionOnDestroy: src =>
                {
                    if (src != null)
                    {
                        Destroy(src.gameObject);
                    }
                },
                collectionCheck: false,
                defaultCapacity: defaultCapacity,
                maxSize: maxSize
            );
        }

        public void Play(SoundCueSO cue, Vector3 position)
        {
            if (cue == null)
            {
                return;
            }

            int cueId = cue.GetInstanceID();
            float now = Time.unscaledTime;
            if (cue.MinIntervalSeconds > 0f &&
                lastPlayedAt.TryGetValue(cueId, out float last) &&
                now - last < cue.MinIntervalSeconds)
            {
                return;
            }

            AudioClip clip = cue.PickRandomClip();
            if (clip == null)
            {
                return;
            }

            lastPlayedAt[cueId] = now;

            AudioSource src = pool.Get();
            src.transform.position = position;
            src.outputAudioMixerGroup = cue.MixerGroup;
            src.spatialBlend = cue.SpatialBlend;
            src.volume = cue.PickVolume();
            src.pitch = cue.PickPitch();
            src.clip = clip;
            src.Play();

            float duration = clip.length / Mathf.Max(0.1f, Mathf.Abs(src.pitch));
            StartCoroutine(ReleaseAfterDelay(src, duration + 0.05f));
        }

        private AudioSource CreateSource()
        {
            var go = new GameObject("PooledAudioSource");
            go.transform.SetParent(transform, worldPositionStays: false);
            var src = go.AddComponent<AudioSource>();
            src.playOnAwake = false;
            return src;
        }

        private IEnumerator ReleaseAfterDelay(AudioSource src, float seconds)
        {
            yield return new WaitForSecondsRealtime(seconds);
            if (src != null && src.gameObject.activeSelf)
            {
                pool.Release(src);
            }
        }
    }
}
```

---

## 3. `AudioMixerVolumeUtility.cs` (escala logarítmica dB)

```csharp
using UnityEngine;
using UnityEngine.Audio;

namespace Game.Audio
{
    public static class AudioMixerVolumeUtility
    {
        public static void SetLinearVolume(AudioMixer mixer, string exposedParameter, float linear01)
        {
            if (mixer == null || string.IsNullOrEmpty(exposedParameter))
            {
                return;
            }

            float clamped = Mathf.Clamp(linear01, 0.0001f, 1f);
            float decibels = Mathf.Log10(clamped) * 20f;
            mixer.SetFloat(exposedParameter, decibels);
        }
    }
}
```

---

## 4. `HitstopService.cs` (seguro ante cancelaciones y pausa)

```csharp
using System.Collections;
using UnityEngine;

namespace Game.Juice
{
    public sealed class HitstopService : MonoBehaviour
    {
        private Coroutine activeRoutine;
        private float cachedTimeScale = 1f;
        private bool isFrozen;

        private void OnDisable()
        {
            RestoreTimeScale();
        }

        public void Trigger(float durationSeconds = 0.045f, float slowScale = 0.02f)
        {
            if (durationSeconds <= 0f || !isActiveAndEnabled)
            {
                return;
            }

            if (!isFrozen)
            {
                cachedTimeScale = Time.timeScale;
                if (cachedTimeScale <= 0f)
                {
                    return; // Ya está en pausa.
                }
            }

            if (activeRoutine != null)
            {
                StopCoroutine(activeRoutine);
            }

            activeRoutine = StartCoroutine(FreezeRoutine(durationSeconds, Mathf.Clamp(slowScale, 0f, 1f)));
        }

        private IEnumerator FreezeRoutine(float duration, float slowScale)
        {
            isFrozen = true;
            Time.timeScale = slowScale;
            yield return new WaitForSecondsRealtime(duration);
            RestoreTimeScale();
        }

        private void RestoreTimeScale()
        {
            if (!isFrozen)
            {
                return;
            }

            Time.timeScale = cachedTimeScale > 0f ? cachedTimeScale : 1f;
            isFrozen = false;
            activeRoutine = null;
        }
    }
}
```

---

## 5. `SquashAndStretch.cs` (solo sobre el Transform visual hijo)

```csharp
using System.Collections;
using UnityEngine;

namespace Game.Juice
{
    public sealed class SquashAndStretch : MonoBehaviour
    {
        [SerializeField] private Transform visualRoot;
        [SerializeField, Min(0.04f)] private float returnDuration = 0.14f;

        private Vector3 baseScale = Vector3.one;
        private Coroutine activeRoutine;

        private void Awake()
        {
            if (visualRoot == null)
            {
                visualRoot = transform;
            }
            baseScale = visualRoot.localScale;
        }

        public void Pulse(Vector3 scaleMultiplier)
        {
            if (visualRoot == null || !isActiveAndEnabled)
            {
                return;
            }

            if (activeRoutine != null)
            {
                StopCoroutine(activeRoutine);
            }

            activeRoutine = StartCoroutine(AnimateToBase(Vector3.Scale(baseScale, scaleMultiplier)));
        }

        private IEnumerator AnimateToBase(Vector3 startScale)
        {
            visualRoot.localScale = startScale;
            float elapsed = 0f;

            while (elapsed < returnDuration)
            {
                elapsed += Time.deltaTime;
                float t = Mathf.Clamp01(elapsed / returnDuration);
                float eased = 1f - Mathf.Pow(1f - t, 3f); // EaseOutCubic
                visualRoot.localScale = Vector3.LerpUnclamped(startScale, baseScale, eased);
                yield return null;
            }

            visualRoot.localScale = baseScale;
            activeRoutine = null;
        }
    }
}
```
