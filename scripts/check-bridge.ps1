#requires -Version 5.1
<#
.SYNOPSIS
Checks the local Packet Tracer MCP bridge prerequisites.

.DESCRIPTION
Verifies uvx, the MCP Control Center extension, the bridge token, and whether
the bridge is listening on 54321 (39400 is reported only when the HTTP
transport is used). Read-only: prints a report and sets the exit code
(0 = core checks passed, 1 = something needs attention).

.EXAMPLE
.\scripts\check-bridge.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'SilentlyContinue'
$script:failed = $false

function Write-Check {
    param(
        [string]$Label,
        [bool]$Ok,
        [string]$Detail
    )

    if ($Ok) {
        Write-Host ('[ OK ] {0}: {1}' -f $Label, $Detail)
    }
    else {
        Write-Host ('[FAIL] {0}: {1}' -f $Label, $Detail)
        $script:failed = $true
    }
}

function Test-TcpPort {
    param(
        [string]$Target,
        [int]$Port,
        [int]$TimeoutMs = 1500
    )

    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $async = $client.BeginConnect($Target, $Port, $null, $null)
        $ok = $async.AsyncWaitHandle.WaitOne($TimeoutMs)
        if (-not $ok) { return $false }
        $client.EndConnect($async)
        return $true
    }
    catch {
        return $false
    }
    finally {
        $client.Close()
    }
}

Write-Host 'Packet Tracer MCP bridge check'
Write-Host '--------------------------------'

# 1. uvx
$uvx = Get-Command uvx.exe -ErrorAction SilentlyContinue
$uvxPath = if ($uvx) { $uvx.Source } else { Join-Path $env:USERPROFILE '.local\bin\uvx.exe' }
Write-Check -Label 'uvx' -Ok (Test-Path -LiteralPath $uvxPath) -Detail $uvxPath

# 2. Packet Tracer and the extension
$pt = Get-ChildItem 'C:\Program Files' -Directory -Filter 'Cisco Packet Tracer*' -ErrorAction SilentlyContinue |
    Sort-Object Name |
    Select-Object -Last 1

if ($pt) {
    $ext = Get-ChildItem (Join-Path $pt.FullName 'extensions') -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match 'MCP' } |
        Select-Object -First 1

    $pts = if ($ext) {
        Get-ChildItem $ext.FullName -Filter '*.pts' -ErrorAction SilentlyContinue | Select-Object -First 1
    }
    else {
        $null
    }

    Write-Check -Label 'Packet Tracer' -Ok $true -Detail $pt.Name
    Write-Check -Label 'MCP extension' -Ok ([bool]$pts) -Detail $(if ($pts) { $pts.FullName } else { 'not found in extensions folder' })
}
else {
    Write-Check -Label 'Packet Tracer' -Ok $false -Detail 'Cisco Packet Tracer not found in C:\Program Files'
    Write-Check -Label 'MCP extension' -Ok $false -Detail 'skipped'
}

# 3. Packet Tracer process
$running = Get-Process PacketTracer -ErrorAction SilentlyContinue
Write-Check -Label 'PT running' -Ok ([bool]$running) -Detail $(if ($running) { 'yes' } else { 'open Packet Tracer and the MCP BUILDER window' })

# 4. Bridge token
$tokenPath = Join-Path $env:LOCALAPPDATA 'packet-tracer-mcp\bridge_token'
Write-Check -Label 'bridge token' -Ok (Test-Path -LiteralPath $tokenPath) -Detail $(if (Test-Path -LiteralPath $tokenPath) { 'present (not printed)' } else { 'start the MCP server once' })

# 5. Ports
# 54321 is the only required port for stdio clients (opencode, Claude Code,
# Codex). 39400 exists only in the server's streamable-HTTP transport, so it is
# reported as information, not as a failure.
$bridgePort = Test-TcpPort -Target '127.0.0.1' -Port 54321
$mcpPort = Test-TcpPort -Target '127.0.0.1' -Port 39400
Write-Check -Label 'port 54321' -Ok $bridgePort -Detail $(if ($bridgePort) { 'listening' } else { 'HTTP bridge offline' })
if ($mcpPort) {
    Write-Host '[INFO] port 39400: listening (HTTP transport)'
}
else {
    Write-Host '[INFO] port 39400: closed (normal for stdio clients)'
}

# 6. Bridge response (401 = up and token-protected)
$bridgeDetail = 'no response'
if ($bridgePort) {
    try {
        $response = Invoke-WebRequest -Uri 'http://127.0.0.1:54321/' -UseBasicParsing -TimeoutSec 3
        $bridgeDetail = 'HTTP ' + [int]$response.StatusCode
    }
    catch {
        if ($_.Exception.Response) {
            $bridgeDetail = 'HTTP ' + [int]$_.Exception.Response.StatusCode
        }
        else {
            $bridgeDetail = 'connection failed'
        }
    }
}
Write-Check -Label 'bridge auth' -Ok ($bridgeDetail -match '^HTTP (200|401|403|404)$') -Detail $bridgeDetail

Write-Host '--------------------------------'
if ($script:failed) {
    Write-Host 'Result: something is not ready. See docs/panduan-instalasi.md (Troubleshooting).'
    exit 1
}

Write-Host 'Result: bridge looks ready. Ask the agent to call pt_bridge_status.'
exit 0
