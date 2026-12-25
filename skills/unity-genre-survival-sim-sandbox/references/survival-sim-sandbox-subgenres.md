# Plantillas de Survival, Simulación y Sandbox (Unity 6)

---

## 1. Survival: `SurvivalVitalsModel.cs` (C# puro)

```csharp
using System;

namespace Game.Genres.SurvivalSim
{
    public sealed class SurvivalVitalsModel
    {
        public float Hunger { get; private set; } = 100f;
        public float Thirst { get; private set; } = 100f;
        public float Stamina { get; private set; } = 100f;

        public bool IsStarving => Hunger <= 0f;
        public bool IsDehydrated => Thirst <= 0f;

        public event Action Changed;

        public void Tick(float deltaSeconds, float hungerDrainPerSec, float thirstDrainPerSec)
        {
            Hunger = Math.Max(0f, Hunger - hungerDrainPerSec * deltaSeconds);
            Thirst = Math.Max(0f, Thirst - thirstDrainPerSec * deltaSeconds);
            Changed?.Invoke();
        }

        public void RestoreFood(float amount)
        {
            Hunger = Math.Clamp(Hunger + Math.Max(0f, amount), 0f, 100f);
            Changed?.Invoke();
        }

        public void RestoreWater(float amount)
        {
            Thirst = Math.Clamp(Thirst + Math.Max(0f, amount), 0f, 100f);
            Changed?.Invoke();
        }
    }
}
```

---

## 2. Crafting atómico: `CraftingRecipeSO.cs` y `CraftingService.cs`

```csharp
using System;
using System.Collections.Generic;
using Game.Inventory;
using UnityEngine;

namespace Game.Genres.SurvivalSim
{
    [Serializable]
    public struct RecipeIngredient
    {
        public ItemDataSO item;
        [Min(1)] public int amount;
    }

    [CreateAssetMenu(menuName = "Game/Survival/Crafting Recipe", fileName = "SO_Recipe_")]
    public sealed class CraftingRecipeSO : ScriptableObject
    {
        public string recipeId = "recipe_01";
        public List<RecipeIngredient> ingredients = new();
        public ItemDataSO outputItem;
        [Min(1)] public int outputAmount = 1;
    }

    public static class CraftingService
    {
        public static bool CanCraft(CraftingRecipeSO recipe, InventoryModel inventory)
        {
            if (recipe == null || inventory == null || recipe.outputItem == null || recipe.outputAmount <= 0)
            {
                return false;
            }

            if (recipe.ingredients == null)
            {
                return false;
            }

            // Agrupa ingredientes duplicados para evitar falsos positivos en recetas repetidas.
            var requiredTotals = new Dictionary<string, int>();
            foreach (RecipeIngredient ing in recipe.ingredients)
            {
                if (ing.item == null || string.IsNullOrEmpty(ing.item.ItemId) || ing.amount <= 0)
                {
                    return false;
                }

                requiredTotals.TryGetValue(ing.item.ItemId, out int current);
                requiredTotals[ing.item.ItemId] = current + ing.amount;
            }

            foreach (KeyValuePair<string, int> pair in requiredTotals)
            {
                if (inventory.GetCount(pair.Key) < pair.Value)
                {
                    return false;
                }
            }

            // Simula consumo y salida en un clon temporal sin mutar ni disparar eventos en el inventario real.
            var scratch = new InventoryModel(inventory.Capacity);
            scratch.RestoreSnapshot(inventory.ExportSnapshot());

            foreach (KeyValuePair<string, int> pair in requiredTotals)
            {
                if (!scratch.TryRemove(pair.Key, pair.Value))
                {
                    return false;
                }
            }

            return scratch.TryAdd(recipe.outputItem.ItemId, recipe.outputItem.MaxStack, recipe.outputAmount, out int remaining)
                   && remaining == 0;
        }

        public static bool TryCraft(CraftingRecipeSO recipe, InventoryModel inventory)
        {
            if (!CanCraft(recipe, inventory))
            {
                return false;
            }

            InventorySlotData[] backup = inventory.ExportSnapshot();

            foreach (RecipeIngredient ing in recipe.ingredients)
            {
                if (!inventory.TryRemove(ing.item.ItemId, ing.amount))
                {
                    inventory.RestoreSnapshot(backup);
                    return false;
                }
            }

            bool added = inventory.TryAdd(
                recipe.outputItem.ItemId,
                recipe.outputItem.MaxStack,
                recipe.outputAmount,
                out int remaining
            );

            if (!added || remaining > 0)
            {
                inventory.RestoreSnapshot(backup);
                return false;
            }

            return true;
        }
    }
}
```

---

## 3. Base Building / City Builder: `GridPlacementValidator.cs`

```csharp
using System.Collections.Generic;
using UnityEngine;

namespace Game.Genres.SurvivalSim
{
    public sealed class GridPlacementValidator
    {
        private readonly HashSet<Vector2Int> occupiedCells = new();
        public float CellSize { get; }

        public GridPlacementValidator(float cellSize = 1f)
        {
            CellSize = Mathf.Max(0.1f, cellSize);
        }

        public Vector2Int WorldToCell(Vector3 worldPos)
        {
            return new Vector2Int(
                Mathf.RoundToInt(worldPos.x / CellSize),
                Mathf.RoundToInt(worldPos.z / CellSize)
            );
        }

        public Vector3 CellToWorld(Vector2Int cell, float y = 0f)
        {
            return new Vector3(cell.x * CellSize, y, cell.y * CellSize);
        }

        public bool CanPlace(Vector2Int origin, Vector2Int size)
        {
            for (int x = 0; x < size.x; x++)
            {
                for (int z = 0; z < size.y; z++)
                {
                    if (occupiedCells.Contains(new Vector2Int(origin.x + x, origin.y + z)))
                    {
                        return false;
                    }
                }
            }
            return true;
        }

        public bool TryOccupy(Vector2Int origin, Vector2Int size)
        {
            if (!CanPlace(origin, size))
            {
                return false;
            }

            for (int x = 0; x < size.x; x++)
            {
                for (int z = 0; z < size.y; z++)
                {
                    occupiedCells.Add(new Vector2Int(origin.x + x, origin.y + z));
                }
            }
            return true;
        }
    }
}
```

---

## 4. Farming / Cozy Sim: `DayNightCalendarClock.cs` y `CropPlotModel.cs`

```csharp
using System;

namespace Game.Genres.SurvivalSim
{
    public enum Season { Spring, Summer, Autumn, Winter }

    public sealed class DayNightCalendarClock
    {
        public int Day { get; private set; } = 1;
        public Season CurrentSeason { get; private set; } = Season.Spring;
        public int Year { get; private set; } = 1;
        public float NormalizedTimeOfDay { get; private set; } = 0.25f; // 06:00

        private readonly int daysPerSeason;
        private readonly float secondsPerGameDay;

        public event Action<int, Season, int> DayStarted;

        public DayNightCalendarClock(int daysPerSeason = 28, float secondsPerGameDay = 600f)
        {
            this.daysPerSeason = Math.Max(1, daysPerSeason);
            this.secondsPerGameDay = Math.Max(10f, secondsPerGameDay);
        }

        public void Tick(float deltaSeconds)
        {
            NormalizedTimeOfDay += deltaSeconds / secondsPerGameDay;
            if (NormalizedTimeOfDay >= 1f)
            {
                AdvanceToNextDay();
            }
        }

        public void AdvanceToNextDay()
        {
            NormalizedTimeOfDay = 0.25f;
            Day++;
            if (Day > daysPerSeason)
            {
                Day = 1;
                int nextSeason = ((int)CurrentSeason + 1) % 4;
                CurrentSeason = (Season)nextSeason;
                if (CurrentSeason == Season.Spring)
                {
                    Year++;
                }
            }
            DayStarted?.Invoke(Day, CurrentSeason, Year);
        }
    }

    public sealed class CropPlotModel
    {
        public string CropId { get; private set; }
        public int DaysToMature { get; private set; }
        public int GrowthDays { get; private set; }
        public bool IsWatered { get; private set; }

        public bool IsEmpty => string.IsNullOrEmpty(CropId);
        public bool IsReadyToHarvest => !IsEmpty && GrowthDays >= DaysToMature;

        public void Plant(string cropId, int daysToMature)
        {
            CropId = cropId;
            DaysToMature = Math.Max(1, daysToMature);
            GrowthDays = 0;
            IsWatered = false;
        }

        public void Water() => IsWatered = !IsEmpty;

        public void OnNewDay()
        {
            if (!IsEmpty && IsWatered && !IsReadyToHarvest)
            {
                GrowthDays++;
            }
            IsWatered = false;
        }

        public string Harvest()
        {
            if (!IsReadyToHarvest)
            {
                return null;
            }

            string harvested = CropId;
            CropId = null;
            GrowthDays = 0;
            IsWatered = false;
            return harvested;
        }
    }
}
```
