# Run Newman + Playwright Cucumber + Selenium TestNG and merge reports.
param(
    [string]$Tags = "@smoke and not @requires-openai and not @api-only",
    [switch]$Regression
)

if ($Regression) {
    $Tags = "@regression and not @requires-openai and not @api-only"
}

$ErrorActionPreference = "Stop"
# Headless by default (Playwright + Selenium). Set $env:HEADED = "1" before running to show browsers.
if ($env:HEADED -ne "1") {
    Remove-Item Env:HEADED -ErrorAction SilentlyContinue
}
$Root = Split-Path -Parent $PSScriptRoot
$Reports = Join-Path $Root "tests\reports\raw"
New-Item -ItemType Directory -Force -Path (Join-Path $Reports "newman"), (Join-Path $Reports "playwright"), (Join-Path $Reports "selenium") | Out-Null

function Ensure-DevPath {
    $prepend = @(
        $Root,
        (Join-Path $env:LOCALAPPDATA "Programs\Python\Python313"),
        (Join-Path $env:LOCALAPPDATA "Programs\Python\Python313\Scripts"),
        (Join-Path $env:ProgramFiles "nodejs")
    ) | Where-Object { $_ -and (Test-Path $_) }
    $env:PATH = ($prepend -join ";") + ";" + $env:PATH
}
Ensure-DevPath

function Wait-Http($Url, $TimeoutSec = 90) {
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        try {
            $r = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 3
            if ($r.StatusCode -ge 200) { return $true }
        } catch { Start-Sleep -Milliseconds 500 }
    }
    return $false
}

$apiOk = Wait-Http "http://127.0.0.1:8000/api/health"
$uiOk = Wait-Http "http://127.0.0.1:5173/login"
if (-not $apiOk -or -not $uiOk) {
    Write-Error "API (http://localhost:8000) and UI (http://localhost:5173) must be running. Start with: .\make.cmd dev"
}

$failures = 0

Write-Host "== Newman API tests =="
try {
    npx --yes newman run (Join-Path $Root "postman\workspace-auth.postman_collection.json") `
        -e (Join-Path $Root "postman\local.postman_environment.json") `
        --reporters cli,junit `
        --reporter-junit-export (Join-Path $Reports "newman\junit.xml")
} catch { $failures++; Write-Warning $_ }

Write-Host "== Playwright + Cucumber =="
Push-Location (Join-Path $Root "tests\playwright")
try {
    if (-not (Test-Path "node_modules")) { npm install }
    npx playwright install chromium
    $env:CUCUMBER_TAGS = $Tags
    npm run test
} catch { $failures++ }
finally { Pop-Location }

Write-Host "== Selenium + TestNG + Cucumber =="
$seleniumDir = Join-Path $Root "tests\selenium-java"
$mvnExe = $null
if (Get-Command mvn -ErrorAction SilentlyContinue) {
    $mvnExe = "mvn"
} else {
    try {
        $mvnExe = & (Join-Path $PSScriptRoot "ensure-maven.ps1")
    } catch {
        Write-Warning "Maven not found and bootstrap failed: $_"
    }
}
if ($mvnExe) {
    Push-Location $seleniumDir
    try {
        & $mvnExe -q test "-Dcucumber.filter.tags=$Tags"
        if ($LASTEXITCODE -ne 0) { $failures++ }
    } catch { $failures++ }
    finally { Pop-Location }
} else {
    Write-Warning "Skipping Selenium tests (Maven unavailable)."
}

Write-Host "== Consolidated report =="
node (Join-Path $Root "scripts\merge-test-reports.mjs")
$mergeExit = $LASTEXITCODE
if ($mergeExit -ne 0) { $failures++ }

Write-Host "Open: tests\reports\consolidated\index.html"
if ($failures -gt 0) { exit 1 }
exit 0