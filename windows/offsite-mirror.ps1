# Mirrors the Kopia backups into OneDrive, then tells Healthchecks.io
# Setup: put the check's ping URL in ping-url.txt beside this script. Task Scheduler runs it every 12 hours
$dir    = $PSScriptRoot
$kopia  = "$env:LOCALAPPDATA\Programs\KopiaUI\resources\server\kopia.exe"
$config = "$env:APPDATA\kopia\repository.config"
$dest   = "$env:OneDriveConsumer\Homelab-Offsite"
$spare  = 30GB    # always leave this much free on the drive
$ping   = (Get-Content "$dir\ping-url.txt" -TotalCount 1).Trim()
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'

function Note($text) { "$(Get-Date -Format 'yyyy-MM-dd HH:mm')  $text" | Set-Content "$dir\last-result.txt" }
function Report($suffix, $text) {
  try { Invoke-RestMethod -Uri "$ping$suffix" -Method Post -Body $text -TimeoutSec 20 | Out-Null }
  catch { $text += " (couldn't reach Healthchecks.io)" }
  Note $text
  exit
}
function Size($files) { [double]($files | Measure-Object Length -Sum).Sum }
function GB($bytes) { '{0:N1} GB' -f ($bytes / 1GB) }

# ---- is it safe to copy? ----
if (-not $env:OneDriveConsumer) { Report '/fail' "PROBLEM: no personal OneDrive account is signed in on this PC" }
if (-not (Get-Process OneDrive -ErrorAction SilentlyContinue)) { Report '/fail' "PROBLEM: OneDrive isn't running" }
$src = (Get-Content $config -Raw | ConvertFrom-Json).storage.config.path
if (-not $src -or -not (Test-Path "$src\kopia.repository.f")) { Report '/fail' "PROBLEM: can't find the Kopia backups on this PC" }
New-Item -ItemType Directory -Force $dest | Out-Null
$from = Size (Get-ChildItem $src -Recurse -File -Force)
$have = Size (Get-ChildItem $dest -Recurse -File -Force)
if ($from -lt $have / 2) { Report '/fail' "PROBLEM: the Kopia backups shrank from $(GB $have) to $(GB $from), so the OneDrive copy was left alone" }
$free = (Get-PSDrive $dest.Substring(0, 1)).Free
$need = [math]::Max(0.0, $from - $have)
if ($free - $need -lt $spare) { Report '/fail' "PROBLEM: not enough free space. $(GB $need) to copy, $(GB $free) free" }

# ---- copy what's new, and remove what Kopia itself has already removed ----
Note "COPYING: about $(GB $need) to go. This file changes when it finishes."
$done = $false
foreach ($try in 1..3) {
  try {
    & $kopia --config-file $config repository sync-to filesystem --path $dest --delete 2>"$dir\kopia-output.txt" | Out-Null
    if ($LASTEXITCODE -eq 0) { $done = $true }
  } catch { "$_" | Set-Content "$dir\kopia-output.txt" }
  if ($done) { break }
  if ($try -lt 3) { Start-Sleep 60 }
}
if (-not $done) { Report '/fail' "PROBLEM: the copy failed. Details are in kopia-output.txt" }

# ---- let OneDrive clear each local copy once it has uploaded it, and see what's still waiting ----
attrib.exe -P +U "$dest\*" /S /D
$all   = Get-ChildItem $dest -Recurse -File -Force
$here  = @($all | Where-Object { -not ([int]$_.Attributes -band 0x401000) })     # not "online-only" yet
$stuck = @($here | Where-Object { $_.CreationTime -lt (Get-Date).AddDays(-3) -and $_.LastWriteTime -lt (Get-Date).AddDays(-3) })
if ((Size $stuck) -gt 100MB) { Report '/fail' "PROBLEM: $(GB (Size $stuck)) has been waiting to upload for over 3 days. Check the OneDrive icon" }
Report '' "OK: $(GB (Size $all)) in the OneDrive folder, $(GB (Size $here)) not confirmed as uploaded yet"
