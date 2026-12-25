---
name: unity-build-and-release
description: >-
  Automatiza builds de Unity por CLI (BuildPipeline.BuildPlayer en batchmode), configuración IL2CPP y Managed Code Stripping (link.xml), .gitignore/.gitattributes para Git LFS, checklist de publicación (PC/Steam, Android AAB, iOS, WebGL/WebGPU) y CI/CD con GitHub Actions (game-ci/unity-builder). Úsala cuando el usuario pida compilar, exportar, configurar Git, CI/CD o publicar un juego Unity (build, release, CI/CD, GitHub Actions, Android AAB, WebGL, Git LFS).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.2.1"
  category: "quality-release"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Build and Release

Prepara compilaciones **reproducibles, rápidas y seguras** desde el Editor o desde GitHub Actions para Windows, macOS, Linux, Android, iOS y WebGL/WebGPU.

## Prompts simples que activan esta skill

- "Crea un script de build automático para PC, Android AAB y WebGL."
- "Configura `.gitignore` y Git LFS correcto para un proyecto Unity."
- "Añade un workflow de GitHub Actions para correr tests y compilar el juego."
- "Help me prepare IL2CPP, link.xml, and a release checklist for Steam/mobile."

## Reglas de oro (Unity 6 + LTS)

1. **Git limpio desde el inicio**: ignora `Library/`, `Temp/`, `Obj/`, `Builds/`, `Logs/` y `UserSettings/`; trackea siempre `Assets/`, `Packages/` y `ProjectSettings/` (y `.meta` files — **nunca** ignores `.meta`).
2. **Git LFS para binarios**: usa `.gitattributes` para `.png`, `.psd`, `.wav`, `.mp3`, `.fbx`, `.blend`, `.exr`, `.unitypackage`.
3. **Nunca commitees secretos**: jamás subas keystores Android (`.keystore`/`.jks`), contraseñas, certificados iOS ni tokens `.ulf`; pásalos por variables de entorno o GitHub Secrets.
4. **Build automatizado determinista**: expón métodos estáticos bajo `Assets/_Project/Scripts/Editor/BuildAutomation.cs` que lean solo escenas habilitadas en `EditorBuildSettings.scenes`, verifiquen `BuildReport.summary.result == BuildResult.Succeeded` y terminen con código de salida `0`/`1` en `-batchmode`.
5. **Versionado coherente**: actualiza `PlayerSettings.bundleVersion` (`major.minor.patch`) y `bundleVersionCode`/`buildNumber` en cada release.
6. **IL2CPP + Stripping verificado**: al subir *Managed Stripping Level* a `Medium`/`High`, protege DTOs reflejados o JSON con `[Preserve]` o un `Assets/link.xml` y prueba siempre el build real antes de publicar.
7. **Cambios locales al proyecto, mínimo privilegio y aprobación del usuario**: `.gitignore`, `.gitattributes`, `ProjectSettings` y `.github/workflows/unity-build.yml` son archivos locales del proyecto que **solo** se crean o modifican cuando el usuario lo solicita explícitamente y revisa el diff antes de commitear (nunca modifican servicios del sistema operativo ni runners globales). Usa `permissions: contents: read` en GitHub Actions y valida que `-buildOutput` permanezca dentro del proyecto (sin *path traversal* `..`).

### Anti-patrones prohibidos

- Compilar producción con `BuildOptions.Development` activado (reduce FPS y expone logs/Profiler).
- Ignorar archivos `.meta` en `.gitignore` (rompe todas las referencias de prefabs y escenas para el equipo).
- Guardar archivos `.unity` o `.prefab` sin modo *Force Text* en *Project Settings → Editor → Asset Serialization*.
- Publicar WebGL con compresión `Brotli` sin configurar headers `Content-Encoding: br` en el servidor web.

## Flujo de trabajo paso a paso

### Paso 1: Configurar Git + LFS (si aún no está listo)

Copia las plantillas de `.gitignore` y `.gitattributes` de [references/build-cicd-templates.md](references/build-cicd-templates.md) y verifica en Unity:
- *Project Settings → Editor → Version Control Mode*: `Visible Meta Files`.
- *Project Settings → Editor → Asset Serialization Mode*: `Force Text`.

### Paso 2: Crear `BuildAutomation.cs`

Implementa `Assets/_Project/Scripts/Editor/BuildAutomation.cs` con:
- Menús cómodos bajo `Tools/Build/...` (PC Windows, Android AAB, WebGL).
- Métodos estáticos invocables por `-executeMethod Game.Editor.BuildAutomation.BuildWindows64` (y `BuildAndroidAab`, `BuildWebGL`).
- Soporte de flag `-buildOutput <ruta>` (validada dentro de la raíz del proyecto) y `-devBuild` vía `Environment.GetCommandLineArgs()`.
- Comprobación estricta de `BuildSummary.result` y `EditorApplication.Exit(1)` en fallo cuando corre en batchmode.

### Paso 3: Revisar checklist por plataforma

| Plataforma | Configuración clave antes del release |
| --- | --- |
| **Windows / PC (Steam)** | `IL2CPP` (recomendado), arquitectura `x86_64`, sin `Development Build`, icono y resolución/fullscreen configurados |
| **Android (Google Play)** | Formato **AAB** (`EditorUserBuildSettings.buildAppBundle = true` restaurado en `finally`), `IL2CPP`, `ARM64` obligatorio, `Target API` al día, Keystore fuera de Git |
| **iOS (App Store)** | `IL2CPP`, `ARM64`, `Camera/Mic Usage Descriptions` solo si se usan, `Signing Team` en Xcode/CI |
| **WebGL / WebGPU** | Compresión `Brotli` (o `Gzip` si el host no soporta headers `br`), `Managed Stripping Level: Medium/High`, *Data Caching* activado |

### Paso 4: Configurar CI/CD (GitHub Actions)

Usa el workflow `unity-build.yml` en [references/build-cicd-templates.md](references/build-cicd-templates.md) basado en `game-ci/unity-test-runner` y `game-ci/unity-builder`. Documenta los *Repository Secrets* requeridos (`UNITY_LICENSE`, `UNITY_EMAIL`, `UNITY_PASSWORD`).

### Paso 5: Smoke test del build final

Ejecuta el binario exportado **fuera del Editor** y valida:
- Arranque limpio, sin errores en `Player.log`.
- Controles (teclado y mando), audio, UI en distintas resoluciones y guardado/carga en `persistentDataPath`.
- Cero referencias perdidas por *Managed Code Stripping*.

## Checklist de verificación

- [ ] `.gitignore` excluye `Library/` y `Builds/` pero **conserva** `*.meta`, `Packages/` y `ProjectSettings/`.
- [ ] `.gitattributes` rastrea assets binarios grandes con Git LFS.
- [ ] `BuildAutomation.cs` valida que `-buildOutput` permanezca dentro del proyecto, restaura `buildAppBundle`, verifica `BuildResult.Succeeded` y falla con exit code `1` en CI.
- [ ] El workflow `.github/workflows/unity-build.yml` usa `permissions: contents: read` y solo se agrega si el usuario aprueba activar CI.
- [ ] Ningún keystore, contraseña o licencia está versionado en el repositorio.
- [ ] Si se usa stripping agresivo, existe `Assets/link.xml` o `[Preserve]` y se hizo smoke test del build real.

## Referencias

- Script `BuildAutomation.cs`, `.gitignore`, `.gitattributes` y `.github/workflows/unity-build.yml` en [references/build-cicd-templates.md](references/build-cicd-templates.md).
