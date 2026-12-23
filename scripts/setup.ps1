# Prueft die Werkzeuge zum Entwickeln und installiert fehlende nach Rueckfrage.
# setup.bat -CheckOnly prueft nur.
param([switch]$CheckOnly)

function Update-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
        [Environment]::GetEnvironmentVariable('Path', 'User')
}

$tools = @(
    @{ Name = 'Git'; Command = 'git'; Id = 'Git.Git' }
    @{ Name = 'Node.js LTS'; Command = 'node'; Id = 'OpenJS.NodeJS.LTS' }
)

Write-Host 'GTO Trainer: Setup fuer Windows'
Write-Host 'Nur zum Entwickeln noetig. Zum Ueben reicht start.bat.'
Write-Host ''

$missing = 0
foreach ($tool in $tools) {
    if (-not (Get-Command $tool.Command -ErrorAction SilentlyContinue)) {
        Write-Host "[fehlt] $($tool.Name)" -ForegroundColor Yellow
        if (-not $CheckOnly) {
            if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
                Write-Host '        winget fehlt. Bitte "App-Installer" aus dem Microsoft Store installieren.'
            }
            elseif ((Read-Host "        $($tool.Name) jetzt installieren? (j/n)") -eq 'j') {
                winget install --id $tool.Id --exact --source winget
                Update-Path
            }
        }
    }
    if (Get-Command $tool.Command -ErrorAction SilentlyContinue) {
        Write-Host "[ok]    $($tool.Name): $(& $tool.Command --version)" -ForegroundColor Green
    }
    else { $missing++ }
}

Write-Host ''
Write-Host 'Grafikkarte (fuer Berechnungen, siehe PROJEKT.md Abschnitt 3):'
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader
}
else {
    Get-CimInstance Win32_VideoController | ForEach-Object { Write-Host "  $($_.Name)" }
    Write-Host '  Keine NVIDIA-Karte mit Treiber gefunden. Fuer die App ist das egal.'
}

Write-Host ''
if ($missing) { Write-Host "$missing Werkzeug(e) fehlen noch." -ForegroundColor Yellow; exit 1 }
Write-Host 'Alles bereit.' -ForegroundColor Green
exit 0
