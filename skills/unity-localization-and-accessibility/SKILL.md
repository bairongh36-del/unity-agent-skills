---
name: unity-localization-and-accessibility
description: >-
  Configura localización multi-idioma con Unity Localization (com.unity.localization, LocalizedString, String/Asset Tables, cambio de idioma en caliente) y funciones de accesibilidad (subtítulos, escala de texto/HUD, remapeo de botones del New Input System y toggles de screen shake/flash). Úsala cuando el usuario pida traducciones, multi-idioma, subtítulos, accesibilidad o remapeo de teclas (localization, i18n, translations, accessibility, subtitles, key rebinding).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.0.0"
  category: "systems"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Localization & Accessibility

Haz que tu juego llegue a **más jugadores en todo el mundo** desde el principio con soporte multi-idioma en vivo y opciones reales de accesibilidad.

## Prompts simples que activan esta skill

- "Añade soporte español/inglés con Unity Localization y cambio de idioma en caliente."
- "Implementa remapeo de teclas/mando con el New Input System y guardado."
- "Crea un panel de accesibilidad con escala de texto, subtítulos y desactivar screen shake."
- "Build an AccessibilitySettingsSO and interactive InputAction rebind helper."

## Reglas de oro (Unity 6 + LTS)

1. **Cero strings visibles hardcodeados en C#**: separa el texto del jugador en **String Tables** (`com.unity.localization`) usando claves estables (`"ui.play"`, `"hud.health"`), nunca el texto literal como clave.
2. **Espacio flexible en UI (+30–40%)**: idiomas como español o alemán ocupan más caracteres que el inglés; usa contenedores flexibles (UI Toolkit Flexbox / `ContentSizeFitter`) sin anchos rígidos que recorten botones.
3. **Accesibilidad real en `AccessibilitySettingsSO` + persistencia**:
   - `textScale` (`0.85x – 1.4x`).
   - `subtitlesEnabled` (activados o toggle claro con hablante + fondo oscuro).
   - `screenShakeIntensity` (`0.0 – 1.0`, permite apagarlo por completo para cinetosis).
   - `reduceFlashes` (fotosensibilidad: atenúa hit-flash/explosiones).
4. **Remapeo seguro con New Input System**: usa `action.PerformInteractiveRebinding(bindingIndex)` desactivando temporalmente la acción, excluyendo teclas de cancelación (`Escape`) y guardando los overrides JSON con `actionsAsset.SaveBindingOverridesAsJson()`.
5. **No dependas SOLO del color**: distingue enemigos, rareza o estados por **forma, icono o patrón**, no solo rojo vs verde.

### Anti-patrones prohibidos

- Concatenar trozos de frase traducida (`"You found " + n + " coins"`) en lugar de usar **Smart Strings** con variables/plurales (`"Encontraste {count} {count:plural:moneda|monedas}"`).
- Dejar al jugador sin poder cancelar un remapeo si pulsó por error un botón del menú.
- Olvidar cargar `LoadBindingOverridesFromJson()` al iniciar el juego.

## Flujo de trabajo paso a paso

### Paso 1: Verificar `com.unity.localization`

Revisa `Packages/manifest.json`. Si el proyecto ya quiere multi-idioma pero falta el paquete, indica instalarlo y crear `Localization Settings` + locales (ej. `en`, `es`) + `String Table Collection` (`UI`, `Dialogue`, `Items`).

### Paso 2: Enlazar textos reactivamente (`LocalizedTextBinder`)

Usa la plantilla en [references/localization-a11y-templates.md](references/localization-a11y-templates.md) para actualizar `TextMeshProUGUI` o `Label` (UI Toolkit) automáticamente cuando el usuario cambia de idioma en caliente.

### Paso 3: Añadir `AccessibilitySettingsSO` y `InputRebindHelper`

- Conecta `screenShakeIntensity` al `CameraShakeTrigger` (`unity-input-and-camera`).
- Conecta `reduceFlashes` al `HitFlashFeedback` (`unity-shaders-and-vfx`).
- Conecta `InputRebindHelper` al menú de Opciones y persiste los overrides JSON.

### Paso 4: Probar en pantalla real

- Cambia entre `en` y `es` en vivo verificando que ningún botón se desborde ni se corte.
- Prueba reasignar `Jump` a otra tecla, reiniciar el juego y confirmar que se mantiene.

## Checklist de verificación

- [ ] No hay textos de interfaz hardcodeados cuando el proyecto usa `com.unity.localization`.
- [ ] Los botones/labels soportan cadenas ~35% más largas sin cortarse.
- [ ] Existe opción de apagar/regular *screen shake* y *flash* de pantalla.
- [ ] `InputRebindHelper` guarda/carga JSON de overrides y permite cancelar con `Escape`.
- [ ] Estados críticos no dependen únicamente del color (usan forma o icono adicional).

## Referencias

- Código C# completo de `AccessibilitySettingsSO`, `InputRebindHelper` y `LocalizedTextBinder` en [references/localization-a11y-templates.md](references/localization-a11y-templates.md).
