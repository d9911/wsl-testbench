# Hidden helper of testbench.ps1 for a Linux without internet access: apt sends its
# requests here and Windows passes them on. It listens only on this computer, serves
# only the package servers of that Linux and stops together with testbench.ps1.
# apt still checks the signatures of everything that it receives.
param([int]$Owner, [string]$PortFile, [string]$Servers)
$ErrorActionPreference = 'Stop'

$serve = {
    param($Client, [string[]]$Allowed)
    $server = $null
    try {
        $client.ReceiveTimeout = 30000
        $in = $client.GetStream()
        $bytes = New-Object Collections.Generic.List[byte]
        while ($bytes.Count -lt 16384) {
            $value = $in.ReadByte()
            if ($value -lt 0) { return }
            $bytes.Add([byte]$value)
            $n = $bytes.Count
            if ($value -eq 10 -and $n -ge 4 -and $bytes[$n - 2] -eq 13 -and $bytes[$n - 3] -eq 10 -and $bytes[$n - 4] -eq 13) { break }
        }
        $lines = [Text.Encoding]::ASCII.GetString($bytes.ToArray()) -split "`r`n"
        $reply = { param($Status) $data = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 $Status`r`nContent-Length: 0`r`nConnection: close`r`n`r`n"); $in.Write($data, 0, $data.Length) }

        $tunnel = $lines[0] -match '^CONNECT ([^:/\s]+):(\d+) HTTP/1\.[01]$'
        if ($tunnel) { $name, $port = $Matches[1], $Matches[2] }
        elseif ($lines[0] -match '^(GET|HEAD) http://([^:/\s]+)(?::(\d+))?(/\S*) HTTP/1\.[01]$') {
            $method, $name, $path = $Matches[1], $Matches[2], $Matches[4]
            $port = if ($Matches[3]) { $Matches[3] } else { '80' }
        } else { & $reply '400 Bad Request'; return }
        if ("${name}:$port" -notin $Allowed) { & $reply '403 Forbidden'; return }

        $server = New-Object Net.Sockets.TcpClient
        if (-not $server.ConnectAsync($name, [int]$port).Wait(15000)) { & $reply '504 Gateway Timeout'; return }
        $server.ReceiveTimeout = 30000
        $out = $server.GetStream()
        if ($tunnel) {
            $data = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 Connected`r`n`r`n")
            $in.Write($data, 0, $data.Length)
            $null = [Threading.Tasks.Task]::WaitAny($in.CopyToAsync($out), $out.CopyToAsync($in))
        } else {
            $kept = $lines | Select-Object -Skip 1 | Where-Object { $_ -and $_ -notmatch '^(Proxy-|Connection:)' }
            $data = [Text.Encoding]::ASCII.GetBytes((@("$method $path HTTP/1.1") + $kept + 'Connection: close', '', '') -join "`r`n")
            $out.Write($data, 0, $data.Length)
            $out.CopyTo($in)
        }
    } catch {
        # apt repeats a broken download and reports it.
    } finally {
        if ($server) { $server.Close() }
        $client.Close()
    }
}

$allowed = $Servers -split ','
$listener = New-Object Net.Sockets.TcpListener ([Net.IPAddress]::Loopback), 0
$listener.Start()
[IO.File]::WriteAllText($PortFile, "$($listener.LocalEndpoint.Port)")
$pool = [RunspaceFactory]::CreateRunspacePool(1, 16)
$pool.Open()
while (Get-Process -Id $Owner -ErrorAction SilentlyContinue) {
    if (-not $listener.Pending()) { Start-Sleep -Milliseconds 30; continue }
    $worker = [PowerShell]::Create()
    $worker.RunspacePool = $pool
    $null = $worker.AddScript($serve.ToString()).AddArgument($listener.AcceptTcpClient()).AddArgument($allowed).BeginInvoke()
}
