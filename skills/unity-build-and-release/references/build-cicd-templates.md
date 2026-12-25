# Plantillas de Build CLI, Git LFS y CI/CD (Unity 6)

---

## 1. `Assets/_Project/Scripts/Editor/BuildAutomation.cs`

```csharp
using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace Game.Editor
{
    public static class BuildAutomation
    {
        [MenuItem("Tools/Build/Windows 64-bit (Release)")]
        public static void BuildWindows64()
        {
            RunBuild(BuildTarget.StandaloneWindows64, "Builds/Windows/Game.exe");
        }

        [MenuItem("Tools/Build/Android AAB (Release)")]
        public static void BuildAndroidAab()
        {
            bool previousAab = EditorUserBuildSettings.buildAppBundle;
            try
            {
                EditorUserBuildSettings.buildAppBundle = true;
                RunBuild(BuildTarget.Android, "Builds/Android/Game.aab");
            }
            finally
            {
                EditorUserBuildSettings.buildAppBundle = previousAab;
            }
        }

        [MenuItem("Tools/Build/WebGL (Release)")]
        public static void BuildWebGL()
        {
            RunBuild(BuildTarget.WebGL, "Builds/WebGL");
        }

        private static void RunBuild(BuildTarget target, string defaultLocation)
        {
            string[] scenes = EditorBuildSettings.scenes
                .Where(s => s.enabled && !string.IsNullOrEmpty(s.path))
                .Select(s => s.path)
                .ToArray();

            if (scenes.Length == 0)
            {
                Fail("No enabled scenes found in EditorBuildSettings.");
                return;
            }

            string location = ResolveSafeBuildPath(GetArgValue("-buildOutput"), defaultLocation);
            if (string.IsNullOrEmpty(location))
            {
                return;
            }

            bool isDevBuild = HasArg("-devBuild");

            string dir = target == BuildTarget.WebGL ? location : Path.GetDirectoryName(location);
            if (!string.IsNullOrEmpty(dir))
            {
                Directory.CreateDirectory(dir);
            }

            var options = new BuildPlayerOptions
            {
                scenes = scenes,
                locationPathName = location,
                target = target,
                options = isDevBuild ? BuildOptions.Development : BuildOptions.None
            };

            BuildReport report = BuildPipeline.BuildPlayer(options);
            BuildSummary summary = report.summary;

            if (summary.result == BuildResult.Succeeded)
            {
                Debug.Log($"[Build] Succeeded ({target}): {summary.totalSize / (1024f * 1024f):F1} MB -> {location}");
                if (Application.isBatchMode)
                {
                    EditorApplication.Exit(0);
                }
            }
            else
            {
                Fail($"Build failed ({target}) with result: {summary.result} ({summary.totalErrors} errors).");
            }
        }

        private static string ResolveSafeBuildPath(string rawPath, string defaultLocation)
        {
            string projectRoot = Path.GetFullPath(Path.Combine(Application.dataPath, ".."))
                .TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);
            string candidate = string.IsNullOrWhiteSpace(rawPath) ? defaultLocation : rawPath;
            string resolved = Path.GetFullPath(Path.IsPathRooted(candidate)
                ? candidate
                : Path.Combine(projectRoot, candidate));

            string rootPrefix = projectRoot + Path.DirectorySeparatorChar;
            bool insideProject = resolved.StartsWith(rootPrefix, StringComparison.OrdinalIgnoreCase);
            if (!insideProject)
            {
                Fail($"Refusing '-buildOutput' outside project root: {candidate}");
                return null;
            }

            return resolved;
        }

        private static void Fail(string message)
        {
            Debug.LogError($"[Build] {message}");
            if (Application.isBatchMode)
            {
                EditorApplication.Exit(1);
            }
        }

        private static string GetArgValue(string flag)
        {
            string[] args = Environment.GetCommandLineArgs();
            for (int i = 0; i < args.Length - 1; i++)
            {
                if (string.Equals(args[i], flag, StringComparison.Ordinal))
                {
                    return args[i + 1];
                }
            }
            return null;
        }

        private static bool HasArg(string flag)
        {
            return Environment.GetCommandLineArgs().Contains(flag);
        }
    }
}
```

### Ejemplo de ejecución por línea de comandos

```bash
unity-editor -batchmode -nographics -quit \
  -projectPath /ruta/a/mi-juego \
  -executeMethod Game.Editor.BuildAutomation.BuildWindows64 \
  -buildOutput Builds/Windows/MiJuego.exe \
  -logFile Builds/build.log
```

---

## 2. `.gitignore` recomendado para proyectos Unity

```gitignore
/[Ll]ibrary/
/[Tt]emp/
/[Oo]bj/
/[Bb]uild/
/[Bb]uilds/
/[Ll]ogs/
/[Uu]ser[Ss]ettings/
/[Mm]emoryCaptures/
/[Rr]ecordings/

# Visual Studio / Rider / VS Code
.vs/
.vscode/
.idea/
*.csproj
*.unityproj
*.sln
*.suo
*.tmp
*.user
*.pidb
*.booproj
*.svd
*.pdb
*.mdb
*.opendb
*.VC.db

# Generated packages & crash logs
*.apk
*.aab
*.unitypackage
*.app
crashlytics-build.properties
sysinfo.txt

# Secrets (NUNCA versionar)
*.keystore
*.jks
```

> **Importante**: NO agregues `*.meta` ni `Packages/manifest.json` a `.gitignore`.

---

## 3. `.gitattributes` recomendado (Git LFS + SmartMerge YAML)

```gitattributes
*.unity text merge=unityyamlmerge eol=lf
*.prefab text merge=unityyamlmerge eol=lf
*.asset text merge=unityyamlmerge eol=lf
*.mat text merge=unityyamlmerge eol=lf
*.meta text eol=lf
*.cs text diff=csharp eol=lf

# Assets binarios en Git LFS
*.png filter=lfs diff=lfs merge=lfs -text
*.jpg filter=lfs diff=lfs merge=lfs -text
*.psd filter=lfs diff=lfs merge=lfs -text
*.tga filter=lfs diff=lfs merge=lfs -text
*.exr filter=lfs diff=lfs merge=lfs -text
*.fbx filter=lfs diff=lfs merge=lfs -text
*.obj filter=lfs diff=lfs merge=lfs -text
*.blend filter=lfs diff=lfs merge=lfs -text
*.wav filter=lfs diff=lfs merge=lfs -text
*.mp3 filter=lfs diff=lfs merge=lfs -text
*.ogg filter=lfs diff=lfs merge=lfs -text
*.mp4 filter=lfs diff=lfs merge=lfs -text
```

---

## 4. Workflow `.github/workflows/unity-build.yml` (GameCI)

> Opcional: commitea este workflow **solo** cuando el desarrollador decida activar CI en su repositorio y tras revisar el diff.

```yaml
name: Unity Test & Build

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4
        with:
          lfs: true

      - name: Cache Unity Library
        uses: actions/cache@v4
        with:
          path: Library
          key: Library-StandaloneLinux64-${{ hashFiles('Assets/**', 'Packages/**', 'ProjectSettings/**') }}
          restore-keys: Library-StandaloneLinux64-

      - name: Run EditMode tests
        uses: game-ci/unity-test-runner@v4
        env:
          UNITY_LICENSE: ${{ secrets.UNITY_LICENSE }}
          UNITY_EMAIL: ${{ secrets.UNITY_EMAIL }}
          UNITY_PASSWORD: ${{ secrets.UNITY_PASSWORD }}
        with:
          testMode: EditMode

      - name: Build Standalone Linux64
        uses: game-ci/unity-builder@v4
        env:
          UNITY_LICENSE: ${{ secrets.UNITY_LICENSE }}
          UNITY_EMAIL: ${{ secrets.UNITY_EMAIL }}
          UNITY_PASSWORD: ${{ secrets.UNITY_PASSWORD }}
        with:
          targetPlatform: StandaloneLinux64

      - name: Upload build artifact
        uses: actions/upload-artifact@v4
        with:
          name: Build-Linux64
          path: build/StandaloneLinux64
```
