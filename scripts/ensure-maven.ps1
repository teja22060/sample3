# Downloads a portable Apache Maven under repo .tools/ if mvn is not on PATH.
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Tools = Join-Path $Root ".tools"
$MavenHome = Join-Path $Tools "apache-maven-3.9.9"
$MvnCmd = Join-Path $MavenHome "bin\mvn.cmd"

if (Get-Command mvn -ErrorAction SilentlyContinue) {
    return (Get-Command mvn).Source
}

if (-not (Test-Path $MvnCmd)) {
    New-Item -ItemType Directory -Force -Path $Tools | Out-Null
    $zip = Join-Path $Tools "apache-maven-3.9.9-bin.zip"
    $url = "https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.zip"
    Write-Host "Downloading Apache Maven 3.9.9..."
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath $Tools -Force
    Remove-Item $zip -Force
}

if (-not (Test-Path $MvnCmd)) {
    throw "Maven bootstrap failed: $MvnCmd"
}

return $MvnCmd