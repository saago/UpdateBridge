<#
.SYNOPSIS
  Checks that this PC can reach the Dell, HP, ASUS and Lenovo support/download hosts UpdateBridge uses.

.DESCRIPTION
  Uses only built-in Windows PowerShell (5.1 or later). Nothing is installed or changed.
  For each address it looks up the name (DNS), opens an HTTPS connection through the same
  proxy Windows uses, and asks for the first byte of the file. It prints PASS or FAIL per
  address and saves the same report to vendor-access-result.txt next to this script.

  Run it on the internet-side PC, from a normal PowerShell window:
      powershell -ExecutionPolicy Bypass -File .\check_vendor_access.ps1
  With a specific proxy:
      powershell -ExecutionPolicy Bypass -File .\check_vendor_access.ps1 -Proxy http://proxy:8080

.NOTES
  Exit code 0 = everything reachable, 1 = at least one FAIL.
#>
param(
    [string]$Proxy = "",
    [int]$TimeoutSeconds = 60
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls11 -bor [Net.SecurityProtocolType]::Tls

# What UpdateBridge uses (see driversync\config.py, DEFAULT_SOURCES).
# Need = $true: the file must come back. Need = $false: any answer from the host shows it is reachable.
$checks = @(
    @{ Name = "Dell laptop/desktop catalog";   Url = "https://downloads.dell.com/catalog/CatalogPC.cab";   Need = $true },
    @{ Name = "Dell server catalog";           Url = "https://downloads.dell.com/catalog/Catalog.cab";     Need = $true },
    @{ Name = "HP model list";                 Url = "https://hpia.hpcloud.hp.com/ref/platformList.cab";   Need = $true },
    @{ Name = "HP SoftPaq download host";      Url = "https://ftp.hp.com/pub/softpaq/";                    Need = $false },
    @{ Name = "ASUS support API";              Url = "https://www.asus.com/support/api/product.asmx/GetPDLine?website=global"; Need = $true },
    @{ Name = "ASUS package host";             Url = "https://dlcdnets.asus.com/";                          Need = $false },
    @{ Name = "Lenovo product list";           Url = "https://pcsupport.lenovo.com/api/products/us/en.js"; Need = $true },
    @{ Name = "Lenovo package host";           Url = "https://download.lenovo.com/";                        Need = $false }
)

$lines = New-Object System.Collections.Generic.List[string]
function Say([string]$text, [string]$color = "Gray") {
    Write-Host $text -ForegroundColor $color
    $lines.Add($text)
}

Say ("UpdateBridge vendor access check   {0}   computer {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm"), $env:COMPUTERNAME)
Say ("PowerShell {0}" -f $PSVersionTable.PSVersion)
Say ""

$failed = 0
foreach ($c in $checks) {
    $uri = [Uri]$c.Url
    $status = ""
    $detail = ""
    $ok = $false

    # 1. DNS
    try {
        $ips = [Net.Dns]::GetHostAddresses($uri.Host) | Select-Object -First 2 | ForEach-Object { $_.IPAddressToString }
        $dns = "DNS ok (" + ($ips -join ", ") + ")"
    } catch {
        $dns = "DNS failed (fine if a proxy does the lookups)"
    }

    # 2. HTTPS through the Windows proxy (or -Proxy), asking for the first byte only.
    try {
        $req = [Net.HttpWebRequest]::Create($uri)
        $req.Method = "GET"
        $req.AddRange(0, 0)
        $req.Timeout = $TimeoutSeconds * 1000
        $req.ReadWriteTimeout = $TimeoutSeconds * 1000
        $req.UserAgent = "UpdateBridge-access-check"
        $req.AllowAutoRedirect = $true
        if ($Proxy) {
            $p = New-Object Net.WebProxy($Proxy)
            $p.UseDefaultCredentials = $true
            $req.Proxy = $p
        } else {
            $req.Proxy = [Net.WebRequest]::GetSystemWebProxy()
            $req.Proxy.Credentials = [Net.CredentialCache]::DefaultNetworkCredentials
        }
        $via = $req.Proxy.GetProxy($uri)
        $proxyText = if ($via -and $via.AbsoluteUri -ne $uri.AbsoluteUri) { "via proxy " + $via.Authority } else { "direct" }
        $resp = $req.GetResponse()
        $code = [int]$resp.StatusCode
        $size = ""
        $cr = $resp.Headers["Content-Range"]
        if ($cr -and $cr -match "/(\d+)$") { $size = ", file size {0:N1} MB" -f ([double]$Matches[1] / 1MB) }
        $resp.Close()
        $status = "HTTP $code"
        $detail = "$proxyText$size"
        $ok = $true
    } catch {
        # .NET errors from a method call arrive wrapped; find the WebException inside.
        $we = $_.Exception
        while ($we -and -not ($we -is [Net.WebException])) { $we = $we.InnerException }
        if (-not $we) {
            $status = "error"
            $detail = $_.Exception.Message
        } elseif ($we.Response) {
            $code = [int]$we.Response.StatusCode
            $we.Response.Close()
            $status = "HTTP $code"
            if ($code -eq 407) {
                $detail = "the proxy asks for a sign-in UpdateBridge can't give; ask for these hosts to be allowed"
            } elseif (-not $c.Need -and $code -lt 500) {
                $ok = $true
                $detail = "host answered (this address isn't a file, so a $code is fine)"
            } else {
                $detail = "blocked or not found; if it's 403, the web filter may be blocking it"
            }
        } else {
            $status = "no connection"
            $detail = $we.Status.ToString() + ": " + $we.Message
        }
    }

    if ($ok) {
        Say ("PASS  {0,-30} {1}" -f $c.Name, $c.Url) "Green"
    } else {
        $failed++
        Say ("FAIL  {0,-30} {1}" -f $c.Name, $c.Url) "Red"
    }
    Say ("      {0}; {1}; {2}" -f $dns, $status, $detail)
}

Say ""
if ($failed -eq 0) {
    Say "All vendor addresses are reachable. UpdateBridge should be able to download." "Green"
} else {
    Say "$failed address(es) failed. Ask for these hosts to be allowed over HTTPS (port 443):" "Yellow"
    Say "  downloads.dell.com   hpia.hpcloud.hp.com   ftp.hp.com   www.asus.com   dlcdnets.asus.com" "Yellow"
    Say "  pcsupport.lenovo.com   download.lenovo.com" "Yellow"
}

$here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$out = Join-Path $here "vendor-access-result.txt"
try {
    $lines | Set-Content -Path $out -Encoding UTF8
    Write-Host "Saved to $out"
} catch {
    Write-Host "Couldn't save the report: $($_.Exception.Message)"
}
exit ([int]($failed -gt 0))
