# Tests only: builds build\test_loader\dinput8.dll (a stand-in for another mod's DLL loader, loader.cpp).
param([string]$Toolchain = "J:\coop-test\tools\llvm-mingw-20260922-ucrt-x86_64")
$ErrorActionPreference = "Stop"
$out = Join-Path $PSScriptRoot "..\..\build\test_loader"
New-Item -ItemType Directory -Force $out | Out-Null
& (Join-Path $Toolchain "bin\i686-w64-mingw32-clang++.exe") -shared -O2 -std=c++17 -Wall -static -static-libgcc -static-libstdc++ `
    (Join-Path $PSScriptRoot "loader.cpp") "-Wl,--kill-at" "-Wl,--enable-stdcall-fixup" -o (Join-Path $out "dinput8.dll")
if ($LASTEXITCODE) { throw "build failed" }
Get-Item (Join-Path $out "dinput8.dll") | Select-Object Name, Length
