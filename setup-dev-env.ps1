#Requires -Version 7.0
<#
.SYNOPSIS
    Installs Scoop into %USERPROFILE%\Programs\scoop and sets up OpenJDK 27, Maven, and Node.js LTS.
.DESCRIPTION
    Designed for Windows with PowerShell 7.7.0+, Git for Windows, and 7-Zip already installed.
    Run in a standard (non-elevated) PowerShell 7 session.
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

# 1. Ensure System32 is in PATH (required by Scoop for Robocopy.exe)
$system32 = Join-Path $env:SystemRoot 'System32'
if (($env:PATH -split ';') -notcontains $system32) {
    $env:PATH = "$env:PATH;$system32"
}

# 2. Create Programs directory and define Scoop installation path
$ProgramsDir = Join-Path $env:USERPROFILE 'Programs'
$ScoopDir    = Join-Path $ProgramsDir 'scoop'

if (-not (Test-Path -Path $ProgramsDir)) {
    New-Item -ItemType Directory -Path $ProgramsDir -Force | Out-Null
}

# 3. Ensure CurrentUser execution policy allows Scoop and local scripts
try {
    $currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
    if ($currentPolicy -notin @('RemoteSigned', 'Unrestricted', 'Bypass')) {
        Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force -ErrorAction SilentlyContinue
    }
}
catch {
    Write-Warning "Could not update CurrentUser ExecutionPolicy: $_"
}

# 4. Install Scoop into %USERPROFILE%\Programs\scoop (if not already installed)
if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    $installer = Join-Path $env:TEMP 'scoop-install.ps1'
    try {
        Invoke-RestMethod -Uri 'https://get.scoop.sh' -OutFile $installer
        & $installer -ScoopDir $ScoopDir
    }
    finally {
        Remove-Item -Path $installer -Force -ErrorAction SilentlyContinue
    }
}

# Ensure Scoop shims are available in the current session
$shimsDir = Join-Path $ScoopDir 'shims'
if ((Test-Path $shimsDir) -and ($env:PATH -split ';' -notcontains $shimsDir)) {
    $env:PATH = "$shimsDir;$env:PATH"
}
if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    throw "Scoop installation did not complete. Check the output above and ensure '$system32' is in your Windows PATH."
}

# 5. Add the official java bucket (requires Git for Windows, already installed)
$buckets = scoop bucket list
if ($buckets.Name -notcontains 'java') {
    scoop bucket add java
}

# 6. Install OpenJDK 27, Apache Maven, and Node.js LTS
scoop install java/openjdk27 maven nodejs-lts

# 7. Refresh environment variables in the current session
$env:SCOOP     = [Environment]::GetEnvironmentVariable('SCOOP', 'User')
$env:JAVA_HOME = [Environment]::GetEnvironmentVariable('JAVA_HOME', 'User')
$userPath      = [Environment]::GetEnvironmentVariable('PATH', 'User')
$machinePath   = [Environment]::GetEnvironmentVariable('PATH', 'Machine')
$env:PATH      = "$userPath;$machinePath"
if (($env:PATH -split ';') -notcontains $system32) {
    $env:PATH = "$env:PATH;$system32"
}

# 8. Verify installed tools
Write-Host "`n--- Verification ---" -ForegroundColor Cyan
Write-Host "SCOOP     = $env:SCOOP"
Write-Host "JAVA_HOME = $env:JAVA_HOME"
java -version
mvn -v
node -v
npm -v

# 9. Clean up Scoop download cache and old versions
scoop cache rm *
scoop cleanup *
