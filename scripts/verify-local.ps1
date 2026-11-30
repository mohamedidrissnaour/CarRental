# Run from any directory after mvn clean verify. No service is left running.
param([ValidateSet('All','Autonomous','Integrated')][string]$Mode = 'All')

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
$names = @('discovery','config','gateway','fleet','booking','payment')
$ports = @{ discovery=8761; config=8888; gateway=8080; fleet=8081; booking=8082; payment=8083 }
$business = @('fleet','booking','payment')
$required = if ($Mode -eq 'Autonomous') { $business } else { $names }
$java = (Get-Command java -CommandType Application).Source
foreach ($name in $required) {
    $dir = Join-Path $root "backend/$name-service/target"
    $jar = @(Get-ChildItem -LiteralPath $dir -Filter "$name-service-*.jar" -File -ErrorAction SilentlyContinue |
        Where-Object Name -NotMatch '-(sources|javadoc|tests)\.jar$')
    if ($jar.Count -ne 1) { throw "JAR de $name-service absent ou ambigu. Lancez mvn clean verify." }
    Set-Variable -Name "jar_$name" -Value $jar[0].FullName
}
$used = [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners() |
    Where-Object { $_.Port -in @($required | ForEach-Object { $ports[$_] }) }
if ($used) { throw "Ports déjà occupés : $($used.Port -join ', '). Aucun port modifié." }

$logs = Join-Path $root ('.local/smoke/' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
$null = New-Item -ItemType Directory -Path $logs -Force
$running = [Collections.Generic.List[Diagnostics.Process]]::new()

function Start-ServiceJar([string]$Name, [string]$Profiles, [string]$Label) {
    $jarFile = Get-Variable -Name "jar_$Name" -ValueOnly
    $options = @('-Xms48m','-Xmx288m','-XX:ActiveProcessorCount=2','-jar', ('"' + $jarFile + '"'))
    if ($Profiles) { $options += "--spring.profiles.active=$Profiles" }
    $process = Start-Process -FilePath $java -ArgumentList $options -WorkingDirectory $root -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $logs "$Label-$Name.log") -RedirectStandardError (Join-Path $logs "$Label-$Name.err")
    $running.Add($process)
    return $process
}

function Stop-ServiceJar([Diagnostics.Process]$Process) {
    $Process.Refresh()
    if (-not $Process.HasExited) {
        Stop-Process -Id $Process.Id -Force -ErrorAction SilentlyContinue
        if (-not $Process.WaitForExit(12000)) { throw "Arrêt incomplet du processus $($Process.Id)." }
    }
    $null = $running.Remove($Process)
    $Process.Dispose()
}

function Wait-Check([string]$Label, [scriptblock]$Check, [Diagnostics.Process]$Process) {
    $watch = [Diagnostics.Stopwatch]::StartNew()
    $last = $null
    do {
        if ($Process -and $Process.HasExited) { throw "$Label : Java s'est arrêté (code $($Process.ExitCode))." }
        try {
            if (& $Check) { Write-Host "OK  $Label"; return }
        } catch {
            $last = $_.Exception.Message
        }
        Start-Sleep -Milliseconds 750
    } while ($watch.Elapsed.TotalSeconds -lt 100)
    throw "$Label : délai d'attente dépassé. $last"
}

function Request-Json([string]$Url) {
    Invoke-RestMethod -Uri $Url -TimeoutSec 4 -Headers @{ Accept='application/json' }
}

function Wait-Health([string]$Name, [string]$Label, [Diagnostics.Process]$Process) {
    $uri = "http://127.0.0.1:$($ports[$Name])/actuator/health"
    Wait-Check "$Label $Name /actuator/health = UP" { (Request-Json $uri).status -eq 'UP' } $Process
}

try {
    if ($Mode -in 'All','Autonomous') {
        foreach ($name in $business) {
            $process = Start-ServiceJar $name '' 'local'
            Wait-Health $name 'autonome' $process
            $uri = "http://127.0.0.1:$($ports[$name])/h2-console/"
            $page = Invoke-WebRequest -Uri $uri -TimeoutSec 6 -UseBasicParsing
            if ($page.StatusCode -ne 200 -or $page.Content -notmatch 'H2') { throw "Console H2 indisponible pour $name." }
            $log = Get-Content -LiteralPath (Join-Path $logs "local-$name.log") -Raw
            if ($log -notmatch "jdbc:h2:mem:$name-db") { throw "La base H2 attendue $name-db n'apparaît pas dans les logs." }
            Write-Host "OK  autonome $name : console H2 et jdbc:h2:mem:$name-db"
            Stop-ServiceJar $process
        }
    }
    if ($Mode -in 'All','Integrated') {
        $discovery = Start-ServiceJar 'discovery' '' 'integrated'
        Wait-Health 'discovery' 'intégré' $discovery
        $config = Start-ServiceJar 'config' '' 'integrated'
        Wait-Health 'config' 'intégré' $config
        foreach ($name in $business) {
            $envResponse = Request-Json "http://127.0.0.1:8888/$name-service/integrated"
            $database = @($envResponse.propertySources | ForEach-Object { $_.source.'spring.datasource.url' })
            if ("jdbc:h2:mem:$name-db" -notin $database) { throw "Config Server ne fournit pas $name-db." }
            Write-Host "OK  Config Server fournit $name-db"
        }
        $apps = @{}
        foreach ($name in $business) { $apps[$name] = Start-ServiceJar $name 'integrated' 'integrated' }
        foreach ($name in $business) { Wait-Health $name 'intégré' $apps[$name] }
        $gateway = Start-ServiceJar 'gateway' '' 'integrated'
        Wait-Health 'gateway' 'intégré' $gateway
        $eurekaUri = 'http://127.0.0.1:8761/eureka/apps'
        Wait-Check 'Eureka : FLEET, BOOKING, PAYMENT et GATEWAY enregistrés UP' {
            $registered = @((Request-Json $eurekaUri).applications.application |
                Where-Object { 'UP' -in $_.instance.status } | ForEach-Object name)
            @($names | Where-Object { $_ -in 'fleet','booking','payment','gateway' -and "$($_.ToUpperInvariant())-SERVICE" -notin $registered }).Count -eq 0
        } $gateway

        $probe = 'http://127.0.0.1:8080/__local/health'
        try {
            $null = Request-Json "$probe/fleet"
            throw 'La route technique est ouverte sans local-smoke.'
        } catch {
            if (-not $_.Exception.Response -or [int]$_.Exception.Response.StatusCode -ne 404) { throw }
        }
        Write-Host 'OK  Gateway sans local-smoke : route technique renvoie 404'
        Stop-ServiceJar $gateway

        $gateway = Start-ServiceJar 'gateway' 'integrated,local-smoke' 'probe'
        Wait-Health 'gateway' 'local-smoke' $gateway
        foreach ($name in $business) {
            $uri = "$probe/$name"
            Wait-Check "Gateway -> $name via Eureka : health = UP" { (Request-Json $uri).status -eq 'UP' } $gateway
        }
    }
} catch {
    foreach ($file in Get-ChildItem -LiteralPath $logs -File | Where-Object Length -gt 0) {
        Write-Host "=== $($file.Name) ==="
        Get-Content -LiteralPath $file.FullName -Tail 16
    }
    throw
} finally {
    foreach ($process in @($running.ToArray())) { Stop-ServiceJar $process }
    Write-Host "Journaux : $logs"
}
