param([string]$MySqlBin='C:/Program Files/MySQL/MySQL Server 8.0/bin')
$ErrorActionPreference='Stop'
$repoRoot=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$apiDir=Join-Path $repoRoot 'src/CoffeeShop.Api'
$config=Get-Content -LiteralPath (Join-Path $apiDir 'appsettings.Local.json') -Raw | ConvertFrom-Json
$connection=[System.Data.Common.DbConnectionStringBuilder]::new()
$connection.set_ConnectionString([string]$config.ConnectionStrings.CoffeeShop)
$exportDatabase='coffee_shop_export_'+[guid]::NewGuid().ToString('N')
$workDir=Join-Path $repoRoot ('tmp/'+$exportDatabase)
New-Item -ItemType Directory -Path $workDir -Force | Out-Null
$rawDump=Join-Path $env:TEMP ($exportDatabase+'.sql')
$mysql=Join-Path $MySqlBin 'mysql.exe'
$mysqldump=Join-Path $MySqlBin 'mysqldump.exe'
$names='MYSQL_PWD','ASPNETCORE_ENVIRONMENT','ConnectionStrings__CoffeeShop','Jwt__Key','Bootstrap__AdminUserName','Bootstrap__AdminPassword'
$previous=@{};foreach($name in $names){$previous[$name]=[Environment]::GetEnvironmentVariable($name)}
$created=$false
try {
    $env:MYSQL_PWD=[string]$connection.get_Item('Password')
    $port=if($connection.ContainsKey('Port')){[string]$connection.get_Item('Port')}else{'3306'}
    $mysqlArgs=@(('--host='+[string]$connection.get_Item('Server')),('--port='+$port),('--user='+[string]$connection.get_Item('User ID')),'--default-character-set=utf8mb4','--batch')
    $created=$true # The generated DB is the only cleanup target, even on partial import.
    (Get-Content -LiteralPath (Join-Path $repoRoot 'database/01_create_coffee_shop.sql') -Raw -Encoding utf8).Replace('coffee_shop',$exportDatabase) | & $mysql @mysqlArgs | Out-Null
    if($LASTEXITCODE -ne 0){throw 'Không tạo được database xuất mẫu.'}
    (Get-Content -LiteralPath (Join-Path $repoRoot 'database/02_mysql_8_0_13_validation.sql') -Raw -Encoding utf8).Replace('coffee_shop',$exportDatabase) | & $mysql @mysqlArgs | Out-Null
    if($LASTEXITCODE -ne 0){throw 'Không tạo được trigger ban đầu.'}
    $connection.set_Item('Database',$exportDatabase)
    $env:ConnectionStrings__CoffeeShop=$connection.get_ConnectionString()
    $env:ASPNETCORE_ENVIRONMENT='Production' # Skip workstation User Secrets.
    $env:Jwt__Key=[Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(48))
    foreach($flag in '--upgrade-database','--seed-demo-accounts','--seed-demo-data'){
        $logName=$flag.TrimStart('-')
        $process=Start-Process -FilePath dotnet -ArgumentList @('bin/Debug/net9.0/CoffeeShop.Api.dll',$flag) -WorkingDirectory $apiDir -WindowStyle Hidden -Wait -PassThru -RedirectStandardOutput (Join-Path $workDir ($logName+'.log')) -RedirectStandardError (Join-Path $workDir ($logName+'-error.log'))
        if($process.ExitCode -ne 0){throw ('Không hoàn thành '+$flag+'. Xem log tại '+$workDir)}
    }
    $dumpArgs=$mysqlArgs | Where-Object {$_ -ne '--batch'}
    & $mysqldump @dumpArgs --single-transaction --skip-comments --skip-add-drop-table --skip-add-locks --skip-disable-keys --no-tablespaces --set-gtid-purged=OFF --complete-insert --order-by-primary --result-file=$rawDump $exportDatabase
    if($LASTEXITCODE -ne 0){throw 'Không xuất được SQL.'}
    $sql=[IO.File]::ReadAllText($rawDump,[Text.Encoding]::UTF8)
    # Windows MySQL lowercases table names; restore model casing for Linux too.
    $canonical=@{}
    Get-ChildItem -LiteralPath (Join-Path $repoRoot 'database') -Filter '*.sql' | ForEach-Object {
        foreach($match in [regex]::Matches((Get-Content -LiteralPath $_.FullName -Raw),'CREATE TABLE\s+([A-Za-z0-9_]+)')){
            $name=$match.Groups[1].Value;$canonical[$name.ToLowerInvariant()]=$name
        }
    }
    $sql=[regex]::Replace($sql,'`([A-Za-z0-9_]+)`',{
        param($match)
        $key=$match.Groups[1].Value.ToLowerInvariant()
        if($canonical.ContainsKey($key)){'`'+$canonical[$key]+'`'}else{$match.Value}
    })
    $sql=[regex]::Replace($sql,'DEFINER=`[^`]+`@`[^`]+`\s*','')
    $sql=$sql.Replace($exportDatabase,'coffee_shop')
    if($sql -match 'CREATE TABLE\s+`?CancellationCodes`?'){throw 'Bản SQL còn chứa bảng mã hủy cũ.'}
    $header=@'
-- CoffeeShop: complete schema and public classroom demo data.
-- Fresh installation only. Do not import over an existing database.
-- Accounts and stock were generated in an isolated database, not exported from the shop.
-- See README.md for demo logins and local application configuration.
CREATE DATABASE coffee_shop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE coffee_shop;
SET NAMES utf8mb4;
SET time_zone = '+00:00';

'@
    $destination=Join-Path $repoRoot 'database.sql'
    [IO.File]::WriteAllText($destination,$header+"`n"+$sql.TrimEnd()+"`n",[Text.UTF8Encoding]::new($false))
    Write-Output ('Đã tạo '+$destination+' từ database mẫu độc lập.')
} finally {
    if($created -and $exportDatabase -match '^coffee_shop_export_[a-f0-9]{32}$'){
        "DROP DATABASE IF EXISTS ``$exportDatabase``;" | & $mysql @mysqlArgs | Out-Null
    }
    if(Test-Path -LiteralPath $rawDump){Remove-Item -LiteralPath $rawDump}
    foreach($name in $names){[Environment]::SetEnvironmentVariable($name,$previous[$name])}
}
