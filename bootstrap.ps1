<#
.SYNOPSIS
    Bootstraps the AlphaPrism multi-repo workspace on Windows without duplicating Python dependencies or heavy local research data.
.EXAMPLE
    # Fresh workspace reusing an existing local venv and linking your existing prism-research checkout:
    .\bootstrap.ps1 -ReuseVenv "C:\Users\Administrator\Desktop\a6400 project\venv" -LinkLocalResearch "C:\Users\Administrator\Desktop\a6400 project"
.EXAMPLE
    # Standard clone of all sibling repos and fresh local venv:
    .\bootstrap.ps1
#>
param(
    [string]$ReuseVenv = "",
    [string]$LinkLocalResearch = "",
    [switch]$CheckoutLockedSha,
    [switch]$SkipPythonWiring
)

$ErrorActionPreference = "Stop"
$WorkspaceRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$LockFile = Join-Path $WorkspaceRoot "repos.lock"

if (-not (Test-Path $LockFile)) {
    throw "repos.lock not found at $LockFile"
}

$lock = Get-Content $LockFile -Raw | ConvertFrom-Json

foreach ($repo in $lock.repos) {
    $targetDir = Join-Path $WorkspaceRoot $repo.name

    if ($repo.name -eq "prism-research" -and $LinkLocalResearch -ne "") {
        if (-not (Test-Path $LinkLocalResearch)) {
            throw "LinkLocalResearch path does not exist: $LinkLocalResearch"
        }
        if (-not (Test-Path $targetDir)) {
            Write-Host "Linking prism-research -> $LinkLocalResearch (directory junction)" -ForegroundColor Cyan
            cmd /c mklink /J "$targetDir" "$LinkLocalResearch" | Out-Null
        } else {
            Write-Host "prism-research already exists at $targetDir (skipping link)" -ForegroundColor Yellow
        }
        continue
    }

    if (-not (Test-Path $targetDir)) {
        Write-Host "Cloning $($repo.name)..." -ForegroundColor Cyan
        git clone -c core.longpaths=true --branch $repo.branch $repo.url $targetDir
        if ($LASTEXITCODE -ne 0) { throw "Failed to clone $($repo.name)" }
    } else {
        Write-Host "Fetching $($repo.name)..." -ForegroundColor DarkCyan
        git -C $targetDir fetch origin $repo.branch
    }

    if ($CheckoutLockedSha) {
        git -C $targetDir checkout $repo.sha
    }
}

if (-not $SkipPythonWiring) {
    $venvDir = Join-Path $WorkspaceRoot "venv"
    if ($ReuseVenv -ne "") {
        if (-not (Test-Path $ReuseVenv)) {
            throw "ReuseVenv path does not exist: $ReuseVenv"
        }
        if (-not (Test-Path $venvDir)) {
            Write-Host "Linking shared venv -> $ReuseVenv (directory junction)" -ForegroundColor Green
            cmd /c mklink /J "$venvDir" "$ReuseVenv" | Out-Null
        }
    } elseif (-not (Test-Path $venvDir)) {
        Write-Host "Creating shared Python venv at $venvDir..." -ForegroundColor Green
        python -m venv $venvDir
        $req = Join-Path $WorkspaceRoot "prism-research\requirements.txt"
        if (Test-Path $req) {
            & "$venvDir\Scripts\python.exe" -m pip install -r $req
        }
    }

    $sitePackages = Join-Path $venvDir "Lib\site-packages"
    if (Test-Path $sitePackages) {
        $pthFile = Join-Path $sitePackages "alphaprism_workspace.pth"
        $paths = @()
        foreach ($repo in $lock.repos) {
            if ($repo.python_path) {
                $p = Join-Path $WorkspaceRoot $repo.name
                if (Test-Path $p) { $paths += $p }
            }
        }
        Set-Content -Path $pthFile -Value ($paths -join "`n") -Encoding UTF8
        Write-Host "Wired shared Python import paths in $pthFile" -ForegroundColor Green
    } else {
        Write-Warning "Could not find $sitePackages; skipping .pth wiring."
    }
}

# Research tools set themselves up (venv, host config, every tool's ensure_ready(); see
# prism-research/docs/REPRODUCE_A6700.md). Set ALPHAPRISM_SKIP_RESEARCH_BOOTSTRAP=1 to skip.
$researchBootstrap = Join-Path $WorkspaceRoot "prism-research\scripts\bootstrap.ps1"
if ($env:ALPHAPRISM_SKIP_RESEARCH_BOOTSTRAP) {
    Write-Host "prism-research bootstrap skipped (ALPHAPRISM_SKIP_RESEARCH_BOOTSTRAP set)"
} elseif (Test-Path $researchBootstrap) {
    & $researchBootstrap
} else {
    Write-Warning "prism-research\scripts\bootstrap.ps1 not found; research tools not set up"
}

Write-Host "`nAlphaPrism workspace ready at: $WorkspaceRoot" -ForegroundColor Green
