# Plantillas de Inventario y Guardado Atómico JSON (Unity 6)

---

## 1. `ItemDataSO.cs` y `InventoryModel.cs` (C# puro testeable)

```csharp
using System;
using System.Collections.Generic;
using UnityEngine;

namespace Game.Inventory
{
    [CreateAssetMenu(menuName = "Game/Inventory/Item Data", fileName = "SO_Item_")]
    public sealed class ItemDataSO : ScriptableObject
    {
        [SerializeField] private string itemId = "item_id";
        [SerializeField] private string displayName = "New Item";
        [SerializeField, TextArea] private string description;
        [SerializeField] private Sprite icon;
        [SerializeField, Min(1)] private int maxStack = 99;

        public string ItemId => itemId;
        public string DisplayName => displayName;
        public string Description => description;
        public Sprite Icon => icon;
        public int MaxStack => maxStack;
    }

    [Serializable]
    public struct InventorySlotData
    {
        public string itemId;
        public int quantity;
    }

    public sealed class InventoryModel
    {
        private readonly List<InventorySlotData> slots;
        public int Capacity { get; }
        public IReadOnlyList<InventorySlotData> Slots => slots;

        public event Action Changed;

        public InventoryModel(int capacity)
        {
            Capacity = Math.Max(1, capacity);
            slots = new List<InventorySlotData>(Capacity);
            for (int i = 0; i < Capacity; i++)
            {
                slots.Add(default);
            }
        }

        public bool TryAdd(string itemId, int maxStack, int amount, out int remaining)
        {
            remaining = Math.Max(0, amount);
            if (string.IsNullOrEmpty(itemId) || remaining == 0 || maxStack < 1)
            {
                return false;
            }

            bool modified = false;

            // 1. Apilar en slots existentes
            for (int i = 0; i < slots.Count && remaining > 0; i++)
            {
                InventorySlotData slot = slots[i];
                if (slot.itemId != itemId || slot.quantity >= maxStack)
                {
                    continue;
                }

                int add = Math.Min(maxStack - slot.quantity, remaining);
                slot.quantity += add;
                slots[i] = slot;
                remaining -= add;
                modified = true;
            }

            // 2. Ocupar slots vacíos
            for (int i = 0; i < slots.Count && remaining > 0; i++)
            {
                InventorySlotData slot = slots[i];
                if (!string.IsNullOrEmpty(slot.itemId) && slot.quantity > 0)
                {
                    continue;
                }

                int add = Math.Min(maxStack, remaining);
                slots[i] = new InventorySlotData { itemId = itemId, quantity = add };
                remaining -= add;
                modified = true;
            }

            if (modified)
            {
                Changed?.Invoke();
            }

            return remaining == 0;
        }

        public bool TryRemove(string itemId, int amount)
        {
            if (string.IsNullOrEmpty(itemId) || amount <= 0 || GetCount(itemId) < amount)
            {
                return false;
            }

            int toRemove = amount;
            for (int i = slots.Count - 1; i >= 0 && toRemove > 0; i--)
            {
                InventorySlotData slot = slots[i];
                if (slot.itemId != itemId || slot.quantity <= 0)
                {
                    continue;
                }

                int take = Math.Min(slot.quantity, toRemove);
                slot.quantity -= take;
                toRemove -= take;
                slots[i] = slot.quantity > 0 ? slot : default;
            }

            Changed?.Invoke();
            return true;
        }

        public int GetCount(string itemId)
        {
            int total = 0;
            for (int i = 0; i < slots.Count; i++)
            {
                if (slots[i].itemId == itemId)
                {
                    total += slots[i].quantity;
                }
            }
            return total;
        }

        public InventorySlotData[] ExportSnapshot()
        {
            return slots.ToArray();
        }

        public void RestoreSnapshot(IReadOnlyList<InventorySlotData> snapshot)
        {
            for (int i = 0; i < slots.Count; i++)
            {
                slots[i] = (snapshot != null && i < snapshot.Count) ? snapshot[i] : default;
            }
            Changed?.Invoke();
        }
    }
}
```

---

## 2. Contrato `ISaveable` y `SaveEnvelope` versionado

```csharp
using System;
using System.Collections.Generic;

namespace Game.Save
{
    public interface ISaveable
    {
        string SaveKey { get; }
        string CaptureJson();
        void RestoreJson(string json);
    }

    [Serializable]
    public sealed class SaveSectionEntry
    {
        public string key;
        public string payloadJson;
    }

    [Serializable]
    public sealed class SaveEnvelope
    {
        public int schemaVersion = 1;
        public string savedAtUtc;
        public List<SaveSectionEntry> sections = new();
    }
}
```

---

## 3. `AtomicJsonSaveService.cs` (escritura `.tmp` → `.bak` → `.json`)

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using UnityEngine;

namespace Game.Save
{
    public sealed class AtomicJsonSaveService
    {
        public const int CurrentSchemaVersion = 1;
        private readonly string baseDirectory;

        public AtomicJsonSaveService(string customDirectory = null)
        {
            baseDirectory = string.IsNullOrEmpty(customDirectory)
                ? Path.Combine(Application.persistentDataPath, "Saves")
                : customDirectory;
        }

        public string GetSavePath(string slotName)
        {
            string safe = SanitizeSlotName(slotName);
            return Path.Combine(baseDirectory, $"{safe}.json");
        }

        public void Save(string slotName, IEnumerable<ISaveable> saveables)
        {
            Directory.CreateDirectory(baseDirectory);

            var envelope = new SaveEnvelope
            {
                schemaVersion = CurrentSchemaVersion,
                savedAtUtc = DateTime.UtcNow.ToString("O"),
                sections = new List<SaveSectionEntry>()
            };

            foreach (ISaveable item in saveables)
            {
                if (item == null || string.IsNullOrEmpty(item.SaveKey))
                {
                    continue;
                }

                envelope.sections.Add(new SaveSectionEntry
                {
                    key = item.SaveKey,
                    payloadJson = item.CaptureJson() ?? "{}"
                });
            }

            string json = JsonUtility.ToJson(envelope, prettyPrint: true);
            string targetPath = GetSavePath(slotName);
            string tempPath = targetPath + ".tmp";
            string backupPath = targetPath + ".bak";

            File.WriteAllText(tempPath, json, Encoding.UTF8);

            if (File.Exists(targetPath))
            {
                File.Copy(targetPath, backupPath, overwrite: true);
                File.Replace(tempPath, targetPath, backupPath, ignoreMetadataErrors: true);
            }
            else
            {
                File.Move(tempPath, targetPath);
            }
        }

        public bool TryLoad(string slotName, IEnumerable<ISaveable> saveables)
        {
            string targetPath = GetSavePath(slotName);
            string backupPath = targetPath + ".bak";

            SaveEnvelope envelope = TryReadEnvelope(targetPath);
            if (envelope == null)
            {
                envelope = TryReadEnvelope(backupPath);
                if (envelope != null)
                {
                    Debug.LogWarning($"[SaveService] Primary save unreadable; recovered from backup: {backupPath}");
                }
            }

            if (envelope == null)
            {
                return false;
            }

            MigrateIfNeeded(envelope);

            var map = new Dictionary<string, string>(StringComparer.Ordinal);
            foreach (SaveSectionEntry entry in envelope.sections)
            {
                if (!string.IsNullOrEmpty(entry.key))
                {
                    map[entry.key] = entry.payloadJson;
                }
            }

            foreach (ISaveable item in saveables)
            {
                if (item != null && map.TryGetValue(item.SaveKey, out string payload))
                {
                    item.RestoreJson(payload);
                }
            }

            return true;
        }

        private static SaveEnvelope TryReadEnvelope(string path)
        {
            if (!File.Exists(path))
            {
                return null;
            }

            try
            {
                string raw = File.ReadAllText(path, Encoding.UTF8);
                if (string.IsNullOrWhiteSpace(raw))
                {
                    return null;
                }

                SaveEnvelope parsed = JsonUtility.FromJson<SaveEnvelope>(raw);
                return parsed != null && parsed.sections != null ? parsed : null;
            }
            catch (Exception ex)
            {
                Debug.LogWarning($"[SaveService] Failed reading '{path}': {ex.Message}");
                return null;
            }
        }

        private static void MigrateIfNeeded(SaveEnvelope envelope)
        {
            // Añade pasos v1 -> v2 -> v3 aquí cuando cambies esquemas en producción.
            if (envelope.schemaVersion < CurrentSchemaVersion)
            {
                envelope.schemaVersion = CurrentSchemaVersion;
            }
        }

        private static string SanitizeSlotName(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw))
            {
                return "slot_0";
            }

            var sb = new StringBuilder(raw.Length);
            foreach (char c in raw)
            {
                if (char.IsLetterOrDigit(c) || c == '_' || c == '-')
                {
                    sb.Append(c);
                }
            }

            return sb.Length > 0 ? sb.ToString() : "slot_0";
        }
    }
}
```

> **Nota multiplataforma**: en algunas versiones de Mono/Linux `File.Replace` puede comportarse distinto entre volúmenes; al vivir `.tmp`, `.bak` y `.json` en el mismo directorio (`baseDirectory`), el reemplazo es seguro y local.
