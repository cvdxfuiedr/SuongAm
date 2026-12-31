@echo off
rem Dung ChoiThuMap3.rbxl (Map 3 Dam Chuong Chim) tu art/ va src/, can them Node.js, roi mo bang Roblox Studio. Them chu "chidung" de khong mo Studio.
cd /d "%~dp0"
set "R="
if exist "D:\tools\rojo\rojo.exe" set "R=D:\tools\rojo\rojo.exe"
for %%i in (rojo.exe) do if not "%%~$PATH:i"=="" set "R=%%~$PATH:i"
if exist "tools\bin\rojo.exe" set "R=%~dp0tools\bin\rojo.exe"
if "%R%"=="" (
  echo Chua co Rojo. Tai file rojo-7.7.1-windows-x86_64.zip o trang duoi, lay rojo.exe bo vao thu muc tools\bin roi chay lai:
  echo https://github.com/rojo-rbx/rojo/releases/tag/v7.7.1
  pause
  exit /b 1
)
where node >nul 2>nul
if errorlevel 1 (
  echo Chua co Node.js. Cai tu https://nodejs.org roi chay lai.
  pause
  exit /b 1
)
node tools\ghep-map3.mjs default.project.json choi-thu.project.json art
if errorlevel 1 (
  echo LOI: khong ghep duoc Map 3.
  pause
  exit /b 1
)
"%R%" build choi-thu.project.json -o ChoiThuMap3.rbxl
if errorlevel 1 (
  echo LOI: khong dung duoc game. Neu Studio dang mo ChoiThuMap3.rbxl thi dong lai roi thu lai.
  pause
  exit /b 1
)
echo Xong: ChoiThuMap3.rbxl
if /i not "%~1"=="chidung" start "" "ChoiThuMap3.rbxl"
