# Plantillas de Automatización del Editor (Unity 6)

Coloca estos archivos en `Assets/_Project/Scripts/Editor/` (protegidos por `Game.Editor.asmdef` con `includePlatforms: ["Editor"]`).

---

## 1. Helpers seguros para carpetas, ScriptableObjects y escenas (`EditorAssetHelpers.cs`)

```csharp
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace Game.Editor
{
    public static class EditorAssetHelpers
    {
        public static void EnsureFolder(string assetFolderPath)
        {
            string normalized = assetFolderPath.Replace("\\", "/").TrimEnd('/');
            if (AssetDatabase.IsValidFolder(normalized))
            {
                return;
            }

            string[] parts = normalized.Split('/');
            string current = parts[0]; // "Assets"
            for (int i = 1; i < parts.Length; i++)
            {
                string next = $"{current}/{parts[i]}";
                if (!AssetDatabase.IsValidFolder(next))
                {
                    AssetDatabase.CreateFolder(current, parts[i]);
                }
                current = next;
            }
        }

        public static T LoadOrCreateScriptableObject<T>(string assetPath) where T : ScriptableObject
        {
            T existing = AssetDatabase.LoadAssetAtPath<T>(assetPath);
            if (existing != null)
            {
                return existing;
            }

            string folder = Path.GetDirectoryName(assetPath)?.Replace("\\", "/");
            if (!string.IsNullOrEmpty(folder))
            {
                EnsureFolder(folder);
            }

            T instance = ScriptableObject.CreateInstance<T>();
            AssetDatabase.CreateAsset(instance, assetPath);
            EditorUtility.SetDirty(instance);
            return instance;
        }

        public static void SetObjectReference(Object target, string propertyName, Object value)
        {
            var so = new SerializedObject(target);
            SerializedProperty prop = so.FindProperty(propertyName);
            if (prop == null)
            {
                Debug.LogWarning($"[GameSetup] Property '{propertyName}' not found on {target.GetType().Name}.");
                return;
            }

            prop.objectReferenceValue = value;
            so.ApplyModifiedPropertiesWithoutUndo();
        }

        public static void AddSceneToBuildSettings(string scenePath, bool makeFirst = false)
        {
            var scenes = new List<EditorBuildSettingsScene>(EditorBuildSettings.scenes);
            int existingIndex = scenes.FindIndex(s => s.path == scenePath);

            if (existingIndex >= 0)
            {
                scenes[existingIndex].enabled = true;
                if (makeFirst && existingIndex > 0)
                {
                    EditorBuildSettingsScene entry = scenes[existingIndex];
                    scenes.RemoveAt(existingIndex);
                    scenes.Insert(0, entry);
                }
            }
            else
            {
                var entry = new EditorBuildSettingsScene(scenePath, true);
                if (makeFirst)
                {
                    scenes.Insert(0, entry);
                }
                else
                {
                    scenes.Add(entry);
                }
            }

            EditorBuildSettings.scenes = scenes.ToArray();
        }
    }
}
```

---

## 2. Configurador seguro de Tags y Layers (`TagAndLayerUtility.cs`)

```csharp
using UnityEditor;
using UnityEngine;

namespace Game.Editor
{
    /// <summary>
    /// Helpers locales del proyecto Unity: solo editan ProjectSettings/TagManager.asset
    /// tras la acción explícita del usuario en el menú del Editor (nunca servicios del SO).
    /// </summary>
    public static class TagAndLayerUtility
    {
        public static void EnsureTag(string tagName)
        {
            Object[] tagManagerAssets = AssetDatabase.LoadAllAssetsAtPath("ProjectSettings/TagManager.asset");
            if (tagManagerAssets == null || tagManagerAssets.Length == 0)
            {
                return;
            }

            var tagManager = new SerializedObject(tagManagerAssets[0]);
            SerializedProperty tags = tagManager.FindProperty("tags");

            for (int i = 0; i < tags.arraySize; i++)
            {
                if (tags.GetArrayElementAtIndex(i).stringValue == tagName)
                {
                    return;
                }
            }

            Undo.RecordObject(tagManagerAssets[0], $"Add Unity Tag '{tagName}'");
            tags.InsertArrayElementAtIndex(tags.arraySize);
            tags.GetArrayElementAtIndex(tags.arraySize - 1).stringValue = tagName;
            tagManager.ApplyModifiedProperties();
        }

        public static int EnsureLayer(string layerName)
        {
            int existing = LayerMask.NameToLayer(layerName);
            if (existing >= 0)
            {
                return existing;
            }

            Object[] tagManagerAssets = AssetDatabase.LoadAllAssetsAtPath("ProjectSettings/TagManager.asset");
            if (tagManagerAssets == null || tagManagerAssets.Length == 0)
            {
                return -1;
            }

            var tagManager = new SerializedObject(tagManagerAssets[0]);
            SerializedProperty layers = tagManager.FindProperty("layers");

            // Layers 0..7 están reservados por Unity.
            for (int i = 8; i < layers.arraySize; i++)
            {
                SerializedProperty element = layers.GetArrayElementAtIndex(i);
                if (string.IsNullOrEmpty(element.stringValue))
                {
                    Undo.RecordObject(tagManagerAssets[0], $"Add Unity Layer '{layerName}'");
                    element.stringValue = layerName;
                    tagManager.ApplyModifiedProperties();
                    return i;
                }
            }

            Debug.LogWarning($"[GameSetup] No free layer slot available for '{layerName}'.");
            return -1;
        }
    }
}
```

---

## 3. Builder idempotente de escena y prefab (`VerticalSliceSceneBuilder.cs`)

```csharp
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Game.Editor
{
    public static class VerticalSliceSceneBuilder
    {
        private const string ScenesFolder = "Assets/_Project/Scenes";
        private const string PrefabsFolder = "Assets/_Project/Prefabs";
        private const string ScenePath = ScenesFolder + "/Main_VerticalSlice.unity";
        private const string PlayerPrefabPath = PrefabsFolder + "/PF_Player.prefab";

        [MenuItem("Tools/GameSetup/Build Vertical Slice Scene")]
        public static void Build()
        {
            if (File.Exists(ScenePath))
            {
                bool overwrite = EditorUtility.DisplayDialog(
                    "Sobrescribir escena existente",
                    $"Ya existe '{ScenePath}'. ¿Deseas sobrescribirla y actualizar la escena en Build Settings?",
                    "Sobrescribir",
                    "Cancelar"
                );
                if (!overwrite)
                {
                    return;
                }
            }

            if (!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo())
            {
                return;
            }

            EditorAssetHelpers.EnsureFolder(ScenesFolder);
            EditorAssetHelpers.EnsureFolder(PrefabsFolder);

            TagAndLayerUtility.EnsureLayer("Ground");
            TagAndLayerUtility.EnsureLayer("Enemy");

            GameObject playerPrefab = CreateOrUpdatePlayerPrefab();

            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);

            GameObject ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Ground";
            ground.layer = Mathf.Max(0, LayerMask.NameToLayer("Ground"));
            ground.transform.localScale = new Vector3(3f, 1f, 3f);

            var playerInstance = (GameObject)PrefabUtility.InstantiatePrefab(playerPrefab, scene);
            playerInstance.transform.position = new Vector3(0f, 1f, 0f);

            EditorSceneManager.MarkSceneDirty(scene);
            EditorSceneManager.SaveScene(scene, ScenePath);
            EditorAssetHelpers.AddSceneToBuildSettings(ScenePath, makeFirst: true);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();

            Selection.activeObject = playerInstance;
            Debug.Log($"[GameSetup] Vertical Slice listo en: {ScenePath}");
        }

        private static GameObject CreateOrUpdatePlayerPrefab()
        {
            GameObject existing = AssetDatabase.LoadAssetAtPath<GameObject>(PlayerPrefabPath);
            if (existing != null)
            {
                return existing;
            }

            GameObject temp = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            temp.name = "PF_Player";
            temp.tag = "Player";

            GameObject saved = PrefabUtility.SaveAsPrefabAsset(temp, PlayerPrefabPath);
            Object.DestroyImmediate(temp);
            return saved;
        }
    }
}
```

---

## 4. Plantilla `CustomEditor` con botón de utilidad

```csharp
using UnityEditor;
using UnityEngine;

namespace Game.Editor
{
    // Reemplaza `MonoBehaviour` por tu tipo concreto (ej. LevelGenerator).
    // [CustomEditor(typeof(LevelGenerator))]
    public sealed class ExampleCustomEditor : UnityEditor.Editor
    {
        public override void OnInspectorGUI()
        {
            DrawDefaultInspector();
            EditorGUILayout.Space(8f);

            if (GUILayout.Button("Rebuild Preview", GUILayout.Height(28f)))
            {
                Undo.RecordObject(target, "Rebuild Preview");
                // ((LevelGenerator)target).Rebuild();
                EditorUtility.SetDirty(target);
            }
        }
    }
}
```
