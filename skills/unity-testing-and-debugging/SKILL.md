---
name: unity-testing-and-debugging
description: >-
  Escribe tests automatizados EditMode y PlayMode en Unity Test Framework (NUnit), configura .asmdef de tests, logging condicional para producción y guía el diagnóstico sistemático de errores comunes de Unity (NullReference, física, serialización, MissingReference). Úsala cuando el usuario pida pruebas, tests unitarios, depuración o arreglar un bug en Unity (unit test, EditMode, PlayMode, debug, fix bug, error).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "quality-release"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Testing and Debugging

Encuentra bugs rápido y protege las mecánicas clave con **EditMode tests instantáneos** y **PlayMode tests de integración**.

## Prompts simples que activan esta skill

- "Crea tests EditMode para mi inventario y servicio de guardado."
- "Escribe un test PlayMode que compruebe daño, i-frames y muerte."
- "Ayúdame a depurar por qué mis colisiones o triggers no se disparan."
- "Configure Unity Test Framework .asmdef files and conditional logging."

## Reglas de oro (Unity 6 + LTS)

1. **Prioriza EditMode para la lógica**: mueve cálculos de daño, economía, inventario, FSM y guardado a clases C# puras para probarlas en milisegundos sin arrancar una escena.
2. **Usa PlayMode solo para lo que necesita el motor**: física, `Time.deltaTime`, `MonoBehaviour.Start`, corrutinas, prefabs e input simulado.
3. **Configuración exacta de `.asmdef` de tests**:
   - `overrideReferences: true`
   - `precompiledReferences: ["nunit.framework.dll"]`
   - `defineConstraints: ["UNITY_INCLUDE_TESTS"]`
   - `EditMode` lleva `includePlatforms: ["Editor"]`; `PlayMode` deja `includePlatforms: []`.
4. **Cero `Debug.Log` sueltos en builds finales**: encapsula logs informativos tras `[Conditional("UNITY_EDITOR"), Conditional("DEVELOPMENT_BUILD")]` para no pagar su coste en producción.
5. **Reproduce antes de parchear**: cuando el usuario reporte un bug, pide o busca el *stack trace* exacto, identifica la causa raíz y agrega un test de regresión cuando sea posible.
6. **Limpia siempre los objetos creados en tests PlayMode**: usa `[TearDown]` para `Object.Destroy(...)` y restaurar `Time.timeScale = 1f`.

### Anti-patrones prohibidos

- Envolver un bug en `if (obj != null) return;` silencioso sin entender por qué era `null`.
- Poner `Debug.Log(...)` dentro de `Update()` o `FixedUpdate()`.
- Usar `Thread.Sleep` dentro de un test `[UnityTest]` (usa `yield return null;` o `WaitForSeconds`).
- Compartir archivos reales de guardado en `Application.persistentDataPath` durante los tests (usa un subdirectorio temporal único y bórralo en `[TearDown]`).

## Flujo de trabajo paso a paso

### Paso 1: Verificar `com.unity.test-framework`

Revisa `Packages/manifest.json`. Si falta `com.unity.test-framework`, indica añadirlo desde *Package Manager*.

### Paso 2: Crear los `.asmdef` y tests

Consulta [references/testing-templates.md](references/testing-templates.md):
- `Assets/_Project/Scripts/Tests/EditMode/Game.Tests.EditMode.asmdef`
- `Assets/_Project/Scripts/Tests/PlayMode/Game.Tests.PlayMode.asmdef`
- Sigue el patrón **Arrange → Act → Assert** y nombra los tests con claridad: `Method_Condition_ExpectedResult`.

### Paso 3: Logging condicional y Gizmos de diagnóstico

- Usa `GameLog.Info(...)` marcado con `[Conditional("UNITY_EDITOR"), Conditional("DEVELOPMENT_BUILD")]` (no se compila ni evalúa argumentos en release).
- Añade `OnDrawGizmosSelected` en sensores, hitboxes y ground checks para detectar desalineaciones al instante.

### Paso 4: Diagnóstico guiado de bugs típicos

Sigue la tabla de síntomas → causa → solución en [references/testing-templates.md](references/testing-templates.md) para resolver rápido:
- `NullReferenceException` / `MissingReferenceException`
- Colisiones/triggers que nunca se disparan
- Errores de serialización (`ScriptableObject` / `JsonUtility`)
- `Time.timeScale` congelado o input bloqueado

### Paso 5: Instrucciones de ejecución

Indica al usuario cómo ejecutar sus pruebas:
- En Unity: *Window → General → Test Runner → EditMode / PlayMode → Run All*.
- En CLI / CI: `Unity -batchmode -nographics -runTests -testPlatform EditMode -projectPath . -testResults results.xml -quit`.

## Checklist de verificación

- [ ] Los `.asmdef` de tests incluyen `UNITY_INCLUDE_TESTS` y `nunit.framework.dll`.
- [ ] Los tests de EditMode no dependen de escenas ni archivos permanentes del usuario.
- [ ] Los tests de PlayMode destruyen sus `GameObject` temporales en `[TearDown]`.
- [ ] No se dejaron `Debug.Log` activos en bucles `Update`/`FixedUpdate`.
- [ ] Si se corrigió un bug, se explicó la causa raíz real y cómo validarlo.

## Referencias

- Plantillas `.asmdef`, ejemplos EditMode/PlayMode, `GameLog` condicional y tabla de diagnóstico en [references/testing-templates.md](references/testing-templates.md).
