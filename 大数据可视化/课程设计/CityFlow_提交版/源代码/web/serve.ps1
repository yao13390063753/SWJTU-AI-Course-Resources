param([int]$Port = 5178)

$ErrorActionPreference = "Stop"
$root = Join-Path $PSScriptRoot "dist"
$rootFull = [System.IO.Path]::GetFullPath($root)

if (-not (Test-Path -LiteralPath $rootFull)) {
    Write-Host "[CityFlow] dist folder not found: $rootFull"
    exit 1
}

$mime = @{
    ".html"  = "text/html; charset=utf-8"
    ".htm"   = "text/html; charset=utf-8"
    ".js"    = "text/javascript; charset=utf-8"
    ".mjs"   = "text/javascript; charset=utf-8"
    ".css"   = "text/css; charset=utf-8"
    ".json"  = "application/json; charset=utf-8"
    ".svg"   = "image/svg+xml"
    ".png"   = "image/png"
    ".jpg"   = "image/jpeg"
    ".jpeg"  = "image/jpeg"
    ".webp"  = "image/webp"
    ".ico"   = "image/x-icon"
    ".woff"  = "font/woff"
    ".woff2" = "font/woff2"
    ".ttf"   = "font/ttf"
    ".map"   = "application/json; charset=utf-8"
}

function Send-Bytes($stream, [string]$head, [byte[]]$body, [bool]$headOnly) {
    $hb = [System.Text.Encoding]::ASCII.GetBytes($head)
    $stream.Write($hb, 0, $hb.Length)
    if (-not $headOnly -and $body.Length -gt 0) {
        $stream.Write($body, 0, $body.Length)
    }
    $stream.Flush()
}

$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $Port)
$listener.Start()
Write-Host ""
Write-Host "  CityFlow is running:  http://127.0.0.1:$Port/"
Write-Host "  Component test page:  http://127.0.0.1:$Port/#/lab"
Write-Host ""
Write-Host "  Keep this window open while using the site."
Write-Host "  Close this window to stop the local server."
Write-Host ""

try {
    while ($true) {
        $client = $listener.AcceptTcpClient()
        try {
            $client.ReceiveTimeout = 5000
            $stream = $client.GetStream()
            $buffer = New-Object byte[] 8192
            $ms = New-Object System.IO.MemoryStream
            $headerEnd = $false

            while ($ms.Length -lt 65536 -and -not $headerEnd) {
                $read = $stream.Read($buffer, 0, $buffer.Length)
                if ($read -le 0) { break }
                $ms.Write($buffer, 0, $read)
                $probe = [System.Text.Encoding]::ASCII.GetString($ms.ToArray())
                if ($probe.Contains("`r`n`r`n")) { $headerEnd = $true }
            }

            $requestText = [System.Text.Encoding]::ASCII.GetString($ms.ToArray())
            $firstLine = ($requestText -split "`r`n")[0]
            $parts = $firstLine -split " "
            if ($parts.Length -lt 2) {
                $client.Close()
                continue
            }
            $method = $parts[0].ToUpperInvariant()
            $rawPath = $parts[1]
            $headOnly = ($method -eq "HEAD")
            if ($method -ne "GET" -and -not $headOnly) {
                $body = [System.Text.Encoding]::UTF8.GetBytes("Method Not Allowed")
                Send-Bytes $stream "HTTP/1.1 405 Method Not Allowed`r`nContent-Type: text/plain; charset=utf-8`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n" $body $false
                $client.Close()
                continue
            }

            $path = $rawPath.Split("?")[0]
            $path = [System.Uri]::UnescapeDataString($path)
            if ([string]::IsNullOrWhiteSpace($path) -or $path -eq "/") { $path = "/index.html" }
            $relative = $path.TrimStart("/").Replace("/", [System.IO.Path]::DirectorySeparatorChar)
            $full = [System.IO.Path]::GetFullPath((Join-Path $rootFull $relative))

            if (-not $full.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
                $body = [System.Text.Encoding]::UTF8.GetBytes("Forbidden")
                Send-Bytes $stream "HTTP/1.1 403 Forbidden`r`nContent-Type: text/plain; charset=utf-8`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n" $body $false
                $client.Close()
                continue
            }

            if (Test-Path -LiteralPath $full -PathType Container) {
                $full = Join-Path $full "index.html"
            }

            if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
                $body = [System.Text.Encoding]::UTF8.GetBytes("Not Found: $path")
                Send-Bytes $stream "HTTP/1.1 404 Not Found`r`nContent-Type: text/plain; charset=utf-8`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n" $body $false
                $client.Close()
                continue
            }

            $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
            $ctype = $mime[$ext]
            if (-not $ctype) { $ctype = "application/octet-stream" }
            $bytes = [System.IO.File]::ReadAllBytes($full)
            $head = "HTTP/1.1 200 OK`r`nContent-Type: $ctype`r`nContent-Length: $($bytes.Length)`r`nCache-Control: no-cache`r`nConnection: close`r`n`r`n"
            Send-Bytes $stream $head $bytes $headOnly
        }
        catch {
            # Keep serving other requests even if one client disconnects.
        }
        finally {
            try { $client.Close() } catch { }
        }
    }
}
finally {
    $listener.Stop()
}
