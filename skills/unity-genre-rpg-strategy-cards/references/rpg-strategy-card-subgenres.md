# Plantillas C# puras: RPG, Estrategia y Deckbuilder (Unity 6)

---

## 1. JRPG / SRPG: `TurnOrderQueue.cs`

```csharp
using System;
using System.Collections.Generic;

namespace Game.Genres.Strategy
{
    public sealed class TurnCombatant
    {
        public string Id { get; }
        public int Speed { get; }
        public bool IsAlive { get; set; } = true;

        public TurnCombatant(string id, int speed)
        {
            Id = id;
            Speed = speed;
        }
    }

    public sealed class TurnOrderQueue
    {
        private readonly List<TurnCombatant> order = new();
        private int cursor;

        public void RebuildRound(IEnumerable<TurnCombatant> combatants)
        {
            order.Clear();
            foreach (TurnCombatant c in combatants)
            {
                if (c != null && c.IsAlive)
                {
                    order.Add(c);
                }
            }

            // Mayor velocidad actúa primero; empate estable por Id.
            order.Sort((a, b) =>
            {
                int cmp = b.Speed.CompareTo(a.Speed);
                return cmp != 0 ? cmp : string.CompareOrdinal(a.Id, b.Id);
            });

            cursor = 0;
        }

        public TurnCombatant NextAlive()
        {
            int attempts = 0;
            while (order.Count > 0 && attempts < order.Count)
            {
                if (cursor >= order.Count)
                {
                    cursor = 0;
                }

                TurnCombatant candidate = order[cursor++];
                if (candidate.IsAlive)
                {
                    return candidate;
                }
                attempts++;
            }
            return null;
        }
    }
}
```

---

## 2. Deckbuilder: `DeckCycleModel<TCard>` (con rebarajado Fisher-Yates)

```csharp
using System;
using System.Collections.Generic;

namespace Game.Genres.Strategy
{
    public sealed class DeckCycleModel<TCard>
    {
        private readonly List<TCard> drawPile = new();
        private readonly List<TCard> hand = new();
        private readonly List<TCard> discardPile = new();
        private readonly Random rng;

        public IReadOnlyList<TCard> DrawPile => drawPile;
        public IReadOnlyList<TCard> Hand => hand;
        public IReadOnlyList<TCard> DiscardPile => discardPile;

        public event Action Changed;

        public DeckCycleModel(IEnumerable<TCard> startingDeck, int seed)
        {
            rng = new Random(seed);
            drawPile.AddRange(startingDeck);
            Shuffle(drawPile);
        }

        public int Draw(int count)
        {
            int drawn = 0;
            for (int i = 0; i < count; i++)
            {
                if (drawPile.Count == 0)
                {
                    if (discardPile.Count == 0)
                    {
                        break;
                    }
                    ReshuffleDiscardIntoDraw();
                }

                int last = drawPile.Count - 1;
                hand.Add(drawPile[last]);
                drawPile.RemoveAt(last);
                drawn++;
            }

            if (drawn > 0)
            {
                Changed?.Invoke();
            }
            return drawn;
        }

        public bool PlayFromHand(int handIndex, out TCard playedCard)
        {
            playedCard = default;
            if (handIndex < 0 || handIndex >= hand.Count)
            {
                return false;
            }

            playedCard = hand[handIndex];
            hand.RemoveAt(handIndex);
            discardPile.Add(playedCard);
            Changed?.Invoke();
            return true;
        }

        public void DiscardHand()
        {
            if (hand.Count == 0)
            {
                return;
            }

            discardPile.AddRange(hand);
            hand.Clear();
            Changed?.Invoke();
        }

        private void ReshuffleDiscardIntoDraw()
        {
            drawPile.AddRange(discardPile);
            discardPile.Clear();
            Shuffle(drawPile);
        }

        private void Shuffle(List<TCard> list)
        {
            for (int i = list.Count - 1; i > 0; i--)
            {
                int j = rng.Next(0, i + 1);
                (list[i], list[j]) = (list[j], list[i]);
            }
        }
    }
}
```

---

## 3. Tower Defense: `TargetPrioritySelector.cs`

```csharp
using System.Collections.Generic;
using UnityEngine;

namespace Game.Genres.Strategy
{
    public enum TargetPriority
    {
        Closest,
        FirstOnPath,
        Strongest
    }

    public readonly struct TargetCandidate
    {
        public readonly Transform Transform;
        public readonly float DistanceToTowerSqr;
        public readonly float PathProgress;
        public readonly float CurrentHealth;

        public TargetCandidate(Transform transform, float distanceToTowerSqr, float pathProgress, float currentHealth)
        {
            Transform = transform;
            DistanceToTowerSqr = distanceToTowerSqr;
            PathProgress = pathProgress;
            CurrentHealth = currentHealth;
        }
    }

    public static class TargetPrioritySelector
    {
        public static Transform Select(IReadOnlyList<TargetCandidate> candidates, TargetPriority priority)
        {
            if (candidates == null || candidates.Count == 0)
            {
                return null;
            }

            int bestIdx = 0;
            for (int i = 1; i < candidates.Count; i++)
            {
                bool isBetter = priority switch
                {
                    TargetPriority.FirstOnPath => candidates[i].PathProgress > candidates[bestIdx].PathProgress,
                    TargetPriority.Strongest => candidates[i].CurrentHealth > candidates[bestIdx].CurrentHealth,
                    _ => candidates[i].DistanceToTowerSqr < candidates[bestIdx].DistanceToTowerSqr,
                };

                if (isBetter)
                {
                    bestIdx = i;
                }
            }

            return candidates[bestIdx].Transform;
        }
    }
}
```

---

## 4. RTS: `MarqueeSelectionUtility.cs`

```csharp
using UnityEngine;

namespace Game.Genres.Strategy
{
    public static class MarqueeSelectionUtility
    {
        public static Rect CreateScreenRect(Vector2 startScreenPos, Vector2 currentScreenPos)
        {
            float minX = Mathf.Min(startScreenPos.x, currentScreenPos.x);
            float minY = Mathf.Min(startScreenPos.y, currentScreenPos.y);
            float maxX = Mathf.Max(startScreenPos.x, currentScreenPos.x);
            float maxY = Mathf.Max(startScreenPos.y, currentScreenPos.y);
            return Rect.MinMaxRect(minX, minY, maxX, maxY);
        }

        public static bool IsWorldPointInsideMarquee(Camera cam, Vector3 worldPos, Rect screenRect)
        {
            if (cam == null)
            {
                return false;
            }

            Vector3 screenPos = cam.WorldToScreenPoint(worldPos);
            return screenPos.z >= 0f && screenRect.Contains(new Vector2(screenPos.x, screenPos.y));
        }
    }
}
```
