# Ordered startup: starts the apps from config.json one by one, with a pause after each.
# Config: config.json next to this script (copy config.example.json). Paths may use %ENV% variables.
$ErrorActionPreference = 'SilentlyContinue'
$log = Join-Path $PSScriptRoot 'start.log'
$cfgFile = Join-Path $PSScriptRoot 'config.json'
if (-not (Test-Path $cfgFile)) { Add-Content $log "$(Get-Date -f s) config.json not found, copy config.example.json"; exit 1 }
$cfg = Get-Content $cfgFile -Raw | ConvertFrom-Json

Start-Sleep ([int]$cfg.initialDelaySeconds)
foreach ($app in $cfg.apps) {
  $exe = [Environment]::ExpandEnvironmentVariables($app.path)
  if (-not (Test-Path $exe)) { Add-Content $log "$(Get-Date -f s) missing $exe"; continue }
  if (-not (Get-Process $app.process -ErrorAction SilentlyContinue)) {
    if ($app.args) { Start-Process $exe -ArgumentList $app.args } else { Start-Process $exe }
    Add-Content $log "$(Get-Date -f s) started $($app.name)"
  }
  Start-Sleep ([int]$app.waitSeconds)
  # optional: wait until a local TCP port listens (for example a proxy client) before the next app
  if ($app.waitForPort) {
    for ($i = 0; $i -lt 30 -and -not (Get-NetTCPConnection -LocalPort ([int]$app.waitForPort) -State Listen); $i++) { Start-Sleep 1 }
  }
}
