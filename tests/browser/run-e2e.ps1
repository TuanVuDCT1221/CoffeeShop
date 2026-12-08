$ErrorActionPreference='Stop'
$repoRoot=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$settings=Get-Content -Raw -LiteralPath (Join-Path $repoRoot 'src/CoffeeShop.Api/appsettings.Local.json') | ConvertFrom-Json
$connection=[System.Data.Common.DbConnectionStringBuilder]::new(); $connection.set_ConnectionString([string]$settings.ConnectionStrings.CoffeeShop)
$databaseName='coffee_shop_browser_'+[guid]::NewGuid().ToString('N')
$workDir=Join-Path $repoRoot ('tmp/'+$databaseName);New-Item -ItemType Directory -Path $workDir -Force | Out-Null
$testWebRoot=Join-Path $workDir 'wwwroot';New-Item -ItemType Directory -Path $testWebRoot -Force | Out-Null
Copy-Item -Path (Join-Path $repoRoot 'src/CoffeeShop.Api/wwwroot/*') -Destination $testWebRoot -Recurse
$mysql='C:/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe'
$names='MYSQL_PWD','ConnectionStrings__CoffeeShop','ASPNETCORE_ENVIRONMENT','COFFEESHOP_URL','COFFEESHOP_TEST_DATABASE'
$old=@{};foreach($n in $names){$old[$n]=[Environment]::GetEnvironmentVariable($n)}
$server=$null
try {
  $env:MYSQL_PWD=[string]$connection.get_Item('Password')
  $mysqlArgs=@(('--host='+[string]$connection.get_Item('Server')),('--port='+[string]$connection.get_Item('Port')),('--user='+[string]$connection.get_Item('User ID')),'--default-character-set=utf8mb4','--batch')
  $schema=(Get-Content -Raw -Encoding utf8 (Join-Path $repoRoot 'database/01_create_coffee_shop.sql')).Replace('coffee_shop',$databaseName)
  $schema | & $mysql @mysqlArgs | Out-Null;if($LASTEXITCODE -ne 0){throw 'Không tạo được database browser test'}
  $validation=(Get-Content -Raw -Encoding utf8 (Join-Path $repoRoot 'database/02_mysql_8_0_13_validation.sql')).Replace('coffee_shop',$databaseName)
  $validation | & $mysql @mysqlArgs | Out-Null;if($LASTEXITCODE -ne 0){throw 'Không tạo được trigger browser test'}
  Get-Content -Raw -Encoding utf8 (Join-Path $repoRoot 'database/03_registered_features.sql') | & $mysql @mysqlArgs --database=$databaseName | Out-Null
  if($LASTEXITCODE -ne 0){throw 'Không nâng cấp được database browser test'}
  Get-Content -Raw -Encoding utf8 (Join-Path $repoRoot 'database/04_order_changes.sql') | & $mysql @mysqlArgs --database=$databaseName | Out-Null
  if($LASTEXITCODE -ne 0){throw 'Không nâng cấp được nghiệp vụ gộp tách hủy'}
  Get-Content -Raw -Encoding utf8 (Join-Path $repoRoot 'database/05_kitchen_cancellations_images.sql') | & $mysql @mysqlArgs --database=$databaseName | Out-Null
  if($LASTEXITCODE -ne 0){throw 'Không nâng cấp được duyệt hủy/ảnh món'}
  Get-Content -Raw -Encoding utf8 (Join-Path $repoRoot 'database/06_remove_legacy_cancellation_codes.sql') | & $mysql @mysqlArgs --database=$databaseName | Out-Null
  if($LASTEXITCODE -ne 0){throw 'Không dọn được bảng cũ'}
  $connection.set_Item('Database',$databaseName);$env:ConnectionStrings__CoffeeShop=$connection.get_ConnectionString()
  $env:ASPNETCORE_ENVIRONMENT='Development';$env:COFFEESHOP_TEST_DATABASE=$databaseName
  $apiDir=Join-Path $repoRoot 'src/CoffeeShop.Api'
  $seed=Start-Process -FilePath dotnet -ArgumentList @('bin/Debug/net9.0/CoffeeShop.Api.dll','--seed-admin') -WorkingDirectory $apiDir -WindowStyle Hidden -PassThru -Wait -RedirectStandardOutput (Join-Path $workDir 'seed.log') -RedirectStandardError (Join-Path $workDir 'seed-error.log')
  if($seed.ExitCode -ne 0){throw 'Không seed được tài khoản test'}
  $demo=Start-Process -FilePath dotnet -ArgumentList @('bin/Debug/net9.0/CoffeeShop.Api.dll','--seed-demo-data') -WorkingDirectory $apiDir -WindowStyle Hidden -PassThru -Wait -RedirectStandardOutput (Join-Path $workDir 'demo.log') -RedirectStandardError (Join-Path $workDir 'demo-error.log')
  if($demo.ExitCode -ne 0){throw 'Không seed được công thức và kho test'}
  $listener=[Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0);$listener.Start();$port=$listener.LocalEndpoint.Port;$listener.Stop()
  $env:COFFEESHOP_URL='http://127.0.0.1:'+$port
  $server=Start-Process -FilePath dotnet -ArgumentList @('bin/Debug/net9.0/CoffeeShop.Api.dll','--urls',$env:COFFEESHOP_URL,'--webroot',('"'+$testWebRoot+'"')) -WorkingDirectory $apiDir -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $workDir 'server.log') -RedirectStandardError (Join-Path $workDir 'server-error.log')
  $ready=$false;for($i=0;$i -lt 40;$i++){try{Invoke-RestMethod -Uri ($env:COFFEESHOP_URL+'/health/live') -TimeoutSec 1 | Out-Null;$ready=$true;break}catch{Start-Sleep -Milliseconds 250}}
  if(!$ready){throw 'API browser test không khởi động được'}
  & node (Join-Path $PSScriptRoot 'e2e.mjs');if($LASTEXITCODE -ne 0){throw 'Kiểm thử trình duyệt không đạt'}
} finally {
  if($server -and !$server.HasExited){Stop-Process -Id $server.Id}
  if($databaseName -match '^coffee_shop_browser_[a-f0-9]{32}$'){
    "DROP DATABASE IF EXISTS ``$databaseName``;" | & $mysql @mysqlArgs | Out-Null
  }
  foreach($n in $names){[Environment]::SetEnvironmentVariable($n,$old[$n])}
}
