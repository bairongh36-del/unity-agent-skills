#!/usr/bin/env node
/**
 * unity-agent-skills — CLI universal sin dependencias (Node.js >= 18)
 * Permite instalar skills + adaptadores en cualquier proyecto Unity con npx
 * y exportar Prompt Packs en Markdown para agentes web.
 */

import { createHash } from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const REPO_ROOT = path.resolve(__dirname, "..");
const SKILLS_SRC = path.join(REPO_ROOT, "skills");
const ADAPTERS_SRC = path.join(REPO_ROOT, "adapters");
const CATALOG_PATH = path.join(REPO_ROOT, "CATALOG.json");
const PKG_PATH = path.join(REPO_ROOT, "package.json");

const ALL_AGENTS = [
  "universal",
  "antigravity",
  "claude",
  "cursor",
  "codex",
  "gemini",
  "copilot",
  "windsurf",
  "cline",
  "roo",
  "opencode",
];

const AGENT_MAPPING = {
  universal: { skillDest: ".agents/skills", adapter: ["AGENTS.md", "AGENTS.md"] },
  antigravity: { skillDest: ".agents/skills", adapter: ["AGENTS.md", "AGENTS.md"] },
  opencode: { skillDest: ".agents/skills", adapter: ["AGENTS.md", "AGENTS.md"] },
  claude: { skillDest: ".claude/skills", adapter: ["CLAUDE.md", "CLAUDE.md"] },
  cursor: { skillDest: ".cursor/skills", adapter: ["cursor-unity.mdc", ".cursor/rules/unity-skills.mdc"] },
  codex: { skillDest: ".codex/skills", adapter: ["AGENTS.md", "AGENTS.md"] },
  gemini: { skillDest: ".gemini/skills", adapter: ["GEMINI.md", "GEMINI.md"] },
  copilot: { skillDest: ".github/skills", adapter: ["copilot-instructions.md", ".github/copilot-instructions.md"] },
  windsurf: { skillDest: ".windsurf/skills", adapter: ["windsurf-unity.md", ".windsurf/rules/unity-skills.md"] },
  cline: { skillDest: ".roo/skills", adapter: ["cline-unity.md", ".clinerules/unity-skills.md"] },
  roo: { skillDest: ".roo/skills", adapter: ["cline-unity.md", ".clinerules/unity-skills.md"] },
};

function readVersion() {
  try {
    const pkg = JSON.parse(fs.readFileSync(PKG_PATH, "utf8"));
    return pkg.version || "1.0.0";
  } catch {
    return "1.0.0";
  }
}

function loadCatalog() {
  if (!fs.existsSync(CATALOG_PATH)) {
    throw new Error(`No se encontró CATALOG.json en ${CATALOG_PATH}`);
  }
  return JSON.parse(fs.readFileSync(CATALOG_PATH, "utf8"));
}

function getAvailableSkills() {
  if (!fs.existsSync(SKILLS_SRC)) {
    throw new Error(`No se encontró el directorio skills/ en ${SKILLS_SRC}`);
  }
  return fs
    .readdirSync(SKILLS_SRC, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && fs.existsSync(path.join(SKILLS_SRC, entry.name, "SKILL.md")))
    .map((entry) => entry.name)
    .sort();
}

function printHelp() {
  console.log(`unity-agent-skills v${readVersion()} — Instalador universal de habilidades Unity 6

Uso:
  unity-agent-skills [install] [opciones]
  unity-agent-skills list
  unity-agent-skills export [opciones]

Opciones de instalación:
  -t, --target <ruta>      Directorio raíz del proyecto Unity (default: .)
  -a, --agent <lista>      all (default) o lista separada por comas:
                           ${ALL_AGENTS.join(", ")}
  -s, --skills <lista>     all (default) o nombres de skills separados por comas
  -g, --global             Instala en rutas globales de usuario (~)
      --symlink            Crea enlaces simbólicos en lugar de copiar archivos
      --no-adapters        Instala solo las carpetas skills/, sin AGENTS.md/reglas
  -f, --force              Sobrescribe adaptadores existentes (crea backup .bak)
      --dry-run            Muestra los cambios sin escribir en disco
  -l, --list               Lista las skills agrupadas por categoría
  -v, --version            Muestra la versión
  -h, --help               Muestra esta ayuda

Opciones de export (Prompt Pack para agentes web):
      --all                Exporta las 14 skills
      --category <lista>   Categorías separadas por comas
  -s, --skills <lista>     Nombres de skills separados por comas
      --include-references Incluye archivos references/*.md con plantillas C#/HLSL/UXML
  -o, --output <archivo>   Archivo Markdown de salida (default: prompt-pack.md)

Ejemplos:
  npx git+https://github.com/bairongh36-del/unity-agent-skills.git --target ./MiJuego --agent all
  npx git+https://github.com/bairongh36-del/unity-agent-skills.git --agent claude,cursor --skills unity-game-director,unity-player-controller
  npx git+https://github.com/bairongh36-del/unity-agent-skills.git list
  npx git+https://github.com/bairongh36-del/unity-agent-skills.git export --all --include-references --output prompt-pack.md`);
}

function fail(message) {
  console.error(`Error: ${message}`);
  process.exit(1);
}

function parseArgs(argv) {
  const args = [...argv];
  let command = "install";

  if (args.length > 0 && !args[0].startsWith("-")) {
    const first = args[0].toLowerCase();
    if (first === "install" || first === "list" || first === "export") {
      command = first;
      args.shift();
    } else {
      fail(`Comando desconocido '${args[0]}'. Usa --help para ver los comandos disponibles.`);
    }
  }

  const opts = {
    target: ".",
    agent: "all",
    skills: "all",
    skillsExplicit: false,
    all: false,
    category: "",
    includeReferences: false,
    output: "prompt-pack.md",
    global: false,
    symlink: false,
    noAdapters: false,
    force: false,
    dryRun: false,
    list: false,
    help: false,
    version: false,
  };

  function requireValue(flag, i) {
    if (i + 1 >= args.length) {
      fail(`La opción '${flag}' requiere un valor.`);
    }
    return args[i + 1];
  }

  for (let i = 0; i < args.length; i += 1) {
    const token = args[i];
    if (token === "--target" || token === "-t") {
      opts.target = requireValue(token, i);
      i += 1;
    } else if (token.startsWith("--target=")) {
      opts.target = token.slice("--target=".length);
    } else if (token === "--agent" || token === "-a") {
      opts.agent = requireValue(token, i);
      i += 1;
    } else if (token.startsWith("--agent=")) {
      opts.agent = token.slice("--agent=".length);
    } else if (token === "--skills" || token === "-s") {
      opts.skills = requireValue(token, i);
      opts.skillsExplicit = true;
      i += 1;
    } else if (token.startsWith("--skills=")) {
      opts.skills = token.slice("--skills=".length);
      opts.skillsExplicit = true;
    } else if (token === "--category") {
      opts.category = requireValue(token, i);
      i += 1;
    } else if (token.startsWith("--category=")) {
      opts.category = token.slice("--category=".length);
    } else if (token === "--output" || token === "-o") {
      opts.output = requireValue(token, i);
      i += 1;
    } else if (token.startsWith("--output=")) {
      opts.output = token.slice("--output=".length);
    } else if (token === "--all") {
      opts.all = true;
    } else if (token === "--include-references") {
      opts.includeReferences = true;
    } else if (token === "--global" || token === "-g") {
      opts.global = true;
    } else if (token === "--symlink") {
      opts.symlink = true;
    } else if (token === "--no-adapters") {
      opts.noAdapters = true;
    } else if (token === "--force" || token === "-f") {
      opts.force = true;
    } else if (token === "--dry-run") {
      opts.dryRun = true;
    } else if (token === "--list" || token === "-l") {
      opts.list = true;
    } else if (token === "--version" || token === "-v") {
      opts.version = true;
    } else if (token === "--help" || token === "-h") {
      opts.help = true;
    } else {
      fail(`Opción desconocida '${token}'. Usa --help para ver las opciones disponibles.`);
    }
  }

  return { command, opts };
}

function listSkillsGrouped() {
  const catalog = loadCatalog();
  const categories = catalog.categories || [];
  const skills = catalog.skills || [];

  console.log(`unity-agent-skills v${readVersion()} — ${skills.length} habilidades disponibles:\n`);
  for (const cat of categories) {
    const items = skills.filter((s) => s.category === cat.id);
    if (items.length === 0) continue;
    console.log(`${cat.label} (${cat.id}):`);
    for (const s of items) {
      console.log(`  - ${s.name.padEnd(32)} ${s.summary}`);
    }
    console.log("");
  }
}

function sha256File(filePath) {
  const data = fs.readFileSync(filePath);
  return createHash("sha256").update(data).digest("hex");
}

function runInstall(opts) {
  const availableSkills = getAvailableSkills();

  let baseDir;
  if (opts.global) {
    baseDir = os.homedir();
  } else {
    if (!fs.existsSync(opts.target) || !fs.statSync(opts.target).isDirectory()) {
      fail(`El directorio destino no existe o no es una carpeta: ${opts.target}`);
    }
    baseDir = path.resolve(opts.target);
  }

  let selectedSkills;
  if (!opts.skillsExplicit || opts.skills.trim().toLowerCase() === "all") {
    selectedSkills = availableSkills;
  } else {
    const requested = opts.skills
      .split(",")
      .map((s) => s.trim())
      .filter(Boolean);
    for (const name of requested) {
      if (!availableSkills.includes(name)) {
        fail(`Skill desconocida '${name}'. Ejecuta 'list' o '--list' para ver las disponibles.`);
      }
    }
    selectedSkills = [...new Set(requested)];
  }

  if (selectedSkills.length === 0) {
    fail("No hay skills seleccionadas.");
  }

  let selectedAgents;
  if (opts.agent.trim().toLowerCase() === "all") {
    selectedAgents = [...ALL_AGENTS];
  } else {
    const requested = opts.agent
      .split(",")
      .map((a) => a.trim().toLowerCase())
      .filter(Boolean);
    for (const a of requested) {
      if (!ALL_AGENTS.includes(a)) {
        fail(`Agente desconocido '${a}'. Opciones válidas: all, ${ALL_AGENTS.join(", ")}`);
      }
    }
    selectedAgents = [...new Set(requested)];
  }

  if (selectedAgents.length === 0) {
    fail("No hay agentes seleccionados.");
  }

  const skillDests = [];
  const adapterPairs = [];
  const seenAdapters = new Set();

  for (const agent of selectedAgents) {
    const entry = AGENT_MAPPING[agent];
    if (!skillDests.includes(entry.skillDest)) {
      skillDests.push(entry.skillDest);
    }
    const pairKey = `${entry.adapter[0]}::${entry.adapter[1]}`;
    if (!seenAdapters.has(pairKey)) {
      seenAdapters.add(pairKey);
      adapterPairs.push(entry.adapter);
    }
  }

  console.log("==================================================");
  console.log(` unity-agent-skills v${readVersion()} (npx CLI)`);
  console.log("==================================================");
  console.log(` Destino : ${baseDir} ${opts.global ? "(global)" : "(proyecto)"}`);
  console.log(` Agentes : ${selectedAgents.join(" ")}`);
  console.log(` Skills  : ${selectedSkills.length} seleccionada(s)`);
  console.log(` Modo    : ${opts.symlink ? "symlink" : "copia"}`);
  console.log(` Dry-run : ${opts.dryRun ? "sí" : "no"}`);
  console.log("--------------------------------------------------");

  let processedDirs = 0;
  let writtenAdapters = 0;
  let skippedAdapters = 0;

  for (const relDest of skillDests) {
    const dstParent = path.join(baseDir, relDest);
    console.log(`Instalando ${selectedSkills.length} skill(s) en ${relDest}/ ...`);
    for (const skillName of selectedSkills) {
      const src = path.join(SKILLS_SRC, skillName);
      const dst = path.join(dstParent, skillName);
      if (opts.dryRun) {
        console.log(`  [DRY-RUN] ${relDest}/${skillName} <- ${src}`);
        continue;
      }
      fs.mkdirSync(dstParent, { recursive: true });
      fs.rmSync(dst, { recursive: true, force: true });
      if (opts.symlink) {
        const type = process.platform === "win32" ? "junction" : "dir";
        fs.symlinkSync(src, dst, type);
      } else {
        fs.cpSync(src, dst, { recursive: true });
      }
    }
    processedDirs += 1;
  }

  if (!opts.noAdapters && !opts.global) {
    console.log("Instalando archivos adaptadores de reglas...");
    for (const [srcName, relDst] of adapterPairs) {
      const srcFile = path.join(ADAPTERS_SRC, srcName);
      const dstFile = path.join(baseDir, relDst);

      if (!fs.existsSync(srcFile)) {
        console.warn(`  [WARN] Adaptador faltante: ${srcFile}`);
        continue;
      }

      if (fs.existsSync(dstFile)) {
        if (sha256File(srcFile) === sha256File(dstFile)) {
          console.log(`  [OK] ${relDst} ya está actualizado.`);
          continue;
        }
        if (!opts.force) {
          console.log(`  [SKIP] ${relDst} ya existe y difiere. Usa --force para reemplazar (crea .bak).`);
          skippedAdapters += 1;
          continue;
        }
        if (opts.dryRun) {
          console.log(`  [DRY-RUN] Respaldaría ${relDst} -> ${relDst}.bak y sobrescribiría.`);
          continue;
        }
        fs.copyFileSync(dstFile, `${dstFile}.bak`);
        fs.copyFileSync(srcFile, dstFile);
        console.log(`  [UPDATED] ${relDst} (respaldo guardado en ${relDst}.bak)`);
        writtenAdapters += 1;
      } else {
        if (opts.dryRun) {
          console.log(`  [DRY-RUN] Crearía ${relDst}`);
          continue;
        }
        fs.mkdirSync(path.dirname(dstFile), { recursive: true });
        fs.copyFileSync(srcFile, dstFile);
        console.log(`  [CREATED] ${relDst}`);
        writtenAdapters += 1;
      }
    }
  }

  console.log("--------------------------------------------------");
  console.log(
    `Listo: ${processedDirs} ruta(s) de skills procesadas, ${writtenAdapters} adaptador(es) escritos, ${skippedAdapters} omitido(s).`
  );
  console.log("Siguiente paso: abre tu proyecto Unity en tu agente de IA y usa un prompt simple (ver PROMPTS.md).");
}

function runExport(opts) {
  const categories = opts.category
    .split(",")
    .map((c) => c.trim())
    .filter(Boolean);
  const requestedNames = opts.skillsExplicit
    ? opts.skills
        .split(",")
        .map((s) => s.trim())
        .filter(Boolean)
    : [];

  if (!opts.all && categories.length === 0 && requestedNames.length === 0) {
    fail("Para 'export' debes indicar --all, --category o --skills.");
  }

  const catalog = loadCatalog();
  const skills = catalog.skills || [];
  let selected = [];

  if (opts.all) {
    selected = skills;
  } else {
    const seen = new Set();
    if (categories.length > 0) {
      const catSet = new Set(categories);
      for (const s of skills) {
        if (catSet.has(s.category) && !seen.has(s.name)) {
          selected.push(s);
          seen.add(s.name);
        }
      }
    }
    if (requestedNames.length > 0) {
      const byName = new Map(skills.map((s) => [s.name, s]));
      for (const name of requestedNames) {
        const entry = byName.get(name);
        if (!entry) {
          fail(`Skill desconocida '${name}'.`);
        }
        if (!seen.has(name)) {
          selected.push(entry);
          seen.add(name);
        }
      }
    }
  }

  if (selected.length === 0) {
    fail("La selección no coincide con ninguna skill.");
  }

  const parts = [
    "# Unity Agent Skills — Prompt Pack Universal",
    "",
    "> Pega este documento (o súbelo como archivo de contexto / Project Knowledge) en ChatGPT, Claude.ai, Gemini Web o cualquier otro agente de IA sin acceso local a carpetas de skills.",
    "",
  ];

  const adapterAgents = path.join(ADAPTERS_SRC, "AGENTS.md");
  if (fs.existsSync(adapterAgents)) {
    parts.push("## Reglas Base de Unity (`AGENTS.md`)", "", fs.readFileSync(adapterAgents, "utf8").trim(), "");
  }

  parts.push("## Habilidades Incluidas", "");
  for (const s of selected) {
    parts.push(`- \`${s.name}\` (${s.category}): ${s.summary}`);
  }
  parts.push("");

  for (const s of selected) {
    const skillFile = path.join(REPO_ROOT, s.path);
    parts.push("---", "", `## Skill: \`${s.name}\``, "", fs.readFileSync(skillFile, "utf8").trim(), "");

    if (opts.includeReferences) {
      for (const ref of s.references || []) {
        const refFile = path.join(REPO_ROOT, ref);
        if (fs.existsSync(refFile)) {
          parts.push(
            `### Referencia de \`${s.name}\`: \`${path.basename(ref)}\``,
            "",
            fs.readFileSync(refFile, "utf8").trim(),
            ""
          );
        }
      }
    }
  }

  const content = `${parts.join("\n").trimEnd()}\n`;
  const outputPath = path.resolve(opts.output);
  fs.mkdirSync(path.dirname(outputPath), { recursive: true });
  fs.writeFileSync(outputPath, content, "utf8");

  const lines = content.split("\n").length - 1;
  const bytes = Buffer.byteLength(content, "utf8");
  console.log(
    `OK: exportadas ${selected.length} skill(s) (references=${opts.includeReferences ? "sí" : "no"}) -> ${opts.output} (${lines} líneas, ${bytes} bytes)`
  );
}

function main() {
  const { command, opts } = parseArgs(process.argv.slice(2));

  if (opts.help) {
    printHelp();
    return;
  }
  if (opts.version) {
    console.log(readVersion());
    return;
  }
  if (opts.list || command === "list") {
    listSkillsGrouped();
    return;
  }
  if (command === "export") {
    runExport(opts);
    return;
  }
  runInstall(opts);
}

try {
  main();
} catch (err) {
  fail(err instanceof Error ? err.message : String(err));
}
