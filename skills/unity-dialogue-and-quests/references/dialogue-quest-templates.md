# Plantillas de Diálogos Ramificados y Misiones (Unity 6)

---

## 1. `DialogueSO.cs` y `DialogueRunner.cs`

```csharp
using System;
using System.Collections.Generic;
using UnityEngine;

namespace Game.Narrative
{
    [Serializable]
    public sealed class DialogueChoice
    {
        public string choiceText;
        public string targetNodeId;
        public string actionTag;
    }

    [Serializable]
    public sealed class DialogueNode
    {
        public string nodeId = "start";
        public string speakerName;
        [TextArea(2, 5)] public string text;
        public string nextNodeId;
        public string actionTag;
        public List<DialogueChoice> choices = new();
    }

    [CreateAssetMenu(menuName = "Game/Narrative/Dialogue", fileName = "SO_Dlg_")]
    public sealed class DialogueSO : ScriptableObject
    {
        [SerializeField] private string startNodeId = "start";
        [SerializeField] private List<DialogueNode> nodes = new();

        public string StartNodeId => startNodeId;

        public DialogueNode FindNode(string nodeId)
        {
            if (string.IsNullOrEmpty(nodeId))
            {
                return null;
            }

            for (int i = 0; i < nodes.Count; i++)
            {
                if (nodes[i].nodeId == nodeId)
                {
                    return nodes[i];
                }
            }
            return null;
        }
    }

    public sealed class DialogueRunner : MonoBehaviour
    {
        private DialogueSO activeDialogue;
        private DialogueNode currentNode;

        public bool IsPlaying => activeDialogue != null && currentNode != null;
        public DialogueNode CurrentNode => currentNode;

        public event Action<DialogueNode> NodeChanged;
        public event Action<string> ActionTriggered;
        public event Action ConversationEnded;

        public void StartDialogue(DialogueSO dialogue)
        {
            if (dialogue == null)
            {
                return;
            }

            activeDialogue = dialogue;
            MoveToNode(dialogue.StartNodeId);
        }

        public void Advance()
        {
            if (!IsPlaying || (currentNode.choices != null && currentNode.choices.Count > 0))
            {
                return;
            }

            MoveToNode(currentNode.nextNodeId);
        }

        public void ChooseOption(int choiceIndex)
        {
            if (!IsPlaying || currentNode.choices == null || choiceIndex < 0 || choiceIndex >= currentNode.choices.Count)
            {
                return;
            }

            DialogueChoice choice = currentNode.choices[choiceIndex];
            if (!string.IsNullOrEmpty(choice.actionTag))
            {
                ActionTriggered?.Invoke(choice.actionTag);
            }

            MoveToNode(choice.targetNodeId);
        }

        public void EndDialogue()
        {
            if (activeDialogue == null && currentNode == null)
            {
                return;
            }

            activeDialogue = null;
            currentNode = null;
            ConversationEnded?.Invoke();
        }

        private void MoveToNode(string nodeId)
        {
            DialogueNode next = activeDialogue.FindNode(nodeId);
            if (next == null)
            {
                EndDialogue();
                return;
            }

            currentNode = next;
            if (!string.IsNullOrEmpty(next.actionTag))
            {
                ActionTriggered?.Invoke(next.actionTag);
            }

            NodeChanged?.Invoke(next);
        }
    }
}
```

---

## 2. `QuestDataSO.cs` y `QuestTracker.cs` (C# puro + `ISaveable`)

```csharp
using System;
using System.Collections.Generic;
using Game.Save;
using UnityEngine;

namespace Game.Narrative
{
    public enum QuestStatus
    {
        NotStarted,
        Active,
        Completed
    }

    [Serializable]
    public sealed class QuestObjectiveDefinition
    {
        public string objectiveId;
        public string description;
        [Min(1)] public int requiredCount = 1;
    }

    [CreateAssetMenu(menuName = "Game/Narrative/Quest Data", fileName = "SO_Quest_")]
    public sealed class QuestDataSO : ScriptableObject
    {
        [SerializeField] private string questId = "quest_01";
        [SerializeField] private string title = "New Quest";
        [SerializeField, TextArea] private string description;
        [SerializeField] private List<QuestObjectiveDefinition> objectives = new();

        public string QuestId => questId;
        public string Title => title;
        public string Description => description;
        public IReadOnlyList<QuestObjectiveDefinition> Objectives => objectives;
    }

    [Serializable]
    public sealed class ObjectiveProgressDto
    {
        public string objectiveId;
        public int currentCount;
        public int requiredCount;
    }

    [Serializable]
    public sealed class QuestStateDto
    {
        public string questId;
        public QuestStatus status;
        public List<ObjectiveProgressDto> objectives = new();
    }

    [Serializable]
    public sealed class QuestTrackerSaveDto
    {
        public List<QuestStateDto> quests = new();
    }

    public sealed class QuestTracker : ISaveable
    {
        private readonly Dictionary<string, QuestStateDto> questsById = new(StringComparer.Ordinal);

        public string SaveKey => "quests";
        public event Action<QuestStateDto> QuestUpdated;
        public event Action<QuestStateDto> QuestCompleted;

        public bool StartQuest(QuestDataSO data)
        {
            if (data == null || string.IsNullOrEmpty(data.QuestId) || questsById.ContainsKey(data.QuestId))
            {
                return false;
            }

            var state = new QuestStateDto
            {
                questId = data.QuestId,
                status = QuestStatus.Active
            };

            foreach (QuestObjectiveDefinition obj in data.Objectives)
            {
                state.objectives.Add(new ObjectiveProgressDto
                {
                    objectiveId = obj.objectiveId,
                    currentCount = 0,
                    requiredCount = Math.Max(1, obj.requiredCount)
                });
            }

            questsById[data.QuestId] = state;
            QuestUpdated?.Invoke(state);
            return true;
        }

        public void ReportProgress(string objectiveId, int amount = 1)
        {
            if (string.IsNullOrEmpty(objectiveId) || amount <= 0)
            {
                return;
            }

            foreach (QuestStateDto quest in questsById.Values)
            {
                if (quest.status != QuestStatus.Active)
                {
                    continue;
                }

                bool changed = false;
                bool allDone = true;

                for (int i = 0; i < quest.objectives.Count; i++)
                {
                    ObjectiveProgressDto obj = quest.objectives[i];
                    if (obj.objectiveId == objectiveId && obj.currentCount < obj.requiredCount)
                    {
                        obj.currentCount = Math.Min(obj.requiredCount, obj.currentCount + amount);
                        changed = true;
                    }

                    if (obj.currentCount < obj.requiredCount)
                    {
                        allDone = false;
                    }
                }

                if (!changed)
                {
                    continue;
                }

                QuestUpdated?.Invoke(quest);
                if (allDone)
                {
                    quest.status = QuestStatus.Completed;
                    QuestCompleted?.Invoke(quest);
                }
            }
        }

        public QuestStatus GetStatus(string questId)
        {
            return questsById.TryGetValue(questId, out QuestStateDto state) ? state.status : QuestStatus.NotStarted;
        }

        public string CaptureJson()
        {
            var dto = new QuestTrackerSaveDto();
            foreach (QuestStateDto state in questsById.Values)
            {
                dto.quests.Add(state);
            }
            return JsonUtility.ToJson(dto);
        }

        public void RestoreJson(string json)
        {
            questsById.Clear();
            if (string.IsNullOrWhiteSpace(json))
            {
                return;
            }

            QuestTrackerSaveDto dto = JsonUtility.FromJson<QuestTrackerSaveDto>(json);
            if (dto?.quests == null)
            {
                return;
            }

            foreach (QuestStateDto q in dto.quests)
            {
                if (!string.IsNullOrEmpty(q.questId))
                {
                    questsById[q.questId] = q;
                }
            }
        }
    }
}
```
