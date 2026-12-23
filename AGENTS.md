# AGENTS.md — `unity-agent-skills`

Este repositorio contiene **habilidades reutilizables de desarrollo de videojuegos en Unity** bajo el estándar abierto [`agentskills.io`](https://agentskills.io/specification), diseñadas para funcionar en cualquier agente de IA con prompts simples en español o inglés.

## Estructura del repositorio

- `skills/<skill-name>/SKILL.md` — Habilidad principal (frontmatter YAML + flujo paso a paso, máximo 500 líneas).
- `skills/<skill-name>/references/*.md` — Plantillas C#, Python `bpy`, HLSL, UXML/USS, JSON y checklists bajo demanda.
- `adapters/` — Archivos de reglas/enrutamiento listos para instalarse en proyectos Unity (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, Copilot, Cursor, Windsurf, Cline/Roo).
- `mcp-templates/` — Plantillas JSON seguras (sin API keys) para **Blender MCP**, **Tripo MCP**, **Meshy Remote MCP** y **Unity MCP**.
- `package.json` y `bin/cli.mjs` — CLI Node.js `v2.1.0` sin dependencias (`install`, `list`, `doctor`, `export`) para `npx`.
- `scripts/install.sh` y `scripts/install.ps1` — Instaladores multi-agente offline (Linux/macOS/Windows).
- `scripts/validate_skills.py` — Validador automático de `agentskills.io`, enlaces, `CATALOG.json`, adaptadores, `mcp-templates/`, `GENRES.md` y `package.json`.
- `scripts/export_prompt_pack.py` — Exportador a un único Markdown para agentes web sin acceso local a archivos.
- `CATALOG.json` — Índice estructurado de las 7 categorías y 30 habilidades (`v2.1.0`).
- `GENRES.md` — Mapa maestro de 45+ géneros y subgéneros de videojuegos hacia sus skills `unity-genre-*`.
- `PROMPTS.md` — Recetario de prompts cortos listos para copiar y pegar.

## Convenciones obligatorias al editar este repositorio

1. **Estándar `agentskills.io`**:
   - Cada carpeta en `skills/` debe usar `kebab-case` (`^[a-z0-9]+(-[a-z0-9]+)*$`) y coincidir exactamente con el campo `name` del frontmatter.
   - `description` debe tener entre 1 y 1024 caracteres, describir qué hace y cuándo usarla, e incluir palabras clave bilingües (español + inglés).
   - `metadata` debe contener solo pares clave-valor tipo `string`.
   - Mantener cada `SKILL.md` conciso (idealmente 110–200 líneas, nunca > 500 líneas) y mover código extenso a `references/`.
   - Todos los archivos en `references/` deben estar enlazados desde su `SKILL.md` con rutas relativas a un nivel de profundidad.
2. **Idioma**:
   - Prosa, títulos, flujos y guías en **español claro**.
   - Código C#, HLSL, APIs de Unity, nombres de carpetas/skills y namespaces en **inglés estándar de ingeniería**.
3. **Versión objetivo de Unity**:
   - **Unity 6 (`6000.x`)** como referencia principal, con notas explícitas de compatibilidad para **Unity 2022.3 LTS** cuando una API difiera (ej. `linearVelocity` vs `velocity`, Cinemachine 3 vs 2, Render Graph).
4. **Sincronización**:
   - Si agregas, renombras o modificas una skill, actualiza `CATALOG.json`, `README.md` y los adaptadores afectados.

## Verificación oficial

Ejecuta siempre antes de terminar cambios en este repositorio:

```bash
python3 scripts/validate_skills.py
node --check bin/cli.mjs
bash -n scripts/install.sh
```
