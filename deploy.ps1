# Deploy the static app straight to the GCP VM over SSH.
# No GitHub Actions / billing needed. Usage:  .\deploy.ps1
$ErrorActionPreference = "Stop"

$Key   = "$env:USERPROFILE\.ssh\packet_deploy"
$Target = "hesam@35.202.156.138"
$Root  = "/var/www/label-scanner/"
$Files = @("index.html", "manifest.json", "sw.js", "icons")
$Dest  = "${Target}:${Root}"

Write-Host "Deploying $($Files -join ', ') -> $Dest"
scp -i $Key -o StrictHostKeyChecking=no -r $Files $Dest
if ($LASTEXITCODE -ne 0) { throw "scp failed (exit $LASTEXITCODE)" }

Write-Host "Done -> https://packet.droplab.co" -ForegroundColor Green
