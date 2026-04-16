# Quick HTTP probe after services start.
# Usage: .\scripts\Verify-GatewayErrors.ps1
# Optional: set GATEWAY_URL (default http://127.0.0.1:8000)

$ErrorActionPreference = "Continue"
$base = if ($env:GATEWAY_URL) { $env:GATEWAY_URL.TrimEnd('/') } else { "http://127.0.0.1:8000" }

function Invoke-Json($method, $url, $bodyHash) {
    $json = if ($null -ne $bodyHash) { $bodyHash | ConvertTo-Json -Compress } else { $null }
    try {
        if ($null -ne $json) {
            $r = Invoke-WebRequest -Uri $url -Method $method -Body $json -ContentType "application/json; charset=utf-8" -UseBasicParsing
        } else {
            $r = Invoke-WebRequest -Uri $url -Method $method -UseBasicParsing
        }
        Write-Host ("{0} {1} -> HTTP {2}" -f $method, $url, [int]$r.StatusCode) -ForegroundColor Yellow
        return
    } catch {
        $resp = $_.Exception.Response
        if ($resp) {
            $code = [int]$resp.StatusCode
            Write-Host ("{0} {1} -> HTTP {2}" -f $method, $url, $code) -ForegroundColor Yellow
        } else {
            Write-Host ("{0} {1} -> Failed: {2}" -f $method, $url, $_.Exception.Message) -ForegroundColor Red
        }
    }
}

Write-Host "== Probe $base ==" -ForegroundColor Cyan
Invoke-Json POST "$base/api/auth/login" @{ username = "admin"; password = "wrong-password" }
Invoke-Json POST "$base/api/auth/refresh" @{ refreshToken = "" }
Invoke-Json GET "$base/api/user/v1/demo/business/402" $null
Write-Host "Done." -ForegroundColor Green
