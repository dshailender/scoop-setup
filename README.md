# Windows Dev Environment Setup with Scoop

Sets up **Scoop** inside `%USERPROFILE%\Programs\scoop` along with **OpenJDK 27**, **Apache Maven**, and **Node.js LTS** for Windows using **PowerShell 7.7.0**.

> **Prerequisites:** Windows with PowerShell 7.7.0, Git for Windows, and 7-Zip installed. Run in a **standard (non-elevated)** PowerShell session.

## Option 1: Copy-Paste PowerShell Command Block

Paste this directly into PowerShell 7.7.0:

```powershell
$ProgramsDir = Join-Path $env:USERPROFILE 'Programs'
$ScoopDir    = Join-Path $ProgramsDir 'scoop'
New-Item -ItemType Directory -Path $ProgramsDir -Force | Out-Null

Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    $installer = Join-Path $env:TEMP 'scoop-install.ps1'
    Invoke-RestMethod -Uri 'https://get.scoop.sh' -OutFile $installer
    & $installer -ScoopDir $ScoopDir
    Remove-Item $installer -Force -ErrorAction SilentlyContinue
}

scoop bucket add java
scoop install java/openjdk27 maven nodejs-lts
scoop cache rm *
scoop cleanup *
```

## Option 2: Run the Setup Script

If your execution policy is already `RemoteSigned` (or more permissive):

```powershell
.\setup-dev-env.ps1
```

If your execution policy is still `Restricted`, launch it with a one-time bypass (the script itself will set `RemoteSigned` for `CurrentUser`):

```powershell
pwsh -ExecutionPolicy Bypass -File .\setup-dev-env.ps1
```

## What Gets Configured

| Item | Scoop Package / Location | Notes |
| --- | --- | --- |
| Scoop root | `%USERPROFILE%\Programs\scoop` | Sets `SCOOP` user environment variable |
| Java 27 OpenJDK | `java/openjdk27` | Sets `JAVA_HOME` and adds `java` to `PATH` |
| Apache Maven | `maven` | Adds `mvn` to `PATH` |
| Node.js LTS | `nodejs-lts` | Adds `node` and `npm` to `PATH` |

## Verification

Open a new PowerShell 7.7.0 window and run:

```powershell
$env:SCOOP
$env:JAVA_HOME
java -version
mvn -v
node -v
npm -v
```
