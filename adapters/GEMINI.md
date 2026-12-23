# GEMINI.md — Proyecto Unity

Lee y sigue [AGENTS.md](./AGENTS.md) para las reglas permanentes de Unity 6 / LTS y la tabla de enrutamiento de tareas.

- Las habilidades están instaladas en `.gemini/skills/` (Gemini CLI) y/o `.agents/skills/` (Antigravity).
- Activa siempre la skill relevante antes de generar código C#, HLSL, UXML/USS o scripts de Editor.
- Nunca edites `.unity` ni `.prefab` YAML manualmente: crea scripts bajo `Assets/_Project/Scripts/Editor/` con `[MenuItem]`.
