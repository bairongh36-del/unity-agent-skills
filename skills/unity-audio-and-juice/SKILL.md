---
name: unity-audio-and-juice
description: >-
  Crea un sistema de audio profesional en Unity (SoundCueSO, AudioPoolService con ObjectPool<AudioSource>, AudioMixer con escala logarítmica dB) y efectos de game feel/juice (hitstop en tiempo real, squash & stretch, vibración de gamepad). Úsala cuando el usuario pida sonidos, música, volumen, AudioMixer, hitstop o sensación de impacto (audio, SFX, music, AudioMixer, game feel, juice, hitstop, squash and stretch).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "visuals-audio"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Audio and Juice

Eleva la sensación de cualquier prototipo en minutos con **audio variado sin saturación** y **feedback táctil ("game juice")**.

## Prompts simples que activan esta skill

- "Crea un sistema de audio con variaciones de pitch, cooldown y pool de AudioSources."
- "Conecta sliders de volumen Master/Music/SFX a un AudioMixer en decibelios."
- "Añade hitstop y efecto squash & stretch al saltar, aterrizar y golpear."
- "Build a SoundCue ScriptableObject and safe gamepad rumble feedback."

## Reglas de oro (Unity 6 + LTS)

1. **Datos de sonido en `SoundCueSO`**: nunca pongas `AudioClip[]` sueltos en cada enemigo; agrupa clips, rango de volumen/pitch aleatorio, `spatialBlend`, grupo de `AudioMixer` y `cooldown` anti-spam en un asset reutilizable.
2. **Pool de `AudioSource`**: reutiliza `AudioSource` mediante `ObjectPool<AudioSource>` en lugar de `Instantiate` / `Destroy` o `AudioSource.PlayClipAtPoint` (que crea un objeto basura por cada sonido y no respeta bien tu mixer).
3. **Volumen de `AudioMixer` SIEMPRE en escala logarítmica (dB)**:
   - Correcto: `Mathf.Log10(Mathf.Clamp(linear01, 0.0001f, 1f)) * 20f`.
   - Incorrecto: pasar `linear01` directo (`0..1`) a `mixer.SetFloat(...)`.
4. **Hitstop seguro con tiempo real**:
   - Restaura siempre `Time.timeScale` en `OnDestroy`/`OnDisable` y usa `WaitForSecondsRealtime` (no `WaitForSeconds`, que se congela eternamente con `timeScale = 0`).
   - Evita hitstop largo en juegos de ritmo o multijugador (`0.03s – 0.07s` suele sentirse genial).
5. **Squash & Stretch en el hijo visual**: anima únicamente el `Transform` de la malla/sprite hijo, **nunca** el `Transform` raíz que contiene el `Collider` o `Rigidbody`.
6. **Vibración de mando segura**: comprueba `Gamepad.current != null` y apaga siempre los motores al pausar o salir de Play Mode.

### Anti-patrones prohibidos

- Reproducir el mismo clip de moneda/golpe 30 veces en el mismo segundo sin `cooldown` ni variación de pitch.
- Usar `AudioSource.PlayClipAtPoint` para SFX frecuentes (bypassea grupos de `AudioMixer` y genera allocaciones).
- Olvidar devolver `Time.timeScale = 1f` tras un hitstop interrumpido por muerte o cambio de escena.

## Flujo de trabajo paso a paso

### Paso 1: Configurar el `AudioMixer`

Estructura mínima recomendada en `Assets/_Project/Audio/Mixers/MainMixer.mixer`:
- `Master` (parámetro expuesto: `MasterVolume`)
  - `Music` (`MusicVolume`)
  - `SFX` (`SFXVolume`)
  - `UI` (`UIVolume`)

### Paso 2: Crear `SoundCueSO` y `AudioPoolService`

Usa las plantillas en [references/audio-juice-templates.md](references/audio-juice-templates.md):
- `SoundCueSO.GetRandomClip()` evita repetir exactamente el mismo índice dos veces seguidas cuando hay `>= 2` clips.
- `AudioPoolService.Play(SoundCueSO cue, Vector3 position)` respeta `cooldown`, asigna `outputAudioMixerGroup`, ajusta `pitch`/`volume` y devuelve el `AudioSource` al pool al finalizar.

### Paso 3: Conectar sliders de volumen a dB

- Usa el helper `AudioMixerVolumeUtility.SetVolume(mixer, exposedParam, value01)` y guarda la preferencia en JSON o `PlayerPrefs` (solo ajustes locales de usuario).

### Paso 4: Añadir la capa de Game Juice

Suscribe estos efectos a los eventos del jugador/combate (`Jumped`, `Landed`, `Damaged`, `Died`):
- **Hitstop**: `0.04s` con `HitstopService` para golpes fuertes.
- **Squash & Stretch**: `(0.82, 1.22, 0.82)` al saltar; `(1.22, 0.78, 1.22)` al aterrizar.
- **Screen Shake**: dispara `CameraShakeTrigger.Shake(0.35f)` (`unity-input-and-camera`).
- **Hit Flash**: dispara `HitFlashFeedback.PlayFlash()` (`unity-shaders-and-vfx`).

## Checklist de verificación

- [ ] `SoundCueSO` incluye clips aleatorios, rango de volumen/pitch y `cooldown`.
- [ ] `AudioPoolService` usa `ObjectPool<AudioSource>` y respeta `AudioMixerGroup`.
- [ ] La conversión a dB usa `Mathf.Log10(Mathf.Clamp(val, 0.0001f, 1f)) * 20f`.
- [ ] `HitstopService` usa tiempo real y restaura `Time.timeScale` en `OnDisable`.
- [ ] `SquashAndStretch` actúa solo sobre el objeto visual hijo (no el collider raíz).

## Referencias

- Código C# completo de `SoundCueSO`, `AudioPoolService`, `AudioMixerVolumeUtility`, `HitstopService` y `SquashAndStretch` en [references/audio-juice-templates.md](references/audio-juice-templates.md).
