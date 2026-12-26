@echo off
rem Dung SuongAm.rbxlx tu art/ va src/, roi mo bang Roblox Studio. Them chu "chidung" de khong mo Studio.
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
"%R%" build default.project.json -o SuongAm.rbxlx
if errorlevel 1 (
  echo LOI: khong dung duoc game. Neu Studio dang mo SuongAm.rbxlx thi dong lai roi thu lai.
  pause
  exit /b 1
)
echo Xong: SuongAm.rbxlx
if /i not "%~1"=="chidung" start "" "SuongAm.rbxlx"
