#!/usr/bin/env python3
"""Export unity-agent-skills into a single Markdown prompt pack for web AI chats.

Ideal for ChatGPT, Claude.ai, Gemini Web, Perplexity, or any agent without
direct filesystem access to SKILL.md folders. Uses Python 3 stdlib only.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import List

REPO_ROOT = Path(__file__).resolve().parent.parent
CATALOG_PATH = REPO_ROOT / "CATALOG.json"
ADAPTER_AGENTS_PATH = REPO_ROOT / "adapters" / "AGENTS.md"


def load_catalog() -> dict:
    return json.loads(CATALOG_PATH.read_text(encoding="utf-8"))


def select_skills(catalog: dict, export_all: bool, categories: List[str], names: List[str]) -> List[dict]:
    skills = catalog.get("skills", [])
    if export_all:
        return skills

    selected: List[dict] = []
    seen = set()

    if categories:
        cat_set = {c.strip() for c in categories if c.strip()}
        for s in skills:
            if s.get("category") in cat_set and s["name"] not in seen:
                selected.append(s)
                seen.add(s["name"])

    if names:
        by_name = {s["name"]: s for s in skills}
        for raw in names:
            key = raw.strip()
            if not key:
                continue
            if key not in by_name:
                raise SystemExit(f"Error: skill desconocida '{key}'.")
            if key not in seen:
                selected.append(by_name[key])
                seen.add(key)

    return selected


def build_pack(selected: List[dict], include_references: bool) -> str:
    parts: List[str] = [
        "# Unity Agent Skills — Prompt Pack Universal",
        "",
        "> Pega este documento (o súbelo como archivo de contexto / Project Knowledge) en ChatGPT, "
        "Claude.ai, Gemini Web o cualquier otro agente de IA sin acceso local a carpetas de skills.",
        "",
    ]

    if ADAPTER_AGENTS_PATH.is_file():
        parts.append("## Reglas Base de Unity (`AGENTS.md`)")
        parts.append("")
        parts.append(ADAPTER_AGENTS_PATH.read_text(encoding="utf-8").strip())
        parts.append("")

    parts.append("## Habilidades Incluidas")
    parts.append("")
    for s in selected:
        parts.append(f"- `{s['name']}` ({s['category']}): {s['summary']}")
    parts.append("")

    for s in selected:
        skill_path = REPO_ROOT / s["path"]
        parts.append("---")
        parts.append("")
        parts.append(f"## Skill: `{s['name']}`")
        parts.append("")
        parts.append(skill_path.read_text(encoding="utf-8").strip())
        parts.append("")

        if include_references:
            for ref in s.get("references", []):
                ref_path = REPO_ROOT / ref
                if ref_path.is_file():
                    parts.append(f"### Referencia de `{s['name']}`: `{Path(ref).name}`")
                    parts.append("")
                    parts.append(ref_path.read_text(encoding="utf-8").strip())
                    parts.append("")

    return "\n".join(parts).rstrip() + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Exporta unity-agent-skills a un archivo Markdown listo para agentes web."
    )
    parser.add_argument("--all", action="store_true", help="Exporta las 14 skills.")
    parser.add_argument(
        "--category",
        default="",
        help="Categoría(s) separadas por comas (foundation,gameplay,systems,visuals-audio,quality-release).",
    )
    parser.add_argument(
        "--skills",
        default="",
        help="Nombre(s) de skills separados por comas.",
    )
    parser.add_argument(
        "--include-references",
        action="store_true",
        help="Incluye también los archivos references/*.md con plantillas C#/HLSL/UXML.",
    )
    parser.add_argument(
        "--output",
        default="prompt-pack.md",
        help="Ruta del archivo Markdown de salida (default: prompt-pack.md).",
    )

    args = parser.parse_args()
    categories = [c for c in args.category.split(",") if c.strip()]
    names = [n for n in args.skills.split(",") if n.strip()]

    if not args.all and not categories and not names:
        parser.error("Debes especificar --all, --category o --skills.")

    catalog = load_catalog()
    selected = select_skills(catalog, args.all, categories, names)
    if not selected:
        print("Error: la selección no coincide con ninguna skill.", file=sys.stderr)
        return 1

    output_path = Path(args.output)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    content = build_pack(selected, include_references=args.include_references)
    output_path.write_text(content, encoding="utf-8")

    print(
        f"OK: exportadas {len(selected)} skill(s) "
        f"(references={'sí' if args.include_references else 'no'}) -> {output_path} "
        f"({len(content.splitlines())} líneas, {len(content.encode('utf-8'))} bytes)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
