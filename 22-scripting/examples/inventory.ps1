$ErrorActionPreference = 'Stop'
$os = Get-CimInstance Win32_OperatingSystem
[pscustomobject]@{
    Computer = $env:COMPUTERNAME
    OS = $os.Caption
    LastBoot = $os.LastBootUpTime
    FreeMemoryMiB = [math]::Round($os.FreePhysicalMemory / 1024, 1)
} | ConvertTo-Json
