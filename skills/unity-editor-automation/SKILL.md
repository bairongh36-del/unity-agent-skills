---
name: unity-editor-automation
description: >-
  Automatiza la creación de escenas, prefabs, ScriptableObjects, tags, layers e inspectores personalizados en Unity mediante scripts de Editor con [MenuItem], evitando editar archivos YAML manualmente. Úsala cuando el usuario pida crear o armar una escena, prefab, nivel, asset o herramienta de editor (Editor script, scene builder, MenuItem, PrefabUtility, SerializedObject, CustomEditor).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.2.1"
  category: "foundation"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Editor Automation

Construye escenas jugables, prefabs y assets en **un solo clic** desde el menú del Editor de Unity, eliminando por completo la frágil edición manual de archivos YAML.

## Prompts simples que activan esta skill

- "Crea un script de editor que arme la escena inicial jugable automáticamente."
- "Genera prefabs de player, enemigo y moneda con un botón en el menú Tools."
- "Añade un botón en el Inspector para recalcular el nivel."
- "Build an editor tool that generates ScriptableObject configs and configures layers."

## Reglas de oro (Unity 6 + LTS)

1. **NUNCA edites `.unity`, `.prefab`, `.asset` ni `.controller` YAML a mano**: un GUID mal puesto o un `fileID` roto corrompe el proyecto entero. Siempre genera código C# en `Assets/_Project/Scripts/Editor/`.
2. **Idempotencia y confirmación antes de sobrescribir**: si el usuario ejecuta el `[MenuItem]` dos veces, verifica `File.Exists(scenePath)` y muestra `EditorUtility.DisplayDialog` **antes** de modificar escenas, `TagManager.asset`, `EditorBuildSettings.scenes` o cualquier otro asset local del proyecto.
3. **Usa `SerializedObject` para asignar campos `[SerializeField]`**: nunca uses reflexión frágil ni hagas campos `public` solo para el builder. Llama siempre `ApplyModifiedPropertiesWithoutUndo()` (en creación nueva) o `ApplyModifiedProperties()` (en edición).
4. **Registra `Undo` y limita el alcance al proyecto Unity**: usa `Undo.RegisterCreatedObjectUndo`, `Undo.RecordObject` (incluido `TagManager.asset`) y `EditorSceneManager.MarkSceneDirty`. Los scripts de Editor solo tocan archivos locales dentro de `Assets/_Project/` y `ProjectSettings/` cuando el usuario hace clic explícito en el menú `[MenuItem]` (nunca modifican servicios ni configuración del sistema operativo).
5. **Persistencia real**: después de crear o modificar assets, llama a `EditorUtility.SetDirty(asset)`, `AssetDatabase.SaveAssets()` y `AssetDatabase.Refresh()`.
6. **Protege el build**: todo script con `using UnityEditor;` debe vivir dentro de una carpeta `Editor/` (idealmente con `Game.Editor.asmdef`) o envuelto en `#if UNITY_EDITOR`.

### Anti-patrones prohibidos

- Inventar GUIDs de 32 caracteres hexadecimales para escribir un `.meta` o `.unity` directamente.
- Crear carpetas con `Directory.CreateDirectory` sin llamar luego a `AssetDatabase.Refresh()` (mejor usa `AssetDatabase.CreateFolder` recursivo).
- Asignar `material` compartido en lugar de guardar el `.mat` como asset real (`AssetDatabase.CreateAsset`).
- Modificar `ProjectSettings/TagManager.asset` como texto plano en lugar de usar `SerializedObject` sobre `AssetDatabase.LoadAllAssetsAtPath("ProjectSettings/TagManager.asset")[0]`.

## Flujo de trabajo paso a paso

### Paso 1: Confirmar que el Builder sea seguro y repetible

Define claramente el menú en `Tools/GameSetup/<NombreDescriptivo>`:

- Comprueba `File.Exists(scenePath)` **antes** de cualquier cambio y pide confirmación mediante `EditorUtility.DisplayDialog` si la escena ya existe (si el usuario cancela, aborta sin tocar tags, layers ni Build Settings).
- Asegura la existencia de carpetas destino (`Assets/_Project/Scenes`, `Assets/_Project/Prefabs`, `Assets/_Project/ScriptableObjects`).
- Crea o reutiliza los `ScriptableObject` de configuración antes de enlazarlos en prefabs.

### Paso 2: Crear o actualizar assets y prefabs

1. Para materiales, `ScriptableObject` o `InputActionAsset`: comprueba primero `AssetDatabase.LoadAssetAtPath<T>(path)`.
2. Para prefabs: instancia un `GameObject` temporal en memoria/escena, añade componentes, cablea campos con `SerializedObject`, guarda con `PrefabUtility.SaveAsPrefabAsset(go, prefabPath)` y destruye el temporal con `Object.DestroyImmediate(go)`.
3. Para layers y tags: usa el helper con `TagManager.asset` descrito en [references/editor-scaffolding-patterns.md](references/editor-scaffolding-patterns.md).

### Paso 3: Construir la escena y registrarla en Build Settings

1. Crea una escena limpia con `EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single)` (o `DefaultGameObjects` para 3D rápido).
2. Instancia los prefabs con `PrefabUtility.InstantiatePrefab(prefab)` para preservar el enlace al prefab.
3. Añade cámara, iluminación, suelo/plataformas, jugador, UI/EventSystem y `GameStateController`.
4. Guarda con `EditorSceneManager.SaveScene(scene, scenePath)` y añádela a `EditorBuildSettings.scenes` sin duplicar entradas.

### Paso 4: Exponer Inspectores útiles (si aporta claridad)

- Si un sistema requiere generar datos (oleadas, niveles, tablas), añade un `[CustomEditor(typeof(...))]` con botones claros (`GUILayout.Button`) que invoquen métodos con `Undo`.
- Al final del `[MenuItem]`, imprime `Debug.Log("[GameSetup] Escena creada correctamente en ...")` y selecciona el objeto o escena principal con `Selection.activeObject`.

### Paso 5: Instruir al usuario

En tu respuesta final indica exactamente:
- `Unity → Tools → GameSetup → <Nombre del menú>`
- Qué archivos se generarán automáticamente al pulsarlo.

## Checklist de verificación

- [ ] No se editó manualmente ningún archivo `.unity`, `.prefab`, `.asset` ni `.meta`.
- [ ] Todos los scripts de Editor están bajo `Assets/_Project/Scripts/Editor/` (con `includePlatforms: ["Editor"]`) y solo actúan sobre archivos locales del proyecto tras clic del usuario.
- [ ] El menú `[MenuItem]` verifica `File.Exists(scenePath)` y pide confirmación con `EditorUtility.DisplayDialog` antes de sobrescribir escenas o modificar `TagManager`/`Build Settings`.
- [ ] Todas las referencias privadas `[SerializeField]` se asignan mediante `SerializedObject` (con `Undo` registrado en ediciones de configuración).
- [ ] Se llama a `AssetDatabase.SaveAssets()` y se añade la escena a `EditorBuildSettings.scenes`.

## Referencias

- Plantillas C# completas (`EditorAssetHelpers`, `VerticalSliceSceneBuilder`, `TagAndLayerUtility` y `CustomEditor`) en [references/editor-scaffolding-patterns.md](references/editor-scaffolding-patterns.md).
