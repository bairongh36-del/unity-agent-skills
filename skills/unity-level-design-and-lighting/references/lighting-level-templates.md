# Métricas de Nivel, Presets de Iluminación y Validador (Unity 6)

---

## 1. Métricas estándar de diseño de niveles 3D (`1 unidad = 1 metro`)

| Elemento | Medida base recomendada | Notas de diseño |
| --- | --- | --- |
| **Cápsula de jugador** | Alto `1.8 m`, Radio `0.4 m` | Escala humana estándar |
| **Puerta estándar** | Ancho `1.6 m`, Alto `2.4 m` | Deja margen cómodo para cámara TPS |
| **Pasillo de combate** | Ancho `3.5 – 5.0 m` | Permite esquivar sin chocar con muros |
| **Cobertura baja** | Alto `1.0 – 1.15 m` | Cubre agachado, permite disparar por encima |
| **Cobertura alta** | Alto `2.2 – 2.5 m` | Bloquea completamente línea de visión |
| **Escalón máximo (step)** | Alto `0.25 – 0.35 m` | Ajusta `CharacterController.stepOffset` a `0.35` |
| **Escalera cómoda** | Huella `0.32 m`, Contrahuella `0.18 m` | Usa rampa invisible de colisión para suavidad |

---

## 2. Presets de iluminación URP (valores iniciales)

| Preset | Directional Light | Environment / Ambient | Niebla (Fog) | Global Volume (`ACES`) |
| --- | --- | --- | --- | --- |
| **Exterior Día** | Color `#FFF1D6`, Intensidad `2.0`, `Mixed` | Skybox | Exponential `0.004`, azul gris claro | Bloom `Thr: 1.0, Int: 0.2`, Post-Exp `0.0` |
| **Atardecer / Golden Hour** | Color `#FFB470`, Intensidad `1.8`, ángulo `14°` | Skybox / Gradient | Exponential `0.008`, ámbar pálido | Bloom `Thr: 1.0, Int: 0.3`, Contrast `+8` |
| **Dungeon / Interior Oscuro** | Apagada o luz lunar `0.35` | Color oscuro `#141926` (`Trilight`) | Exponential `0.02`, `#0D111A` | Bloom `Thr: 1.0, Int: 0.35`, Vignette `0.22` |
| **Estilizado / Low-Poly** | Color `#FFF6E5`, Intensidad `1.5` | Gradient cielo→suelo | Linear `25 m → 95 m` | Saturation `+12`, Bloom `Thr: 1.1, Int: 0.18` |

---

## 3. `Assets/_Project/Scripts/Editor/LightingSetupValidator.cs`

```csharp
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;

namespace Game.Editor
{
    public static class LightingSetupValidator
    {
        [MenuItem("Tools/LevelDesign/Audit Active Scene Lighting")]
        public static void Audit()
        {
            Light[] lights = Object.FindObjectsByType<Light>(FindObjectsSortMode.None);
            int realtimeShadowLights = 0;
            int directionalCount = 0;

            foreach (Light light in lights)
            {
                if (!light.enabled || !light.gameObject.activeInHierarchy)
                {
                    continue;
                }

                if (light.type == LightType.Directional)
                {
                    directionalCount++;
                }

                if (light.lightmapBakeType == LightmapBakeType.Realtime && light.shadows != LightShadows.None)
                {
                    realtimeShadowLights++;
                }
            }

            Volume[] volumes = Object.FindObjectsByType<Volume>(FindObjectsSortMode.None);
            bool hasGlobalVolume = false;
            foreach (Volume v in volumes)
            {
                if (v.isGlobal && v.sharedProfile != null)
                {
                    hasGlobalVolume = true;
                    break;
                }
            }

            Debug.Log(
                $"[LightingAudit] Luces activas: {lights.Length} | Direccionales: {directionalCount} | " +
                $"Sombras Realtime: {realtimeShadowLights} | Global Volume con perfil: {hasGlobalVolume}"
            );

            if (realtimeShadowLights > 2)
            {
                Debug.LogWarning("[LightingAudit] Demasiadas luces Realtime con sombras; considera cambiar luces secundarias a Baked o Mixed.");
            }
            if (!hasGlobalVolume)
            {
                Debug.LogWarning("[LightingAudit] No se encontró un Global Volume con VolumeProfile (recomendado: ACES Tonemapping + Bloom sutil).");
            }
        }
    }
}
```
