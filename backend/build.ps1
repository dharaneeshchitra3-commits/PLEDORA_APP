param([int]$Port = 8080)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$gcc = 'C:\msys64\ucrt64\bin\gcc.exe'
$gxx = 'C:\msys64\ucrt64\bin\g++.exe'
if (!(Test-Path $gcc) -or !(Test-Path $gxx)) {
  Write-Error 'MSYS2 UCRT64 gcc/g++ not found at C:\msys64\ucrt64\bin.'
  exit 1
}
$out = Join-Path $root 'pledora_backend.exe'
$obj = Join-Path $env:TEMP 'pledora_sqlite3.o'
& $gcc -O2 -DSQLITE_THREADSAFE=0 -I (Join-Path $root 'third_party') -c (Join-Path $root 'third_party\sqlite3.c') -o $obj
& $gxx -std=c++17 -O2 -I (Join-Path $root 'src') -I (Join-Path $root 'third_party') -o $out `
  (Join-Path $root 'src\main.cpp') (Join-Path $root 'src\http_server.cpp') `
  (Join-Path $root 'src\db.cpp') (Join-Path $root 'src\handlers.cpp') $obj -lws2_32
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "Built $out (default port $Port)"
