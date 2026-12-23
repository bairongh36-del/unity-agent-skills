# Plantillas MCP para Unity + Blender + Tripo + Meshy

Estas plantillas te permiten conectar tu agente de IA (Antigravity, Claude Code, Cursor, Codex CLI, Windsurf) directamente con **Blender**, generadores **3D por IA (Tripo / Meshy)** y **Unity**.

> **Seguridad primero**:
> - **Nunca** guardes API keys reales dentro de Git ni en archivos del proyecto. Usa variables de entorno (`TRIPO_API_KEY`, `MESHY_API_KEY`) o la configuración global local de tu cliente MCP.
> - Los servidores MCP con ejecución de código Python (`blender-mcp`) corren scripts con permisos de tu usuario: **guarda siempre una copia `.blend`** antes de ejecutar operaciones destructivas.

## Archivos incluidos

- [`blender-mcp.json`](blender-mcp.json) — **MCP for Blender** (`uvx blender-mcp`, proyecto `ahujasid/mcp-for-blender`): controla Blender vía `bpy`, toma capturas del viewport, importa assets CC0 (Poly Haven / Sketchfab / Poly Pizza) e integra generación 3D (Tripo, Meshy, Hunyuan3D, Rodin).
- [`tripo-meshy-mcp.json`](tripo-meshy-mcp.json) — Configuración dedicada para **Tripo MCP** (`uvx tripo-mcp`) y **Meshy Remote MCP** (placeholders `${TRIPO_API_KEY}` / `${MESHY_API_KEY}`).
- [`unity-mcp.json`](unity-mcp.json) — Plantilla combinada de ejemplo con **Blender MCP** + referencia configurable de **Unity MCP**.

## Requisitos rápidos

- **Python `uv` (`uvx`)**: necesario para ejecutar `uvx blender-mcp` o `uvx tripo-mcp`.
- **Blender 4.2 LTS o superior**: requerido para la extensión oficial **MPFB 2** (`Edit → Preferences → Get Extensions → MPFB`) y compatibilidad moderna con `blender-mcp`.
- Verifica tu entorno en un segundo con:
  ```bash
  npx --allow-git=all github:bairongh36-del/unity-agent-skills doctor --target /ruta/a/tu-proyecto-unity
  ```

## Dónde pegar la configuración MCP

| Cliente | Ubicación habitual |
| --- | --- |
| **Claude Code / Claude Desktop** | `.mcp.json` (proyecto) o `claude_desktop_config.json` |
| **Cursor** | `.cursor/mcp.json` |
| **Windsurf** | `~/.codeium/windsurf/mcp_config.json` |
| **Antigravity / Gemini CLI** | Configuración de MCP Servers en la app o `~/.gemini/settings.json` |

Combina el bloque `"mcpServers"` de la plantilla que necesites con tu configuración actual sin borrar otros servidores existentes.
