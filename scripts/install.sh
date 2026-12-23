#!/usr/bin/env bash
set -euo pipefail

# Universal installer for unity-agent-skills (Linux / macOS / WSL / Git Bash).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILLS_SRC="$REPO_ROOT/skills"
ADAPTERS_SRC="$REPO_ROOT/adapters"
MCP_SRC="$REPO_ROOT/mcp-templates"

TARGET="."
AGENT_ARG="all"
SKILLS_ARG="all"
WITH_MCP_TEMPLATES=0
GLOBAL_MODE=0
USE_SYMLINK=0
NO_ADAPTERS=0
FORCE=0
DRY_RUN=0
LIST_ONLY=0

ALL_AGENTS=("universal" "antigravity" "claude" "cursor" "codex" "gemini" "copilot" "windsurf" "cline" "roo" "opencode")

usage() {
  cat <<'EOF'
Uso: ./scripts/install.sh [opciones]

Opciones:
  --target <ruta>       Directorio raíz del proyecto Unity (default: .)
  --agent <lista>       all (default) o lista separada por comas:
                        universal, antigravity, claude, cursor, codex,
                        gemini, copilot, windsurf, cline, roo, opencode
  --skills <lista>      all (default) o nombres de skills separados por comas
  --with-mcp-templates  Copia mcp-templates/ a <target>/.agents/mcp-templates/
  --global              Instala en rutas globales de usuario (~/.<agente>/skills)
  --symlink             Crea enlaces simbólicos en lugar de copiar archivos
  --no-adapters         Instala solo las carpetas skills/, sin AGENTS.md/reglas
  --force               Sobrescribe adaptadores existentes (crea backup .bak)
  --dry-run             Muestra qué se instalaría sin escribir cambios
  --list                Lista las skills disponibles y termina
  --help                Muestra esta ayuda

Ejemplos:
  ./scripts/install.sh --target /ruta/a/mi-juego --agent all --with-mcp-templates
  ./scripts/install.sh --target /ruta/a/mi-juego --agent claude,cursor
  ./scripts/install.sh --global --agent universal,claude,codex
  ./scripts/install.sh --target . --skills unity-game-director,unity-player-controller
EOF
}

list_skills() {
  echo "Skills disponibles en unity-agent-skills:"
  for d in "$SKILLS_SRC"/*; do
    [[ -d "$d" && -f "$d/SKILL.md" ]] || continue
    echo "  - $(basename "$d")"
  done
}

# Parse CLI flags
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      [[ $# -ge 2 ]] || { echo "Error: --target requiere una ruta." >&2; exit 1; }
      TARGET="$2"; shift 2 ;;
    --agent)
      [[ $# -ge 2 ]] || { echo "Error: --agent requiere un valor." >&2; exit 1; }
      AGENT_ARG="$2"; shift 2 ;;
    --skills)
      [[ $# -ge 2 ]] || { echo "Error: --skills requiere un valor." >&2; exit 1; }
      SKILLS_ARG="$2"; shift 2 ;;
    --with-mcp-templates) WITH_MCP_TEMPLATES=1; shift ;;
    --global) GLOBAL_MODE=1; shift ;;
    --symlink) USE_SYMLINK=1; shift ;;
    --no-adapters) NO_ADAPTERS=1; shift ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --list) LIST_ONLY=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Error: opción desconocida '$1'." >&2; usage >&2; exit 1 ;;
  esac
done

if [[ "$LIST_ONLY" -eq 1 ]]; then
  list_skills
  exit 0
fi

if [[ "$GLOBAL_MODE" -eq 1 ]]; then
  BASE_DIR="$HOME"
else
  if [[ ! -d "$TARGET" ]]; then
    echo "Error: el directorio destino no existe: $TARGET" >&2
    exit 1
  fi
  BASE_DIR="$(cd "$TARGET" && pwd)"
fi

# Collect available skills
AVAILABLE_SKILLS=()
for d in "$SKILLS_SRC"/*; do
  [[ -d "$d" && -f "$d/SKILL.md" ]] || continue
  AVAILABLE_SKILLS+=("$(basename "$d")")
done

skill_exists() {
  local needle="$1"
  for s in "${AVAILABLE_SKILLS[@]}"; do
    [[ "$s" == "$needle" ]] && return 0
  done
  return 1
}

# Resolve selected skills
SELECTED_SKILLS=()
if [[ "$SKILLS_ARG" == "all" ]]; then
  SELECTED_SKILLS=("${AVAILABLE_SKILLS[@]}")
else
  IFS=',' read -ra RAW_SKILLS <<< "$SKILLS_ARG"
  for raw in "${RAW_SKILLS[@]}"; do
    s="$(echo "$raw" | xargs)"
    [[ -n "$s" ]] || continue
    if ! skill_exists "$s"; then
      echo "Error: skill desconocida '$s'. Usa --list para ver las disponibles." >&2
      exit 1
    fi
    SELECTED_SKILLS+=("$s")
  done
fi

if [[ "${#SELECTED_SKILLS[@]}" -eq 0 ]]; then
  echo "Error: no hay skills seleccionadas." >&2
  exit 1
fi

is_valid_agent() {
  local needle="$1"
  for a in "${ALL_AGENTS[@]}"; do
    [[ "$a" == "$needle" ]] && return 0
  done
  return 1
}

# Resolve selected agents
SELECTED_AGENTS=()
if [[ "$AGENT_ARG" == "all" ]]; then
  SELECTED_AGENTS=("${ALL_AGENTS[@]}")
else
  IFS=',' read -ra RAW_AGENTS <<< "$AGENT_ARG"
  for raw in "${RAW_AGENTS[@]}"; do
    a="$(echo "$raw" | xargs | tr '[:upper:]' '[:lower:]')"
    [[ -n "$a" ]] || continue
    if ! is_valid_agent "$a"; then
      echo "Error: agente desconocido '$a'." >&2
      usage >&2
      exit 1
    fi
    SELECTED_AGENTS+=("$a")
  done
fi

if [[ "${#SELECTED_AGENTS[@]}" -eq 0 ]]; then
  echo "Error: no hay agentes seleccionados." >&2
  exit 1
fi

# Deduplicate target skill directories and adapter files
SKILL_DESTS=()
ADAPTER_PAIRS=() # format: "src_name::rel_dest_path"

add_skill_dest() {
  local item="$1"
  local existing
  for existing in "${SKILL_DESTS[@]+"${SKILL_DESTS[@]}"}"; do
    if [[ "$existing" == "$item" ]]; then
      return 0
    fi
  done
  SKILL_DESTS+=("$item")
}

add_adapter_pair() {
  local item="$1"
  local existing
  for existing in "${ADAPTER_PAIRS[@]+"${ADAPTER_PAIRS[@]}"}"; do
    if [[ "$existing" == "$item" ]]; then
      return 0
    fi
  done
  ADAPTER_PAIRS+=("$item")
}

for agent in "${SELECTED_AGENTS[@]}"; do
  case "$agent" in
    universal|antigravity|opencode)
      add_skill_dest ".agents/skills"
      add_adapter_pair "AGENTS.md::AGENTS.md"
      ;;
    claude)
      add_skill_dest ".claude/skills"
      add_adapter_pair "CLAUDE.md::CLAUDE.md"
      ;;
    cursor)
      add_skill_dest ".cursor/skills"
      add_adapter_pair "cursor-unity.mdc::.cursor/rules/unity-skills.mdc"
      ;;
    codex)
      add_skill_dest ".codex/skills"
      add_adapter_pair "AGENTS.md::AGENTS.md"
      ;;
    gemini)
      add_skill_dest ".gemini/skills"
      add_adapter_pair "GEMINI.md::GEMINI.md"
      ;;
    copilot)
      add_skill_dest ".github/skills"
      add_adapter_pair "copilot-instructions.md::.github/copilot-instructions.md"
      ;;
    windsurf)
      add_skill_dest ".windsurf/skills"
      add_adapter_pair "windsurf-unity.md::.windsurf/rules/unity-skills.md"
      ;;
    cline|roo)
      add_skill_dest ".roo/skills"
      add_adapter_pair "cline-unity.md::.clinerules/unity-skills.md"
      ;;
  esac
done

echo "=================================================="
echo " unity-agent-skills installer"
echo "=================================================="
echo " Destino : $BASE_DIR $([[ $GLOBAL_MODE -eq 1 ]] && echo '(global)' || echo '(proyecto)')"
echo " Agentes : ${SELECTED_AGENTS[*]}"
echo " Skills  : ${#SELECTED_SKILLS[@]} seleccionada(s)"
echo " Modo    : $([[ $USE_SYMLINK -eq 1 ]] && echo 'symlink' || echo 'copia')"
echo " Dry-run : $([[ $DRY_RUN -eq 1 ]] && echo 'sí' || echo 'no')"
echo "--------------------------------------------------"

INSTALLED_DIRS=0
INSTALLED_ADAPTERS=0
SKIPPED_ADAPTERS=0

install_skill() {
  local skill_name="$1"
  local rel_dest="$2"
  local src="$SKILLS_SRC/$skill_name"
  local dst_parent="$BASE_DIR/$rel_dest"
  local dst="$dst_parent/$skill_name"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] $rel_dest/$skill_name <- $src"
    return 0
  fi

  mkdir -p "$dst_parent"
  rm -rf "$dst"
  if [[ "$USE_SYMLINK" -eq 1 ]]; then
    ln -s "$src" "$dst"
  else
    cp -R "$src" "$dst"
  fi
}

for rel_dest in "${SKILL_DESTS[@]}"; do
  echo "Instalando ${#SELECTED_SKILLS[@]} skill(s) en $rel_dest/ ..."
  for skill_name in "${SELECTED_SKILLS[@]}"; do
    install_skill "$skill_name" "$rel_dest"
  done
  INSTALLED_DIRS=$((INSTALLED_DIRS + 1))
done

if [[ "$NO_ADAPTERS" -eq 0 && "$GLOBAL_MODE" -eq 0 ]]; then
  echo "Instalando archivos adaptadores de reglas..."
  for pair in "${ADAPTER_PAIRS[@]}"; do
    src_name="${pair%%::*}"
    rel_dst="${pair#*::}"
    src_file="$ADAPTERS_SRC/$src_name"
    dst_file="$BASE_DIR/$rel_dst"

    if [[ ! -f "$src_file" ]]; then
      echo "  [WARN] Adaptador faltante: $src_file" >&2
      continue
    fi

    if [[ -f "$dst_file" ]]; then
      if cmp -s "$src_file" "$dst_file"; then
        echo "  [OK] $rel_dst ya está actualizado."
        continue
      fi

      if [[ "$FORCE" -eq 0 ]]; then
        echo "  [SKIP] $rel_dst ya existe y difiere. Usa --force para reemplazar (crea .bak)."
        SKIPPED_ADAPTERS=$((SKIPPED_ADAPTERS + 1))
        continue
      fi

      if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Respaldaría $rel_dst -> $rel_dst.bak y sobrescribiría."
        continue
      fi

      cp "$dst_file" "$dst_file.bak"
      cp "$src_file" "$dst_file"
      echo "  [UPDATED] $rel_dst (respaldo guardado en $rel_dst.bak)"
      INSTALLED_ADAPTERS=$((INSTALLED_ADAPTERS + 1))
    else
      if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Crearía $rel_dst"
        continue
      fi

      mkdir -p "$(dirname "$dst_file")"
      cp "$src_file" "$dst_file"
      echo "  [CREATED] $rel_dst"
      INSTALLED_ADAPTERS=$((INSTALLED_ADAPTERS + 1))
    fi
  done
fi

if [[ "$WITH_MCP_TEMPLATES" -eq 1 ]]; then
  echo "Instalando plantillas MCP en .agents/mcp-templates/ ..."
  if [[ ! -d "$MCP_SRC" ]]; then
    echo "  [WARN] Carpeta mcp-templates/ no encontrada en $MCP_SRC" >&2
  else
    for src_file in "$MCP_SRC"/*; do
      [[ -f "$src_file" ]] || continue
      fname="$(basename "$src_file")"
      rel_dst=".agents/mcp-templates/$fname"
      dst_file="$BASE_DIR/$rel_dst"
      if [[ -f "$dst_file" ]]; then
        if cmp -s "$src_file" "$dst_file"; then
          echo "  [OK] $rel_dst ya está actualizado."
          continue
        fi
        if [[ "$FORCE" -eq 0 ]]; then
          echo "  [SKIP] $rel_dst ya existe y difiere. Usa --force para reemplazar (crea .bak)."
          SKIPPED_ADAPTERS=$((SKIPPED_ADAPTERS + 1))
          continue
        fi
        if [[ "$DRY_RUN" -eq 1 ]]; then
          echo "  [DRY-RUN] Respaldaría $rel_dst -> $rel_dst.bak y sobrescribiría."
          continue
        fi
        cp "$dst_file" "$dst_file.bak"
        cp "$src_file" "$dst_file"
        echo "  [UPDATED] $rel_dst (respaldo guardado en $rel_dst.bak)"
        INSTALLED_ADAPTERS=$((INSTALLED_ADAPTERS + 1))
      else
        if [[ "$DRY_RUN" -eq 1 ]]; then
          echo "  [DRY-RUN] Crearía $rel_dst"
          continue
        fi
        mkdir -p "$(dirname "$dst_file")"
        cp "$src_file" "$dst_file"
        echo "  [CREATED] $rel_dst"
        INSTALLED_ADAPTERS=$((INSTALLED_ADAPTERS + 1))
      fi
    done
  fi
fi

echo "--------------------------------------------------"
echo "Listo: $INSTALLED_DIRS ruta(s) de skills procesadas, $INSTALLED_ADAPTERS archivo(s) de config/MCP escritos, $SKIPPED_ADAPTERS omitido(s)."
echo "Siguiente paso: abre tu proyecto en tu agente de IA y escribe un prompt simple (ver PROMPTS.md)."
