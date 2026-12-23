---
name: unity-inventory-and-save
description: >-
  Implementa inventarios basados en ScriptableObjects (ItemDataSO + modelo C# puro testeable) y persistencia segura con guardado JSON atómico en Application.persistentDataPath (.tmp + .bak + schemaVersion + ISaveable + Awaitable). Úsala cuando el usuario pida inventario, objetos, equipamiento, guardar partida, cargar progreso o checkpoints persistentes (inventory, save system, load, JSON persistence, ScriptableObject items).
license: MIT
metadata:
  author: unity-agent-skills
  version: "1.0.0"
  category: "systems"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Inventory and Save

Construye inventarios limpios y un **sistema de guardado resistente a corrupción** (si el juego se cierra o se apaga la PC en medio de la escritura, la partida nunca se pierde).

## Prompts simples que activan esta skill

- "Crea un inventario con slots, apilado de ítems y ScriptableObjects."
- "Implementa guardar y cargar partida en JSON de forma segura."
- "Añade soporte para versionar el archivo de guardado y migrar partidas viejas."
- "Build an ISaveable atomic JSON save service with backup fallback."

## Reglas de oro (Unity 6 + LTS)

1. **Nunca guardes referencias directas a `ScriptableObject` en JSON**: serializa siempre un **`itemId` string estable** y resuélvelo contra un catálogo/base de datos `ItemDatabaseSO` al cargar.
2. **Escritura atómica obligatoria**:
   - Escribe primero en `<slot>.json.tmp`.
   - Si el archivo principal `<slot>.json` ya existe, muévelo/cópialo a `<slot>.json.bak`.
   - Reemplaza `<slot>.json` con `<slot>.json.tmp`.
   - Al cargar, si `<slot>.json` está corrupto, intenta recuperar automáticamente desde `<slot>.json.bak`.
3. **Versionado desde el día 1**: incluye `schemaVersion` en la cabecera del guardado para poder migrar partidas antiguas sin borrar el progreso del jugador.
4. **Usa `Application.persistentDataPath`**: nunca escribas archivos de guardado en `Assets/` ni `Application.dataPath` (en builds son solo lectura).
5. **Modelo de inventario en C# puro**: separa `InventoryModel` (sin `MonoBehaviour`, 100% testeable en EditMode) de la UI y del `MonoBehaviour` que lo sostiene.
6. **Datos sensibles / trampas**: para juegos single-player offline JSON legible es ideal para depurar; si requieres anti-tamper ligero, calcula un hash SHA-256 sin prometer seguridad de servidor.

### Anti-patrones prohibidos

- Guardar todo el inventario, vida, posición y ajustes en `PlayerPrefs` (limite de tamaño, sin respaldo, difícil de migrar).
- Usar `BinaryFormatter` (obsoleto e inseguro en .NET moderno).
- Escribir directamente con `File.WriteAllText(savePath, json)` sobre el archivo activo sin temporal ni backup.
- Usar el nombre traducible (`"Espada de Fuego"`) como identificador único en lugar de un `itemId` invariante (`"sword_fire_01"`).

## Flujo de trabajo paso a paso

### Paso 1: Diseñar el modelo de ítems e inventario

1. Crea `ItemDataSO` con `id` único, `displayName`, `icon`, `maxStack` y `description`.
2. Crea `InventoryModel` en C# puro con:
   - `TryAdd(string itemId, int maxStack, int amount)` respetando stacks y capacidad máxima.
   - `TryRemove(string itemId, int amount)`.
   - `GetCount(string itemId)`.
   - Evento `Changed` para que la UI se actualice sin polling.
   - `ExportSnapshot()` / `RestoreSnapshot(...)` para integración trivial con guardado.

### Paso 2: Definir `ISaveable` y el envelope versionado

- Cada sistema persistente expone un `SaveKey` único y serializa/deserializa su propio DTO JSON (`JsonUtility.ToJson` / `JsonUtility.FromJson`).
- `SaveEnvelope` contiene `schemaVersion`, `savedAtUtc`, y un arreglo `List<SaveSectionEntry>` (`key`, `payloadJson`) — así `JsonUtility` lo serializa nativamente sin dependencias externas.

### Paso 3: Implementar `AtomicJsonSaveService`

Usa la plantilla en [references/save-inventory-templates.md](references/save-inventory-templates.md):
- Sanitiza el nombre de slot para evitar *path traversal*.
- Escritura atómica `.tmp` → `.bak` → `.json`.
- Fallback automático a `.bak` con `Debug.LogWarning` si falla el parseo principal.
- Operaciones asíncronas opcionales (`Awaitable.BackgroundThreadAsync()` en Unity 6, o guardado síncrono ligero fuera de `Update`).

### Paso 4: Conectar migraciones

- Crea un método `MigrateIfNeeded(SaveEnvelope envelope)` que eleve `schemaVersion` paso a paso (`v1 → v2 → v3`) antes de distribuir los datos a los `ISaveable`.

### Paso 5: Verificar con EditMode Tests

- Agrega tests unitarios (`unity-testing-and-debugging`) para `TryAdd` con overflow de stack, `TryRemove` insuficiente y ciclo completo `Save → Corrupt main file → Load recovers from .bak`.

## Checklist de verificación

- [ ] `ItemDataSO` usa un `id` string estable (no referencias de objeto ni nombres localizados).
- [ ] `InventoryModel` es C# puro y emite `Changed` al modificarse.
- [ ] `AtomicJsonSaveService` escribe en `.tmp`, mantiene `.bak` y lee desde `Application.persistentDataPath`.
- [ ] No se usa `BinaryFormatter` ni `PlayerPrefs` para partidas complejas.
- [ ] El archivo incluye `schemaVersion` y punto de extensión para migraciones.

## Referencias

- Implementaciones C# completas (`ItemDataSO`, `InventoryModel`, `ISaveable`, `SaveEnvelope` y `AtomicJsonSaveService`) en [references/save-inventory-templates.md](references/save-inventory-templates.md).
