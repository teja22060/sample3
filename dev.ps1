# Windows equivalent of `make dev`.
# Usage:  powershell -ExecutionPolicy Bypass -File .\dev.ps1
#         powershell -ExecutionPolicy Bypass -File .\dev.ps1 -Target stop
param(
    [ValidateSet("dev", "dev-qa", "setup", "infra", "migrate", "backend", "frontend", "stop", "logs", "test-qa", "help")]
    [string]$Target = "dev"
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$Backend = Join-Path $Root "backend"
$Frontend = Join-Path $Root "frontend"
$Venv = Join-Path $Backend ".venv"
$VenvPython = Join-Path $Venv "Scripts\python.exe"
$Uvicorn = Join-Path $Venv "Scripts\uvicorn.exe"
$Alembic = Join-Path $Venv "Scripts\alembic.exe"

function Ensure-DevPath {
    $prepend = @(
        $Root,
        (Join-Path $env:LOCALAPPDATA "Programs\Python\Python313"),
        (Join-Path $env:LOCALAPPDATA "Programs\Python\Python313\Scripts"),
        (Join-Path $env:ProgramFiles "nodejs")
    ) | Where-Object { $_ -and (Test-Path $_) }
    $env:PATH = ($prepend -join ";") + ";" + $env:PATH
}

function Find-Npm {
    $candidates = @(
        (Join-Path $env:ProgramFiles "nodejs\npm.cmd"),
        (Join-Path ${env:ProgramFiles(x86)} "nodejs\npm.cmd")
    )
    foreach ($path in $candidates) {
        if (Test-Path $path) { return $path }
    }
    $cmd = Get-Command npm.cmd -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw "Node.js (npm) not found. Install from https://nodejs.org/ and open a new terminal."
}

function Wait-ForHttp {
    param([string]$Url, [int]$TimeoutSec = 90)
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        try {
            $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 3
            if ($response.StatusCode -ge 200) { return $true }
        } catch {
            Start-Sleep -Milliseconds 500
        }
    }
    return $false
}

function Stop-DevListeners {
    foreach ($port in 8000, 5173) {
        Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
            ForEach-Object {
                Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue
            }
    }
}

Ensure-DevPath

function Find-Python {
    $attempts = [System.Collections.Generic.List[object]]::new()
    $attempts.Add(@{ Exe = "py"; Args = @("-3") })
    $attempts.Add(@{
        Exe = Join-Path $env:LOCALAPPDATA "Programs\Python\Python313\python.exe"
        Args = @()
    })
    foreach ($name in @("python", "python3")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) {
            $attempts.Add(@{ Exe = $cmd.Source; Args = @() })
        }
    }
    foreach ($attempt in $attempts) {
        if ($attempt.Exe -match '\.exe$' -and -not (Test-Path $attempt.Exe)) { continue }
        if (-not ($attempt.Exe -match '\.exe$')) {
            if (-not (Get-Command $attempt.Exe -ErrorAction SilentlyContinue)) { continue }
        }
        & $attempt.Exe @($attempt.Args) -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 13) else 1)" 2>$null
        if ($LASTEXITCODE -eq 0) {
            return ,@($attempt.Exe) + @($attempt.Args)
        }
    }
    throw "Python 3.13+ is required and was not found on PATH."
}

function Invoke-Setup {
    if (-not (Test-Path $Uvicorn)) {
        $python = @(Find-Python)
        $exe = $python[0]
        $prefix = @()
        if ($python.Length -gt 1) { $prefix = $python[1..($python.Length - 1)] }
        Write-Host "Creating virtualenv..."
        & $exe @prefix -m venv $Venv
        if ($LASTEXITCODE -ne 0) { throw "Failed to create virtualenv." }
        & $VenvPython -m pip install -r (Join-Path $Backend "requirements.txt")
        if ($LASTEXITCODE -ne 0) { throw "pip install failed." }
    }
    $npm = Find-Npm
    Push-Location $Frontend
    try {
        & $npm install
        if ($LASTEXITCODE -ne 0) { throw "npm install failed." }
    } finally {
        Pop-Location
    }
}

function Invoke-Infra {
    Push-Location $Root
    try {
        docker compose up -d
        if ($LASTEXITCODE -ne 0) { throw "docker compose up failed." }
    } finally {
        Pop-Location
    }
    Write-Host "Waiting for Postgres..."
    for ($i = 1; $i -le 20; $i++) {
        docker compose -f (Join-Path $Root "docker-compose.yml") exec -T postgres pg_isready -U workspace -d workspace_auth | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Postgres is ready."
            return
        }
        Start-Sleep -Seconds 1
    }
    throw "Postgres did not become ready in time."
}

function Invoke-Migrate {
    Push-Location $Backend
    try {
        & $Alembic upgrade head
        if ($LASTEXITCODE -ne 0) { throw "alembic upgrade failed." }
    } finally {
        Pop-Location
    }
}

function Start-Backend {
    Push-Location $Backend
    try {
        & $Uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
    } finally {
        Pop-Location
    }
}

function Start-Frontend {
    $npm = Find-Npm
    Push-Location $Frontend
    try {
        & $npm run dev
    } finally {
        Pop-Location
    }
}

function Start-DevQaHeadless {
    if (-not (Test-Path (Join-Path $Root ".env"))) {
        Copy-Item (Join-Path $Root ".env.example") (Join-Path $Root ".env")
        Write-Host "Created .env from .env.example."
    }
    if (-not (Select-String -Path (Join-Path $Root ".env") -Pattern "^MCP_ENABLED=" -Quiet)) {
        Add-Content (Join-Path $Root ".env") "MCP_ENABLED=false"
    }
    Invoke-Setup
    Invoke-Infra
    Invoke-Migrate
    Write-Host "Starting API + UI for headless QA..."

    $reportsRaw = Join-Path $Root "tests\reports\raw"
    New-Item -ItemType Directory -Force -Path $reportsRaw | Out-Null

    $backendProc = Start-Process -FilePath $Uvicorn `
        -ArgumentList @("app.main:app", "--host", "0.0.0.0", "--port", "8000") `
        -WorkingDirectory $Backend -PassThru -WindowStyle Hidden
    $npm = Find-Npm
    $frontendProc = Start-Process -FilePath $npm `
        -ArgumentList @("run", "dev", "--", "--host", "127.0.0.1", "--port", "5173") `
        -WorkingDirectory $Frontend -PassThru -WindowStyle Hidden

    $exitCode = 1
    try {
        if (-not (Wait-ForHttp "http://127.0.0.1:8000/api/health")) {
            throw "API did not become ready."
        }
        if (-not (Wait-ForHttp "http://127.0.0.1:5173/login")) {
            throw "UI did not become ready."
        }
        Remove-Item Env:HEADED -ErrorAction SilentlyContinue
        $qa = Join-Path $Root "scripts\run-qa-suite.ps1"
        & $qa
        $exitCode = $LASTEXITCODE
    } finally {
        foreach ($proc in @($backendProc, $frontendProc)) {
            if ($proc -and -not $proc.HasExited) {
                & taskkill /PID $proc.Id /T /F 2>$null | Out-Null
            }
        }
    }
    if ($exitCode -eq 0) {
        Write-Host "QA passed. Report: tests\reports\consolidated\index.html"
    }
    exit $exitCode
}

function Start-Dev {
    if (-not (Test-Path (Join-Path $Root ".env"))) {
        Copy-Item (Join-Path $Root ".env.example") (Join-Path $Root ".env")
        Write-Host "Created .env from .env.example. Set OPENAI_API_KEY before using chat."
    }
    Invoke-Setup
    Invoke-Infra
    Invoke-Migrate
    Write-Host "API  -> http://localhost:8000"
    Write-Host "UI   -> http://localhost:5173"
    Write-Host "Ctrl+C stops backend and frontend (Postgres keeps running; use .\dev.ps1 -Target stop)."

    $backendProc = Start-Process -FilePath $Uvicorn `
        -ArgumentList @("app.main:app", "--reload", "--host", "0.0.0.0", "--port", "8000") `
        -WorkingDirectory $Backend -PassThru -NoNewWindow
    $npm = (Get-Command npm.cmd -ErrorAction SilentlyContinue).Source
    if (-not $npm) { $npm = (Get-Command npm).Source }
    $frontendProc = Start-Process -FilePath $npm `
        -ArgumentList @("run", "dev", "--", "--host", "127.0.0.1", "--port", "5173") `
        -WorkingDirectory $Frontend -PassThru -NoNewWindow

    try {
        while (-not $backendProc.HasExited -and -not $frontendProc.HasExited) {
            Start-Sleep -Milliseconds 500
        }
    } finally {
        foreach ($proc in @($backendProc, $frontendProc)) {
            if ($proc -and -not $proc.HasExited) {
                & taskkill /PID $proc.Id /T /F 2>$null | Out-Null
            }
        }
    }
}

switch ($Target) {
    "help" {
        Write-Host "Targets:"
        Write-Host "  make dev       Infra + migrate + backend + frontend"
        Write-Host "  make dev-qa    Same stack, then headless QA (Newman+Playwright+Selenium), then exit"
        Write-Host "  make setup     Create venv, install Python + npm deps"
        Write-Host "  make infra     Start Postgres (docker compose)"
        Write-Host "  make migrate   Run Alembic migrations"
        Write-Host "  make backend   Run FastAPI (uvicorn)"
        Write-Host "  make frontend  Run Vite dev server"
        Write-Host "  make stop      Stop Docker infra"
        Write-Host "  make logs      Tail Postgres container logs"
        Write-Host "  make test-qa   Newman + Playwright + Selenium (app must be running)"
    }
    "dev-qa" { Start-DevQaHeadless }
    "test-qa" {
        $qa = Join-Path $Root "scripts\run-qa-suite.ps1"
        & $qa
        exit $LASTEXITCODE
    }
    "setup" { Invoke-Setup }
    "infra" { Invoke-Infra }
    "migrate" { Invoke-Setup; Invoke-Migrate }
    "backend" { Invoke-Setup; Start-Backend }
    "frontend" { Invoke-Setup; Start-Frontend }
    "stop" {
        Push-Location $Root
        try { docker compose down } finally { Pop-Location }
    }
    "logs" {
        Push-Location $Root
        try { docker compose logs -f postgres } finally { Pop-Location }
    }
    default { Start-Dev }
}
