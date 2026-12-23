# Plantillas de Generación Procedural Determinista (C# puro / Unity 6)

---

## 1. `LevelSeedConfigSO.cs`

```csharp
using UnityEngine;

namespace Game.Procedural
{
    [CreateAssetMenu(menuName = "Game/Procedural/Level Seed Config", fileName = "SO_LevelSeed")]
    public sealed class LevelSeedConfigSO : ScriptableObject
    {
        [Header("Seed")]
        public bool useFixedSeed = true;
        public int fixedSeed = 42069;

        [Header("Dungeon BSP")]
        [Min(16)] public int width = 48;
        [Min(16)] public int height = 48;
        [Min(6)] public int minPartitionSize = 10;
        [Min(3)] public int minRoomSize = 5;

        [Header("Perlin Terrain")]
        [Min(0.01f)] public float noiseScale = 12f;
        [Range(1, 6)] public int octaves = 4;
        [Range(0.1f, 0.9f)] public float persistence = 0.5f;
        [Range(1.2f, 3.5f)] public float lacunarity = 2.0f;

        public int ResolveSeed()
        {
            return useFixedSeed ? fixedSeed : System.Environment.TickCount;
        }
    }
}
```

---

## 2. `BspDungeonGenerator.cs` (100% C# puro, conectividad garantizada)

```csharp
using System;
using System.Collections.Generic;

namespace Game.Procedural
{
    public readonly struct IntRect
    {
        public readonly int X;
        public readonly int Y;
        public readonly int Width;
        public readonly int Height;

        public int CenterX => X + Width / 2;
        public int CenterY => Y + Height / 2;

        public IntRect(int x, int y, int width, int height)
        {
            X = x;
            Y = y;
            Width = width;
            Height = height;
        }
    }

    public sealed class DungeonMapData
    {
        public int Width { get; }
        public int Height { get; }
        public bool[,] Walkable { get; }
        public List<IntRect> Rooms { get; } = new();

        public DungeonMapData(int width, int height)
        {
            Width = width;
            Height = height;
            Walkable = new bool[width, height];
        }
    }

    public static class BspDungeonGenerator
    {
        public static DungeonMapData Generate(int width, int height, int minPartitionSize, int minRoomSize, int seed)
        {
            var rng = new Random(seed);
            var map = new DungeonMapData(Math.Max(16, width), Math.Max(16, height));
            var leaves = new List<IntRect>();

            SplitRecursive(new IntRect(1, 1, map.Width - 2, map.Height - 2), minPartitionSize, rng, leaves);

            foreach (IntRect leaf in leaves)
            {
                int roomW = rng.Next(Math.Min(minRoomSize, leaf.Width), Math.Max(minRoomSize, leaf.Width));
                int roomH = rng.Next(Math.Min(minRoomSize, leaf.Height), Math.Max(minRoomSize, leaf.Height));
                int roomX = leaf.X + rng.Next(0, Math.Max(1, leaf.Width - roomW));
                int roomY = leaf.Y + rng.Next(0, Math.Max(1, leaf.Height - roomH));

                var room = new IntRect(roomX, roomY, roomW, roomH);
                map.Rooms.Add(room);
                CarveRect(map, room);
            }

            // Conectar salas secuencialmente asegura un grafo 100% conexo.
            for (int i = 1; i < map.Rooms.Count; i++)
            {
                IntRect a = map.Rooms[i - 1];
                IntRect b = map.Rooms[i];
                CarveCorridor(map, a.CenterX, a.CenterY, b.CenterX, b.CenterY, rng.Next(0, 2) == 0);
            }

            return map;
        }

        private static void SplitRecursive(IntRect area, int minSize, Random rng, List<IntRect> leaves)
        {
            bool canSplitH = area.Height >= minSize * 2;
            bool canSplitV = area.Width >= minSize * 2;

            if (!canSplitH && !canSplitV)
            {
                leaves.Add(area);
                return;
            }

            bool splitHorizontal = canSplitH && (!canSplitV || area.Height > area.Width || (area.Height == area.Width && rng.Next(0, 2) == 0));

            if (splitHorizontal)
            {
                int split = rng.Next(minSize, area.Height - minSize + 1);
                SplitRecursive(new IntRect(area.X, area.Y, area.Width, split), minSize, rng, leaves);
                SplitRecursive(new IntRect(area.X, area.Y + split, area.Width, area.Height - split), minSize, rng, leaves);
            }
            else
            {
                int split = rng.Next(minSize, area.Width - minSize + 1);
                SplitRecursive(new IntRect(area.X, area.Y, split, area.Height), minSize, rng, leaves);
                SplitRecursive(new IntRect(area.X + split, area.Y, area.Width - split, area.Height), minSize, rng, leaves);
            }
        }

        private static void CarveRect(DungeonMapData map, IntRect rect)
        {
            for (int x = rect.X; x < rect.X + rect.Width; x++)
            {
                for (int y = rect.Y; y < rect.Y + rect.Height; y++)
                {
                    if (x > 0 && y > 0 && x < map.Width - 1 && y < map.Height - 1)
                    {
                        map.Walkable[x, y] = true;
                    }
                }
            }
        }

        private static void CarveCorridor(DungeonMapData map, int x0, int y0, int x1, int y1, bool horizontalFirst)
        {
            if (horizontalFirst)
            {
                CarveHorizontal(map, x0, x1, y0);
                CarveVertical(map, y0, y1, x1);
            }
            else
            {
                CarveVertical(map, y0, y1, x0);
                CarveHorizontal(map, x0, x1, y1);
            }
        }

        private static void CarveHorizontal(DungeonMapData map, int x0, int x1, int y)
        {
            int start = Math.Min(x0, x1);
            int end = Math.Max(x0, x1);
            for (int x = start; x <= end; x++)
            {
                if (x > 0 && y > 0 && x < map.Width - 1 && y < map.Height - 1)
                {
                    map.Walkable[x, y] = true;
                }
            }
        }

        private static void CarveVertical(DungeonMapData map, int y0, int y1, int x)
        {
            int start = Math.Min(y0, y1);
            int end = Math.Max(y0, y1);
            for (int y = start; y <= end; y++)
            {
                if (x > 0 && y > 0 && x < map.Width - 1 && y < map.Height - 1)
                {
                    map.Walkable[x, y] = true;
                }
            }
        }
    }
}
```

---

## 3. `PerlinMapGenerator.cs` (ruido fractal por octavas con `seed`)

```csharp
using System;
using UnityEngine;

namespace Game.Procedural
{
    public static class PerlinMapGenerator
    {
        public static float[,] GenerateHeightMap(
            int width,
            int height,
            int seed,
            float scale,
            int octaves,
            float persistence,
            float lacunarity)
        {
            var result = new float[width, height];
            var rng = new System.Random(seed);
            var octaveOffsets = new Vector2[Math.Max(1, octaves)];

            for (int i = 0; i < octaveOffsets.Length; i++)
            {
                octaveOffsets[i] = new Vector2(rng.Next(-10000, 10000), rng.Next(-10000, 10000));
            }

            float safeScale = Math.Max(0.0001f, scale);
            float minVal = float.MaxValue;
            float maxVal = float.MinValue;

            for (int y = 0; y < height; y++)
            {
                for (int x = 0; x < width; x++)
                {
                    float amplitude = 1f;
                    float frequency = 1f;
                    float noiseHeight = 0f;

                    for (int o = 0; o < octaveOffsets.Length; o++)
                    {
                        float sampleX = (x / safeScale) * frequency + octaveOffsets[o].x;
                        float sampleY = (y / safeScale) * frequency + octaveOffsets[o].y;
                        float perlin = Mathf.PerlinNoise(sampleX, sampleY) * 2f - 1f;
                        noiseHeight += perlin * amplitude;
                        amplitude *= persistence;
                        frequency *= lacunarity;
                    }

                    if (noiseHeight < minVal) minVal = noiseHeight;
                    if (noiseHeight > maxVal) maxVal = noiseHeight;
                    result[x, y] = noiseHeight;
                }
            }

            for (int y = 0; y < height; y++)
            {
                for (int x = 0; x < width; x++)
                {
                    result[x, y] = Mathf.InverseLerp(minVal, maxVal, result[x, y]);
                }
            }

            return result;
        }
    }
}
```
