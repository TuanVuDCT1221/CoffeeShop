param([string]$MySqlBin='C:/Program Files/MySQL/MySQL Server 8.0/bin')
$ErrorActionPreference='Stop'
$repoRoot=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$apiDir=Join-Path $repoRoot 'src/CoffeeShop.Api'
$config=Get-Content -LiteralPath (Join-Path $apiDir 'appsettings.Local.json') -Raw | ConvertFrom-Json
$connection=[System.Data.Common.DbConnectionStringBuilder]::new();$connection.set_ConnectionString([string]$config.ConnectionStrings.CoffeeShop)
$database='coffee_shop_import_'+[guid]::NewGuid().ToString('N')
$workDir=Join-Path $repoRoot ('tmp/'+$database);New-Item -ItemType Directory -Path $workDir -Force | Out-Null
$mysql=Join-Path $MySqlBin 'mysql.exe'
$names='MYSQL_PWD','ASPNETCORE_ENVIRONMENT','ConnectionStrings__CoffeeShop','Jwt__Key'
$previous=@{};foreach($name in $names){$previous[$name]=[Environment]::GetEnvironmentVariable($name)}
$server=$null;$created=$false
try {
    $env:MYSQL_PWD=[string]$connection.get_Item('Password')
    $port=if($connection.ContainsKey('Port')){[string]$connection.get_Item('Port')}else{'3306'}
    $mysqlArgs=@(('--host='+[string]$connection.get_Item('Server')),('--port='+$port),('--user='+[string]$connection.get_Item('User ID')),'--default-character-set=utf8mb4','--batch','--skip-column-names')
    $created=$true
    (Get-Content -LiteralPath (Join-Path $repoRoot 'database.sql') -Raw -Encoding utf8).Replace('coffee_shop',$database) | & $mysql @mysqlArgs | Out-Null
    if($LASTEXITCODE -ne 0){throw 'Import database.sql thất bại.'}
    $checks=@'
SELECT (SELECT COUNT(*) FROM Areas),(SELECT COUNT(*) FROM CafeTables),(SELECT COUNT(*) FROM Categories),(SELECT COUNT(*) FROM Products),(SELECT COUNT(*) FROM Ingredients WHERE IsTracked=1),(SELECT COUNT(*) FROM RecipeLines),(SELECT COUNT(*) FROM AspNetUsers),(SELECT COUNT(*) FROM Products p WHERE NOT EXISTS(SELECT 1 FROM RecipeLines r WHERE r.ProductId=p.Id)),(SELECT COUNT(*) FROM Orders),(SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND LOWER(table_name)='cancellationcodes');
'@
    $counts=$checks | & $mysql @mysqlArgs --database=$database
    if($LASTEXITCODE -ne 0 -or ($counts.Trim() -replace '\s+',',') -ne '4,28,8,35,33,81,5,0,0,0'){throw ('Số liệu import không khớp: '+$counts)}
    $connection.set_Item('Database',$database);$env:ConnectionStrings__CoffeeShop=$connection.get_ConnectionString()
    $env:ASPNETCORE_ENVIRONMENT='Development';$env:Jwt__Key=[Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(48))
    foreach($flag in '--upgrade-database','--seed-demo-data'){
        $process=Start-Process -FilePath dotnet -ArgumentList @('bin/Debug/net9.0/CoffeeShop.Api.dll',$flag) -WorkingDirectory $apiDir -WindowStyle Hidden -Wait -PassThru -RedirectStandardOutput (Join-Path $workDir ($flag.TrimStart('-')+'.log')) -RedirectStandardError (Join-Path $workDir ($flag.TrimStart('-')+'-error.log'))
        if($process.ExitCode -ne 0){throw ('Lệnh kiểm tra không thành công: '+$flag)}
    }
    $again=$checks | & $mysql @mysqlArgs --database=$database
    if($again -ne $counts){throw 'Upgrade/seed đã làm thay đổi dữ liệu import.'}
    $listener=[Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0);$listener.Start();$port=$listener.LocalEndpoint.Port;$listener.Stop()
    $base='http://127.0.0.1:'+$port
    $server=Start-Process -FilePath dotnet -ArgumentList @('bin/Debug/net9.0/CoffeeShop.Api.dll','--urls',$base) -WorkingDirectory $apiDir -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $workDir 'server.log') -RedirectStandardError (Join-Path $workDir 'server-error.log')
    $ready=$false;for($i=0;$i -lt 40;$i++){try{Invoke-RestMethod ($base+'/health/live') -TimeoutSec 1 | Out-Null;$ready=$true;break}catch{Start-Sleep -Milliseconds 250}}
    if(!$ready){throw 'API không khởi động được sau import.'}
    foreach($account in @(@('admin','Admin123456!','Admin'),@('cashier','Cashier123!','Cashier'),@('server','Server123!','Server'),@('barista','Barista123!','Barista'),@('staff','Staff123456!','Staff'))){
        $login=Invoke-RestMethod ($base+'/api/auth/login') -Method Post -ContentType application/json -Body (@{userName=$account[0];password=$account[1]} | ConvertTo-Json)
        if($login.user.roles -notcontains $account[2]){throw ('Sai vai trò demo: '+$account[0])}
        if($account[0] -eq 'admin'){$adminToken=$login.accessToken}
    }
    $products=Invoke-RestMethod ($base+'/api/products?pageSize=100') -Headers @{Authorization='Bearer '+$adminToken}
    if($products.totalCount -ne 35 -or @($products.items | Where-Object {!$_.hasRecipe -or !$_.canSell}).Count -ne 0){throw 'Thực đơn import chưa bán được đầy đủ.'}
    # A complete serving -> kitchen -> delivery -> payment flow using imported accounts/data.
    $headers=@{};foreach($name in 'server','barista','cashier'){
        $password=@{server='Server123!';barista='Barista123!';cashier='Cashier123!'}[$name]
        $login=Invoke-RestMethod ($base+'/api/auth/login') -Method Post -ContentType application/json -Body (@{userName=$name;password=$password}|ConvertTo-Json)
        $headers[$name]=@{Authorization='Bearer '+$login.accessToken}
    }
    Invoke-RestMethod ($base+'/api/shifts') -Method Post -Headers $headers.cashier -ContentType application/json -Body '{"openingCash":100000}' | Out-Null
    $order=Invoke-RestMethod ($base+'/api/orders') -Method Post -Headers $headers.server -ContentType application/json -Body '{"orderType":"Takeaway"}'
    $coffee=($products.items | Where-Object name -eq 'Cà phê sữa')
    $order=Invoke-RestMethod ($base+'/api/orders/'+$order.id+'/items') -Method Post -Headers $headers.server -ContentType application/json -Body (@{productId=$coffee.id;quantity=2;expectedOrderVersion=$order.version}|ConvertTo-Json)
    $order=Invoke-RestMethod ($base+'/api/orders/'+$order.id+'/submit') -Method Post -Headers $headers.server -ContentType application/json -Body (@{expectedOrderVersion=$order.version}|ConvertTo-Json)
    foreach($status in 'Preparing','Done','Delivered'){
        $actor=if($status -eq 'Delivered'){'server'}else{'barista'}
        $order=Invoke-RestMethod ($base+'/api/orders/'+$order.id+'/items/'+$order.items[0].id+'/preparation') -Method Put -Headers $headers[$actor] -ContentType application/json -Body (@{status=$status;expectedOrderVersion=$order.version}|ConvertTo-Json)
    }
    $paid=Invoke-RestMethod ($base+'/api/orders/'+$order.id+'/payment') -Method Post -Headers $headers.cashier -ContentType application/json -Body (@{method='Cash';cashReceived=100000;expectedOrderVersion=$order.version}|ConvertTo-Json)
    if($paid.status -ne 'Paid' -or $paid.payment.amount -ne 60000 -or $paid.payment.changeAmount -ne 40000){throw 'Luồng bán hàng sau import thất bại.'}
    $stock=Invoke-RestMethod ($base+'/api/inventory/ingredients') -Headers @{Authorization='Bearer '+$adminToken}
    if(($stock|Where-Object name -eq 'Cà phê rang xay').stockQuantity -ne 9960 -or ($stock|Where-Object name -eq 'Sữa đặc nguyên liệu').stockQuantity -ne 9940){throw 'Tồn sau gửi món không đúng công thức.'}
    Write-Output 'PASS database.sql: import sạch, đủ dữ liệu/công thức, không có bảng cũ, seed/upgrade không lặp, 5 tài khoản đúng quyền và bán hàng trừ kho/thu tiền đúng.'
} finally {
    if($server -and !$server.HasExited){Stop-Process -Id $server.Id}
    if($created -and $database -match '^coffee_shop_import_[a-f0-9]{32}$'){"DROP DATABASE IF EXISTS ``$database``;" | & $mysql @mysqlArgs | Out-Null}
    foreach($name in $names){[Environment]::SetEnvironmentVariable($name,$previous[$name])}
}
