# Checks that Kopia has good, recent copies of the photos and container backups, then tells Healthchecks.io
# Setup: put the check's ping URL in ping-url.txt beside this script. Task Scheduler runs it every 2 hours
$dir    = $PSScriptRoot
$kopia  = "$env:LOCALAPPDATA\Programs\KopiaUI\resources\server\kopia.exe"
$config = "$env:APPDATA\kopia\repository.config"
$ping   = (Get-Content "$dir\ping-url.txt" -TotalCount 1).Trim()
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'

function Report($suffix, $text) {
  try { Invoke-RestMethod -Uri "$ping$suffix" -Method Post -Body $text -TimeoutSec 20 | Out-Null }
  catch { $text += " (couldn't reach Healthchecks.io)" }
  "$(Get-Date -Format 'yyyy-MM-dd HH:mm')  $text" | Set-Content "$dir\last-result.txt"
  exit
}

# Three tries, a minute apart, so a brief hiccup doesn't raise an alarm
$list = $null
foreach ($try in 1..3) {
  try {
    $out = & $kopia --config-file $config snapshot list --all --json 2>"$dir\kopia-error.txt"
    if ($LASTEXITCODE -eq 0) { $list = ($out -join "`n") | ConvertFrom-Json }
  } catch { "$_" | Set-Content "$dir\kopia-error.txt" }
  if ($list) { break }
  if ($try -lt 3) { Start-Sleep 60 }
}
if (-not $list) { Report '/fail' "PROBLEM: couldn't read the Kopia backups. Details are in kopia-error.txt" }

$snaps = foreach ($s in $list) {
  $end = $s.endTime
  if ($end -isnot [datetime]) { $end = [DateTimeOffset]::Parse(($end -replace '\.\d+', '')).UtcDateTime }
  [pscustomobject]@{ Path = $s.source.path; End = $end.ToUniversalTime()
                     Files = [int]$s.rootEntry.summ.files; Errors = [int]$s.rootEntry.summ.numFailed }
}
$bad = @(); $old = @(); $good = @()
foreach ($name in 'photos', 'backups') {
  $mine = @($snaps | Where-Object { $_.Path -match "[\\/]$name[\\/]?$" } | Sort-Object End -Descending)
  if ($mine.Count -eq 0) { $bad += "${name}: never backed up"; continue }
  $new   = $mine[0]
  $hours = [math]::Round(((Get-Date).ToUniversalTime() - $new.End).TotalHours, 1)
  $info  = "${name}: $($new.Files) files, $hours hours ago"
  if ($new.Errors -gt 0) { $bad += "$info, $($new.Errors) files couldn't be copied" }
  elseif ($mine.Count -gt 1 -and $new.Files -lt $mine[1].Files / 2) { $bad += "$info, down from $($mine[1].Files) files" }
  elseif ($hours -gt 24) { $old += $info }
  else { $good += $info }
}
if ($bad) { Report '/fail' "PROBLEM: $($bad -join ' | ')" }
# Late copies only wait: this PC may have just been turned on. Healthchecks raises the alarm if it goes on.
if ($old) { Report '/log' "WAITING: no copy in the last 24 hours. $($old -join ' | ')" }
Report '' "OK: $($good -join ' | ')"
