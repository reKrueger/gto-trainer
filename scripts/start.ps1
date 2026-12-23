# Startet die App lokal. Nur von diesem PC erreichbar, keine Installation noetig.
param([int]$Port = 8080, [switch]$NoBrowser)
$ErrorActionPreference = 'Stop'

$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..')).TrimEnd('\') + '\'
$types = @{
    '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'
    '.css' = 'text/css; charset=utf-8'; '.json' = 'application/json; charset=utf-8'
    '.webmanifest' = 'application/manifest+json'; '.svg' = 'image/svg+xml'
    '.png' = 'image/png'; '.gz' = 'application/gzip'
}

$listener = New-Object Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
try { $listener.Start() }
catch {
    Write-Host "Port $Port ist nicht verfuegbar. Laeuft die App schon? Sonst: start.bat -Port 8090" -ForegroundColor Red
    exit 1
}

Write-Host "GTO Trainer laeuft: http://localhost:$Port/"
Write-Host 'Beenden: Fenster schliessen oder Strg+C'
if (-not $NoBrowser) { Start-Process "http://localhost:$Port/" }

try {
    while ($listener.IsListening) {
        # Kurz warten statt blockieren, damit Strg+C funktioniert
        $task = $listener.GetContextAsync()
        while (-not $task.Wait(250)) { }
        $context = $task.Result
        $response = $context.Response
        try {
            $relative = [Uri]::UnescapeDataString($context.Request.Url.AbsolutePath).TrimStart('/')
            if ($relative -eq '') { $relative = 'index.html' }
            $file = [IO.Path]::GetFullPath((Join-Path $root $relative))
            $type = $types[[IO.Path]::GetExtension($file).ToLower()]
            $inside = $file.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)
            if ($inside -and $type -and [IO.File]::Exists($file)) {
                $bytes = [IO.File]::ReadAllBytes($file)
                $response.ContentType = $type
                $response.Headers.Add('Cache-Control', 'no-cache')
                $response.ContentLength64 = $bytes.Length
                if ($context.Request.HttpMethod -ne 'HEAD') {
                    $response.OutputStream.Write($bytes, 0, $bytes.Length)
                }
            }
            else { $response.StatusCode = 404 }
        }
        catch { Write-Host "Anfrage abgebrochen: $($_.Exception.Message)" }
        finally { try { $response.Close() } catch { } }
    }
}
finally { $listener.Close() }
