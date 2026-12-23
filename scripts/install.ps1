<#
.SYNOPSIS
    Instalador universal de unity-agent-skills para Windows (PowerShell).
.EXAMPLE
    .\scripts\install.ps1 -Target "C:\Games\MiJuego" -Agent all
    .\scripts\install.ps1 -Target "C:\Games\MiJuego" -Agent claude,cursor -Skills unity-game-director,unity-player-controller
    .\scripts\install.ps1 -Global -Agent universal,codex
#>
[CmdletBinding()]
param(
    [string]$Target = ".",
    [string]$Agent = "all",
    [string]$Skills = "all",
    [switch]$WithMcpTemplates,
    [switch]$Global,
    [switch]$Symlink,
    [switch]$NoAdapters,
    [switch]$Force,
    [switch]$DryRun,
    [switch]$List,
    [switch]$Help
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$SkillsSrc = Join-Path $RepoRoot "skills"
$AdaptersSrc = Join-Path $RepoRoot "adapters"
$McpSrc = Join-Path $RepoRoot "mcp-templates"

$AllAgents = @("universal", "antigravity", "claude", "cursor", "codex", "gemini", "copilot", "windsurf", "cline", "roo", "opencode")

function Show-Usage {
    Write-Host "Uso: .\scripts\install.ps1 [opciones]"
    Write-Host "  -Target <ruta>     Directorio raíz del proyecto Unity (default: .)"
    Write-Host "  -Agent <lista>     all (default) o coma-separado: $($AllAgents -join ', ')"
    Write-Host "  -Skills <lista>    all (default) o nombres de skills separados por comas"
    Write-Host "  -WithMcpTemplates  Copia mcp-templates/ a <target>/.agents/mcp-templates/"
    Write-Host "  -Global            Instala en rutas globales de usuario (~)"
    Write-Host "  -Symlink           Crea enlaces simbólicos en lugar de copiar"
    Write-Host "  -NoAdapters        Instala solo skills/, sin AGENTS.md ni reglas"
    Write-Host "  -Force             Sobrescribe adaptadores existentes (crea backup .bak)"
    Write-Host "  -DryRun            Muestra los cambios sin escribir en disco"
    Write-Host "  -List              Lista las skills disponibles"
    Write-Host "  -Help              Muestra esta ayuda"
}

if ($Help) {
    Show-Usage
    exit 0
}

$AvailableSkills = Get-ChildItem -Path $SkillsSrc -Directory |
    Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } |
    Select-Object -ExpandProperty Name |
    Sort-Object

if ($List) {
    Write-Host "Skills disponibles en unity-agent-skills:"
    foreach ($s in $AvailableSkills) {
        Write-Host "  - $s"
    }
    exit 0
}

if ($Global) {
    $BaseDir = $HOME
} else {
    if (-not (Test-Path -Path $Target -PathType Container)) {
        throw "El directorio destino no existe: $Target"
    }
    $BaseDir = (Resolve-Path $Target).Path
}

if ($Skills -eq "all") {
    $SelectedSkills = $AvailableSkills
} else {
    $SelectedSkills = @()
    foreach ($raw in $Skills.Split(",")) {
        $name = $raw.Trim()
        if (-not $name) { continue }
        if ($AvailableSkills -notcontains $name) {
            throw "Skill desconocida: '$name'. Usa -List para ver las disponibles."
        }
        $SelectedSkills += $name
    }
}

if ($Agent -eq "all") {
    $SelectedAgents = $AllAgents
} else {
    $SelectedAgents = @()
    foreach ($raw in $Agent.Split(",")) {
        $a = $raw.Trim().ToLowerInvariant()
        if (-not $a) { continue }
        if ($AllAgents -notcontains $a) {
            throw "Agente desconocido: '$a'."
        }
        $SelectedAgents += $a
    }
}

$SkillDests = New-Object System.Collections.Generic.List[string]
$AdapterPairs = New-Object System.Collections.Generic.List[string]

function Add-Unique([System.Collections.Generic.List[string]]$list, [string]$item) {
    if (-not $list.Contains($item)) {
        $list.Add($item)
    }
}

foreach ($a in $SelectedAgents) {
    switch ($a) {
        { $_ -in @("universal", "antigravity", "opencode") } {
            Add-Unique $SkillDests ".agents/skills"
            Add-Unique $AdapterPairs "AGENTS.md::AGENTS.md"
        }
        "claude" {
            Add-Unique $SkillDests ".claude/skills"
            Add-Unique $AdapterPairs "CLAUDE.md::CLAUDE.md"
        }
        "cursor" {
            Add-Unique $SkillDests ".cursor/skills"
            Add-Unique $AdapterPairs "cursor-unity.mdc::.cursor/rules/unity-skills.mdc"
        }
        "codex" {
            Add-Unique $SkillDests ".codex/skills"
            Add-Unique $AdapterPairs "AGENTS.md::AGENTS.md"
        }
        "gemini" {
            Add-Unique $SkillDests ".gemini/skills"
            Add-Unique $AdapterPairs "GEMINI.md::GEMINI.md"
        }
        "copilot" {
            Add-Unique $SkillDests ".github/skills"
            Add-Unique $AdapterPairs "copilot-instructions.md::.github/copilot-instructions.md"
        }
        "windsurf" {
            Add-Unique $SkillDests ".windsurf/skills"
            Add-Unique $AdapterPairs "windsurf-unity.md::.windsurf/rules/unity-skills.md"
        }
        { $_ -in @("cline", "roo") } {
            Add-Unique $SkillDests ".roo/skills"
            Add-Unique $AdapterPairs "cline-unity.md::.clinerules/unity-skills.md"
        }
    }
}

Write-Host "=================================================="
Write-Host " unity-agent-skills installer (PowerShell)"
Write-Host "=================================================="
Write-Host " Destino : $BaseDir"
Write-Host " Agentes : $($SelectedAgents -join ' ')"
Write-Host " Skills  : $($SelectedSkills.Count) seleccionada(s)"
Write-Host " DryRun  : $DryRun"
Write-Host "--------------------------------------------------"

foreach ($relDest in $SkillDests) {
    $dstParent = Join-Path $BaseDir $relDest
    Write-Host "Instalando $($SelectedSkills.Count) skill(s) en $relDest/ ..."
    foreach ($skillName in $SelectedSkills) {
        $src = Join-Path $SkillsSrc $skillName
        $dst = Join-Path $dstParent $skillName
        if ($DryRun) {
            Write-Host "  [DRY-RUN] $relDest/$skillName <- $src"
            continue
        }
        New-Item -ItemType Directory -Force -Path $dstParent | Out-Null
        if (Test-Path $dst) {
            Remove-Item -Path $dst -Recurse -Force
        }
        if ($Symlink) {
            New-Item -ItemType SymbolicLink -Path $dst -Target $src | Out-Null
        } else {
            Copy-Item -Path $src -Destination $dst -Recurse -Force
        }
    }
}

$WrittenAdapters = 0
$SkippedAdapters = 0

if (-not $NoAdapters -and -not $Global) {
    Write-Host "Instalando archivos adaptadores de reglas..."
    foreach ($pair in $AdapterPairs) {
        $parts = $pair -split "::", 2
        $srcFile = Join-Path $AdaptersSrc $parts[0]
        $relDst = $parts[1]
        $dstFile = Join-Path $BaseDir $relDst

        if (-not (Test-Path $srcFile)) {
            Write-Warning "Adaptador faltante: $srcFile"
            continue
        }

        if (Test-Path $dstFile) {
            $srcHash = (Get-FileHash $srcFile -Algorithm SHA256).Hash
            $dstHash = (Get-FileHash $dstFile -Algorithm SHA256).Hash
            if ($srcHash -eq $dstHash) {
                Write-Host "  [OK] $relDst ya está actualizado."
                continue
            }
            if (-not $Force) {
                Write-Host "  [SKIP] $relDst ya existe y difiere. Usa -Force para reemplazar (crea .bak)."
                $SkippedAdapters++
                continue
            }
            if ($DryRun) {
                Write-Host "  [DRY-RUN] Respaldaría $relDst -> $relDst.bak y sobrescribiría."
                continue
            }
            Copy-Item -Path $dstFile -Destination "$dstFile.bak" -Force
            Copy-Item -Path $srcFile -Destination $dstFile -Force
            Write-Host "  [UPDATED] $relDst (respaldo guardado en $relDst.bak)"
            $WrittenAdapters++
        } else {
            if ($DryRun) {
                Write-Host "  [DRY-RUN] Crearía $relDst"
                continue
            }
            $dstDir = Split-Path -Parent $dstFile
            if ($dstDir) {
                New-Item -ItemType Directory -Force -Path $dstDir | Out-Null
            }
            Copy-Item -Path $srcFile -Destination $dstFile -Force
            Write-Host "  [CREATED] $relDst"
            $WrittenAdapters++
        }
    }
}

if ($WithMcpTemplates) {
    Write-Host "Instalando plantillas MCP en .agents/mcp-templates/ ..."
    if (-not (Test-Path $McpSrc)) {
        Write-Warning "Carpeta mcp-templates/ no encontrada en $McpSrc"
    } else {
        Get-ChildItem -Path $McpSrc -File | ForEach-Object {
            $relDst = ".agents/mcp-templates/$($_.Name)"
            $dstFile = Join-Path $BaseDir $relDst
            if (Test-Path $dstFile) {
                $srcHash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash
                $dstHash = (Get-FileHash $dstFile -Algorithm SHA256).Hash
                if ($srcHash -eq $dstHash) {
                    Write-Host "  [OK] $relDst ya está actualizado."
                    return
                }
                if (-not $Force) {
                    Write-Host "  [SKIP] $relDst ya existe y difiere. Usa -Force para reemplazar (crea .bak)."
                    $SkippedAdapters++
                    return
                }
                if ($DryRun) {
                    Write-Host "  [DRY-RUN] Respaldaría $relDst -> $relDst.bak y sobrescribiría."
                    return
                }
                Copy-Item -Path $dstFile -Destination "$dstFile.bak" -Force
                Copy-Item -Path $_.FullName -Destination $dstFile -Force
                Write-Host "  [UPDATED] $relDst (respaldo guardado en $relDst.bak)"
                $WrittenAdapters++
            } else {
                if ($DryRun) {
                    Write-Host "  [DRY-RUN] Crearía $relDst"
                    return
                }
                $dstDir = Split-Path -Parent $dstFile
                if ($dstDir) {
                    New-Item -ItemType Directory -Force -Path $dstDir | Out-Null
                }
                Copy-Item -Path $_.FullName -Destination $dstFile -Force
                Write-Host "  [CREATED] $relDst"
                $WrittenAdapters++
            }
        }
    }
}

Write-Host "--------------------------------------------------"
Write-Host "Listo: $($SkillDests.Count) ruta(s) de skills procesadas, $WrittenAdapters archivo(s) de config/MCP escritos, $SkippedAdapters omitido(s)."
