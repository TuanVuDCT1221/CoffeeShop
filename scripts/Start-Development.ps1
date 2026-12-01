$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
Set-Location -LiteralPath $projectRoot
if (!(Test-Path -LiteralPath '.env')) {
    $rootSecret = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
    $appSecret = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
    "MYSQL_ROOT_PASSWORD=$rootSecret`nMYSQL_APP_PASSWORD=$appSecret" | Set-Content -LiteralPath '.env' -Encoding utf8
}
$secrets = @{}
Get-Content -LiteralPath '.env' | ForEach-Object {
    if ($_ -match '^([A-Z_]+)=(.+)$') { $secrets[$Matches[1]] = $Matches[2] }
}
if (!$secrets['MYSQL_APP_PASSWORD']) { throw 'MYSQL_APP_PASSWORD is missing in .env.' }
$localPath = 'src/CoffeeShop.Api/appsettings.Local.json'
if (!(Test-Path -LiteralPath $localPath)) {
    @{ ConnectionStrings = @{ CoffeeShop = "Server=localhost;Port=3307;Database=coffee_shop_webapi;User ID=coffee_app;Password=$($secrets['MYSQL_APP_PASSWORD']);SslMode=Preferred;Connection Timeout=5;Default Command Timeout=15;" } } |
        ConvertTo-Json | Set-Content -LiteralPath $localPath -Encoding utf8
}
docker compose up -d --wait
if ($LASTEXITCODE) { throw 'Database did not become healthy. Check Docker Desktop and docker compose logs db.' }
dotnet restore CoffeeShop.sln
if ($LASTEXITCODE) { throw 'Restore failed.' }
$previousTestConnection = $env:COFFEESHOP_TEST_CONNECTION
try {
    $env:COFFEESHOP_TEST_CONNECTION = (Get-Content -Raw -LiteralPath $localPath | ConvertFrom-Json).ConnectionStrings.CoffeeShop
    dotnet test CoffeeShop.sln --no-restore -m:1
    if ($LASTEXITCODE) { throw 'Tests failed.' }
} finally { $env:COFFEESHOP_TEST_CONNECTION = $previousTestConnection }
Write-Host 'Ready. Open CoffeeShop.sln in Visual Studio; set CoffeeShop.Api as startup project.'
