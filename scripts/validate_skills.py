#!/usr/bin/env python3
"""Validate unity-agent-skills against the agentskills.io specification.

Uses only the Python 3 standard library.
Checks:
  - SKILL.md frontmatter (name, description, metadata string map)
  - Directory name matches `name` and follows kebab-case rules
  - SKILL.md line count <= 500
  - Relative markdown links resolve within 1 level and reference files are not orphaned
  - CATALOG.json stays in sync with skills/
  - .agents/skills.json and adapters/ exist and are valid
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Tuple

REPO_ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = REPO_ROOT / "skills"
CATALOG_PATH = REPO_ROOT / "CATALOG.json"
SKILLS_JSON_PATH = REPO_ROOT / ".agents" / "skills.json"
ADAPTERS_DIR = REPO_ROOT / "adapters"

NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
MD_LINK_RE = re.compile(r"\[[^\]]+\]\(([^)]+)\)")
FENCE_RE = re.compile(r"```.*?```", re.DOTALL)

EXPECTED_ADAPTERS = [
    "AGENTS.md",
    "CLAUDE.md",
    "GEMINI.md",
    "copilot-instructions.md",
    "cursor-unity.mdc",
    "windsurf-unity.md",
    "cline-unity.md",
]


def strip_quotes(value: str) -> str:
    value = value.strip()
    if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
        return value[1:-1]
    return value


def parse_frontmatter(text: str) -> Tuple[Dict[str, object], str, List[str]]:
    """Parse a clean subset of YAML frontmatter without third-party packages."""
    errors: List[str] = []
    if not text.startswith("---\n") and not text.startswith("---\r\n"):
        return {}, text, ["Missing opening YAML frontmatter delimiter '---'"]

    lines = text.splitlines()
    end_idx = None
    for idx in range(1, len(lines)):
        if lines[idx].strip() == "---":
            end_idx = idx
            break

    if end_idx is None:
        return {}, text, ["Missing closing YAML frontmatter delimiter '---'"]

    fm_lines = lines[1:end_idx]
    body = "\n".join(lines[end_idx + 1 :])

    data: Dict[str, object] = {}
    i = 0
    while i < len(fm_lines):
        raw = fm_lines[i]
        if not raw.strip() or raw.lstrip().startswith("#"):
            i += 1
            continue

        if raw.startswith((" ", "\t")):
            errors.append(f"Unexpected indentation in frontmatter line {i + 2}: {raw!r}")
            i += 1
            continue

        if ":" not in raw:
            errors.append(f"Invalid YAML line {i + 2}: {raw!r}")
            i += 1
            continue

        key, rest = raw.split(":", 1)
        key = key.strip()
        rest = rest.strip()

        if rest in (">-", ">", "|-", "|"):
            fold = rest.startswith(">")
            block_lines: List[str] = []
            i += 1
            while i < len(fm_lines) and (fm_lines[i].startswith((" ", "\t")) or not fm_lines[i].strip()):
                if not fm_lines[i].strip():
                    block_lines.append("")
                else:
                    block_lines.append(fm_lines[i].strip())
                i += 1
            if fold:
                text_val = " ".join(part for part in block_lines if part).strip()
            else:
                text_val = "\n".join(block_lines).strip()
            data[key] = text_val
            continue

        if rest == "":
            nested: Dict[str, object] = {}
            i += 1
            while i < len(fm_lines) and (fm_lines[i].startswith((" ", "\t")) or not fm_lines[i].strip()):
                sub = fm_lines[i].strip()
                i += 1
                if not sub or sub.startswith("#"):
                    continue
                if ":" not in sub:
                    errors.append(f"Invalid nested YAML entry in '{key}': {sub!r}")
                    continue
                sub_key, sub_val = sub.split(":", 1)
                nested[sub_key.strip()] = strip_quotes(sub_val)
            data[key] = nested
            continue

        data[key] = strip_quotes(rest)
        i += 1

    return data, body, errors


def validate_skill_dir(skill_dir: Path) -> Tuple[List[str], List[str]]:
    errors: List[str] = []
    warnings: List[str] = []
    slug = skill_dir.name
    skill_md = skill_dir / "SKILL.md"

    if not skill_md.is_file():
        return [f"[{slug}] Missing required SKILL.md"], warnings

    content = skill_md.read_text(encoding="utf-8")
    total_lines = len(content.splitlines())
    if total_lines > 500:
        errors.append(f"[{slug}] SKILL.md has {total_lines} lines (max 500 per agentskills.io)")

    fm, body, fm_errors = parse_frontmatter(content)
    for err in fm_errors:
        errors.append(f"[{slug}] {err}")

    name = fm.get("name")
    if not isinstance(name, str) or not name:
        errors.append(f"[{slug}] Frontmatter missing non-empty 'name'")
    else:
        if len(name) > 64:
            errors.append(f"[{slug}] 'name' exceeds 64 chars ({len(name)})")
        if not NAME_RE.match(name):
            errors.append(f"[{slug}] 'name' must match kebab-case ^[a-z0-9]+(-[a-z0-9]+)*$ (got {name!r})")
        if name != slug:
            errors.append(f"[{slug}] 'name' ({name!r}) does not match directory name ({slug!r})")

    description = fm.get("description")
    if not isinstance(description, str) or not description.strip():
        errors.append(f"[{slug}] Frontmatter missing non-empty 'description'")
    elif len(description) > 1024:
        errors.append(f"[{slug}] 'description' exceeds 1024 chars ({len(description)})")

    if "compatibility" in fm:
        comp = fm["compatibility"]
        if not isinstance(comp, str) or len(comp) > 500:
            errors.append(f"[{slug}] 'compatibility' must be a string <= 500 chars")

    if "metadata" in fm:
        meta = fm["metadata"]
        if not isinstance(meta, dict):
            errors.append(f"[{slug}] 'metadata' must be a key-value mapping")
        else:
            for mk, mv in meta.items():
                if not isinstance(mk, str) or not isinstance(mv, str):
                    errors.append(f"[{slug}] metadata[{mk!r}] must have string key and string value")

    # Check relative links (strip fenced code blocks first to avoid false positives).
    body_no_code = FENCE_RE.sub("", body)
    linked_files: set[Path] = set()
    for match in MD_LINK_RE.finditer(body_no_code):
        raw_target = match.group(1).strip()
        if raw_target.startswith(("http://", "https://", "mailto:", "#")):
            continue
        clean_target = raw_target.split("#", 1)[0].split("?", 1)[0]
        if not clean_target:
            continue

        resolved = (skill_dir / clean_target).resolve()
        try:
            rel = resolved.relative_to(skill_dir.resolve())
        except ValueError:
            errors.append(f"[{slug}] Link escapes skill directory: {raw_target}")
            continue

        if not resolved.exists():
            errors.append(f"[{slug}] Broken relative link: {raw_target}")
            continue

        # Spec recommendation: keep file references one level deep (e.g., references/file.md).
        if len(rel.parts) > 2:
            warnings.append(f"[{slug}] Deeply nested reference ({raw_target}); prefer 1 level deep")

        linked_files.add(resolved)

    # Check that all files inside references/ are referenced from SKILL.md.
    refs_dir = skill_dir / "references"
    if refs_dir.is_dir():
        for ref_file in sorted(refs_dir.rglob("*")):
            if ref_file.is_file() and ref_file.resolve() not in linked_files:
                errors.append(
                    f"[{slug}] Orphan reference file not linked in SKILL.md: "
                    f"{ref_file.relative_to(skill_dir).as_posix()}"
                )

    return errors, warnings


def validate_catalog(actual_skill_names: List[str]) -> List[str]:
    errors: List[str] = []
    if not CATALOG_PATH.is_file():
        return ["Missing CATALOG.json"]

    try:
        catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        return [f"CATALOG.json is invalid JSON: {exc}"]

    if catalog.get("standard") != "agentskills.io":
        errors.append("CATALOG.json 'standard' must be 'agentskills.io'")

    entries = catalog.get("skills")
    if not isinstance(entries, list):
        return errors + ["CATALOG.json missing 'skills' array"]

    cat_names: List[str] = []
    cat_ids = {c.get("id") for c in catalog.get("categories", []) if isinstance(c, dict)}

    for entry in entries:
        if not isinstance(entry, dict):
            errors.append("CATALOG.json contains non-object skill entry")
            continue
        name = entry.get("name")
        if not isinstance(name, str) or not name:
            errors.append("CATALOG.json skill entry missing 'name'")
            continue
        cat_names.append(name)

        if entry.get("category") not in cat_ids:
            errors.append(f"CATALOG.json skill '{name}' references unknown category '{entry.get('category')}'")

        path_val = entry.get("path", "")
        if not (REPO_ROOT / path_val).is_file():
            errors.append(f"CATALOG.json skill '{name}' path not found: {path_val}")

        for ref in entry.get("references", []):
            if not (REPO_ROOT / ref).is_file():
                errors.append(f"CATALOG.json skill '{name}' reference not found: {ref}")

    if len(cat_names) != len(set(cat_names)):
        errors.append("CATALOG.json contains duplicate skill names")

    missing_in_catalog = sorted(set(actual_skill_names) - set(cat_names))
    extra_in_catalog = sorted(set(cat_names) - set(actual_skill_names))
    if missing_in_catalog:
        errors.append(f"Skills missing from CATALOG.json: {', '.join(missing_in_catalog)}")
    if extra_in_catalog:
        errors.append(f"CATALOG.json lists unknown skills: {', '.join(extra_in_catalog)}")

    return errors


def validate_configs_and_adapters() -> List[str]:
    errors: List[str] = []

    if not SKILLS_JSON_PATH.is_file():
        errors.append("Missing .agents/skills.json")
    else:
        try:
            cfg = json.loads(SKILLS_JSON_PATH.read_text(encoding="utf-8"))
            entries = cfg.get("entries", [])
            if not any(isinstance(e, dict) and e.get("path") == "skills" for e in entries):
                errors.append(".agents/skills.json must register {\"path\": \"skills\"}")
        except json.JSONDecodeError as exc:
            errors.append(f".agents/skills.json invalid JSON: {exc}")

    if not ADAPTERS_DIR.is_dir():
        errors.append("Missing adapters/ directory")
    else:
        for fname in EXPECTED_ADAPTERS:
            fpath = ADAPTERS_DIR / fname
            if not fpath.is_file() or fpath.stat().st_size == 0:
                errors.append(f"Missing or empty adapter file: adapters/{fname}")

    return errors


def validate_package_json() -> List[str]:
    errors: List[str] = []
    pkg_path = REPO_ROOT / "package.json"
    if not pkg_path.is_file():
        return ["Missing package.json (required for npx installation)"]

    try:
        pkg = json.loads(pkg_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        return [f"package.json invalid JSON: {exc}"]

    bins = pkg.get("bin")
    if not isinstance(bins, dict) or "unity-agent-skills" not in bins:
        errors.append("package.json must define bin['unity-agent-skills']")
    else:
        cli_rel = bins["unity-agent-skills"]
        cli_path = (REPO_ROOT / cli_rel).resolve()
        if not cli_path.is_file():
            errors.append(f"package.json bin target not found: {cli_rel}")
        else:
            first_line = cli_path.read_text(encoding="utf-8").splitlines()[0] if cli_path.stat().st_size > 0 else ""
            if first_line.strip() != "#!/usr/bin/env node":
                errors.append(f"{cli_rel} must start with '#!/usr/bin/env node' (got {first_line!r})")

    files = pkg.get("files")
    if not isinstance(files, list) or not files:
        errors.append("package.json must define a non-empty 'files' array")
    else:
        for entry in files:
            if not isinstance(entry, str) or not (REPO_ROOT / entry).exists():
                errors.append(f"package.json 'files' entry not found: {entry}")

    return errors


def validate_mcp_templates() -> List[str]:
    errors: List[str] = []
    mcp_dir = REPO_ROOT / "mcp-templates"
    if not mcp_dir.is_dir():
        return ["Missing mcp-templates/ directory"]

    expected = ["README.md", "blender-mcp.json", "tripo-meshy-mcp.json", "unity-mcp.json"]
    for fname in expected:
        fpath = mcp_dir / fname
        if not fpath.is_file() or fpath.stat().st_size == 0:
            errors.append(f"Missing or empty MCP template file: mcp-templates/{fname}")
            continue
        if fname.endswith(".json"):
            raw = fpath.read_text(encoding="utf-8")
            try:
                data = json.loads(raw)
            except json.JSONDecodeError as exc:
                errors.append(f"mcp-templates/{fname} invalid JSON: {exc}")
                continue
            if not isinstance(data.get("mcpServers"), dict) or not data["mcpServers"]:
                errors.append(f"mcp-templates/{fname} must define non-empty 'mcpServers' object")
            # Basic secret hygiene check: reject obvious real keys inside templates.
            if re.search(r"(sk-[A-Za-z0-9]{20,}|msy_[A-Za-z0-9]{16,}|tsk_[A-Za-z0-9]{16,})", raw):
                errors.append(f"mcp-templates/{fname} appears to contain a hardcoded API key")

    return errors


def validate_version_sync() -> List[str]:
    errors: List[str] = []
    pkg_path = REPO_ROOT / "package.json"
    if not pkg_path.is_file() or not CATALOG_PATH.is_file():
        return errors
    try:
        pkg_ver = json.loads(pkg_path.read_text(encoding="utf-8")).get("version")
        cat_ver = json.loads(CATALOG_PATH.read_text(encoding="utf-8")).get("version")
        if pkg_ver != cat_ver:
            errors.append(f"Version mismatch: package.json={pkg_ver!r} vs CATALOG.json={cat_ver!r}")
    except json.JSONDecodeError:
        pass
    return errors


def main() -> int:
    if not SKILLS_DIR.is_dir():
        print("ERROR: skills/ directory not found.", file=sys.stderr)
        return 1

    skill_dirs = sorted(p for p in SKILLS_DIR.iterdir() if p.is_dir() and not p.name.startswith("."))
    if not skill_dirs:
        print("ERROR: No skill directories found under skills/.", file=sys.stderr)
        return 1

    all_errors: List[str] = []
    all_warnings: List[str] = []

    print(f"Validating {len(skill_dirs)} Unity Agent Skills in {SKILLS_DIR}...")
    for sdir in skill_dirs:
        errs, warns = validate_skill_dir(sdir)
        all_errors.extend(errs)
        all_warnings.extend(warns)
        status = "OK" if not errs else "FAIL"
        line_count = len((sdir / "SKILL.md").read_text(encoding="utf-8").splitlines()) if (sdir / "SKILL.md").is_file() else 0
        print(f"  [{status}] {sdir.name:<36} ({line_count:>3} lines)")

    actual_names = [d.name for d in skill_dirs]
    all_errors.extend(validate_catalog(actual_names))
    all_errors.extend(validate_configs_and_adapters())
    all_errors.extend(validate_package_json())
    all_errors.extend(validate_mcp_templates())
    all_errors.extend(validate_version_sync())
    genres_path = REPO_ROOT / "GENRES.md"
    if not genres_path.is_file() or genres_path.stat().st_size == 0:
        all_errors.append("Missing or empty GENRES.md")

    if all_warnings:
        print("\nWarnings:")
        for w in all_warnings:
            print(f"  - {w}")

    if all_errors:
        print(f"\nFAILED with {len(all_errors)} error(s):", file=sys.stderr)
        for e in all_errors:
            print(f"  - {e}", file=sys.stderr)
        return 1

    print(
        f"\nPASS: {len(skill_dirs)} skills validated, CATALOG.json synced, "
        f"{len(EXPECTED_ADAPTERS)} adapters, mcp-templates, GENRES.md & package.json verified, 0 errors."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
