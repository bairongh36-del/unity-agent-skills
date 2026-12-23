# Recetas de Shaders HLSL URP y Render Graph (Unity 6)

---

## 1. Shader URP Unlit con Hit-Flash y Dissolve (SRP Batcher compatible)

Guárdalo en `Assets/_Project/Art/Shaders/URP_HitFlashDissolve.shader`.

```hlsl
Shader "Game/URP/HitFlashDissolve"
{
    Properties
    {
        [MainTexture] _BaseMap ("Base Map", 2D) = "white" {}
        [MainColor] _BaseColor ("Base Color", Color) = (1, 1, 1, 1)
        _NoiseMap ("Noise Map", 2D) = "gray" {}
        _FlashColor ("Flash Color", Color) = (1, 1, 1, 1)
        _FlashAmount ("Flash Amount", Range(0, 1)) = 0
        _DissolveAmount ("Dissolve Amount", Range(0, 1)) = 0
        _EdgeWidth ("Edge Width", Range(0, 0.25)) = 0.06
        [HDR] _EdgeColor ("Edge Color", Color) = (1, 0.45, 0.05, 1)
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Opaque"
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "AlphaTest"
        }

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);
            TEXTURE2D(_NoiseMap);
            SAMPLER(sampler_NoiseMap);

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseMap_ST;
                half4 _BaseColor;
                half4 _FlashColor;
                half _FlashAmount;
                half _DissolveAmount;
                half _EdgeWidth;
                half4 _EdgeColor;
            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                OUT.positionHCS = TransformObjectToHClip(IN.positionOS.xyz);
                OUT.uv = TRANSFORM_TEX(IN.uv, _BaseMap);
                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                half noise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, IN.uv).r;
                if (_DissolveAmount > 0.001h)
                {
                    clip(noise - _DissolveAmount);
                }

                half4 col = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, IN.uv) * _BaseColor;

                half edge = (_DissolveAmount > 0.001h)
                    ? 1.0h - smoothstep(_DissolveAmount, _DissolveAmount + _EdgeWidth, noise)
                    : 0.0h;

                col.rgb = lerp(col.rgb, _EdgeColor.rgb, edge);
                col.rgb = lerp(col.rgb, _FlashColor.rgb, _FlashAmount);
                return col;
            }
            ENDHLSL
        }
    }

    FallBack "Hidden/Universal Render Pipeline/FallbackError"
}
```

> **Tip**: en Unity 6, verifica en el Inspector del shader que aparezca **"SRP Batcher: compatible"**.

---

## 2. `HitFlashFeedback.cs` (Cero cloning de materiales)

```csharp
using System.Collections;
using UnityEngine;

namespace Game.Visuals
{
    [RequireComponent(typeof(Renderer))]
    public sealed class HitFlashFeedback : MonoBehaviour
    {
        private static readonly int FlashAmountId = Shader.PropertyToID("_FlashAmount");

        [SerializeField, Min(0.02f)] private float flashDuration = 0.10f;

        private Renderer targetRenderer;
        private MaterialPropertyBlock propertyBlock;
        private Coroutine activeRoutine;

        private void Awake()
        {
            targetRenderer = GetComponent<Renderer>();
            propertyBlock = new MaterialPropertyBlock();
        }

        private void OnDisable()
        {
            if (activeRoutine != null)
            {
                StopCoroutine(activeRoutine);
                activeRoutine = null;
            }
            SetFlash(0f);
        }

        public void PlayFlash()
        {
            if (!isActiveAndEnabled)
            {
                return;
            }

            if (activeRoutine != null)
            {
                StopCoroutine(activeRoutine);
            }

            activeRoutine = StartCoroutine(FlashRoutine());
        }

        private IEnumerator FlashRoutine()
        {
            SetFlash(1f);
            float elapsed = 0f;

            while (elapsed < flashDuration)
            {
                elapsed += Time.deltaTime;
                float t = 1f - Mathf.Clamp01(elapsed / flashDuration);
                SetFlash(t);
                yield return null;
            }

            SetFlash(0f);
            activeRoutine = null;
        }

        private void SetFlash(float amount)
        {
            targetRenderer.GetPropertyBlock(propertyBlock);
            propertyBlock.SetFloat(FlashAmountId, amount);
            targetRenderer.SetPropertyBlock(propertyBlock);
        }
    }
}
```

---

## 3. Checklist rápido para URP Render Graph (Unity 6)

Al escribir un `ScriptableRenderPass` personalizado en Unity 6:

1. Agrega los namespaces:
   - `using UnityEngine.Rendering;`
   - `using UnityEngine.Rendering.RenderGraphModule;`
   - `using UnityEngine.Rendering.Universal;`
2. Sobrescribe `public override void RecordRenderGraph(RenderGraph renderGraph, ContextContainer frameData)`.
3. Obtén recursos con `UniversalResourceData resourceData = frameData.Get<UniversalResourceData>();` (no uses `renderingData.cameraData.renderer.cameraColorTargetHandle`).
4. Registra explícitamente texturas leídas/escritas con `builder.UseTexture(...)` y `builder.SetRenderAttachment(...)`.
5. Define un `PassData` limpio sin referencias que provoquen allocaciones en cada frame.
6. Evita activar *Compatibility Mode* en Graphics Settings salvo como puente temporal durante una migración.
