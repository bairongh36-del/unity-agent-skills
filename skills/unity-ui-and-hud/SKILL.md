---
name: unity-ui-and-hud
description: >-
  Diseña interfaces, menús y HUD reactivos en Unity eligiendo correctamente entre UI Toolkit (UXML/USS en Unity 6) y uGUI (Canvas + TextMeshPro), con patrón MVP/Observer, soporte gamepad/teclado, menú de pausa seguro y Safe Area móvil. Úsala cuando el usuario pida HUD, barra de vida, menú principal, pausa, opciones o UI (UI Toolkit, uGUI, HUD, menu, pause, Safe Area).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "systems"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity UI and HUD

Crea interfaces nítidas, adaptables a cualquier resolución y **100% desacopladas** de la lógica del juego.

## Prompts simples que activan esta skill

- "Crea un HUD minimalista con barra de vida y contador de puntos."
- "Haz un menú principal y menú de pausa que funcione con teclado y mando."
- "Implementa una pantalla de Game Over con botón Retry usando UI Toolkit."
- "Add a responsive mobile Safe Area component for my uGUI Canvas."

## Reglas de oro (Unity 6 + LTS)

1. **Elige el framework correcto antes de escribir código**:

   | Necesidad | Usa... | Por qué |
   | --- | --- | --- |
   | Menús complejos, inventario, opciones, herramientas, Unity 6 moderno | **UI Toolkit** (`UIDocument` + UXML/USS) | Flexbox limpio, estilos reutilizables, excelente rendimiento |
   | UI World-Space/diegética (vida sobre enemigos), animaciones rápidas o proyectos existentes con Canvas | **uGUI** (`Canvas` + `TextMeshProUGUI`) | Integración nativa con espacio 3D, Timeline y Unity UI clásica |

2. **Patrón MVP / Observer (cero lógica en la UI)**: la vista solo dibuja datos recibidos por eventos (`HealthChanged`, `ScoreChanged`, `StateChanged`) y envía intenciones (`OnResumeClicked`, `OnRetryClicked`).
3. **Prohibido polling en `Update()`**: nunca actualices textos ni barras de vida cada frame; suscríbete a eventos.
4. **Navegación completa con Gamepad y Teclado**: al abrir un panel/menú, enfoca siempre su botón inicial (`EventSystem.current?.SetSelectedGameObject(firstButton)` en uGUI o `firstButton.Focus()` en UI Toolkit).
5. **Pausa segura**: las animaciones y transiciones de UI durante `Time.timeScale = 0` deben usar `Time.unscaledDeltaTime`.
6. **Rendimiento en uGUI**: desactiva **Raycast Target** en textos, iconos y fondos decorativos que no reciben clics; separa HUD estático y dinámico en sub-Canvases distintos para evitar rebuilds masivos.

### Anti-patrones prohibidos

- Usar `UnityEngine.UI.Text` obsoleto en lugar de `TMPro.TextMeshProUGUI`.
- Dejar un Canvas en `Constant Pixel Size` en lugar de `Scale With Screen Size` (referencia `1920x1080`, `Match: 0.5`).
- Usar `string` concatenation (`"HP: " + hp`) dentro de `Update()` generando basura de GC cada frame.
- Mezclar el estado del juego dentro de callbacks `OnClick` sin pasar por `GameStateController`.

## Flujo de trabajo paso a paso

### Paso 1: Detectar el stack de UI actual

- Inspecciona si el proyecto ya usa `UIDocument` (UXML/USS) o `Canvas` + `TextMeshPro`. Si no existe ninguno, recomienda **UI Toolkit** para menús/HUD planos en Unity 6 y **uGUI + TMP** para barras 3D en mundo.

### Paso 2: Construir la vista (UXML/USS o uGUI Presenter)

Consulta las plantillas en [references/ui-patterns.md](references/ui-patterns.md):
- **UI Toolkit**: archivo `.uxml` (estructura), `.uss` (estilos flexbox + variables de tema) y controlador C# que obtiene referencias en `OnEnable()` con `root.Q<T>("name")`.
- **uGUI + TMP**: `CanvasGroup` para mostrar/ocultar paneles (`alpha`, `interactable`, `blocksRaycasts`) sin destruir objetos, y `SetText("{0}", value)` de TextMeshPro para evitar allocaciones.

### Paso 3: Conectar eventos y foco

- Suscribe la vista a los eventos del modelo/canal SO en `OnEnable()` y desuscribe en `OnDisable()`.
- Registra callbacks de botones UI Toolkit (`clicked += ...`) y límpialos en `OnDisable()` (`clicked -= ...`).
- En paneles modales (`Paused`, `GameOver`, `Victory`), enfoca automáticamente el botón principal.

### Paso 4: Responsividad y Safe Area móvil

- Usa anchors/Flexbox relativos (porcentajes/`flex-grow`), nunca coordenadas absolutas rígidas.
- Si el objetivo incluye móvil (iOS/Android), añade el componente `MobileSafeArea` a la raíz del HUD.

## Checklist de verificación

- [ ] Se usa UI Toolkit o uGUI+TextMeshPro (nunca `UI.Text` heredado).
- [ ] Ningún texto o barra se actualiza por polling en `Update()`.
- [ ] Los botones de UI Toolkit / eventos se limpian en `OnDisable()`.
- [ ] El menú funciona con teclado/gamepad (primer botón enfocado).
- [ ] La UI responde bien a `1920x1080`, `1280x720` y notch móvil (`MobileSafeArea` si aplica).

## Referencias

- Ejemplo completo UI Toolkit (`.uxml`, `.uss`, controlador C#), presentador uGUI+TMP y `MobileSafeArea` en [references/ui-patterns.md](references/ui-patterns.md).
