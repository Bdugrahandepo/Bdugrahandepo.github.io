@echo off

chcp 65001 >nul

setlocal EnableExtensions EnableDelayedExpansion



:: ============================================================================

:: FREEBUFF + ROBLOX STUDIOWORKFLOW - TEK KLASOR KURULUM VE BASLATICI

:: Bu .bat dosyasi nerede calistirilirsa (orn. Masaustu), her seyi

:: bulundugu konumdaki tek bir "Freebuff_Studio" klasorunun icine kurar.

:: ============================================================================



set "ROOT_DIR=%~dp0Freebuff_Studio"

set "NODE_DIR=%ROOT_DIR%\node"

set "NPM_DIR=%ROOT_DIR%\npm"

set "NPM_CACHE=%ROOT_DIR%\npm-cache"

set "HOME_DIR=%ROOT_DIR%\home"

set "APPDATA_DIR=%ROOT_DIR%\appdata"

set "LOCALAPPDATA_DIR=%ROOT_DIR%\localappdata"

set "TMP_DIR=%ROOT_DIR%\tmp"

set "SW_DIR=%ROOT_DIR%\StudioWorkflow"

set "GAME_DIR=%ROOT_DIR%\Roblox_Oyunum"



echo.

echo ========================================================

echo   Freebuff + Roblox Tek Klasor Kurulumu Baslatiliyor

echo   Hedef Klasor: "%ROOT_DIR%"

echo ========================================================

echo.



:: Tum alt klasorleri tek cati altinda olustur

for %%D in ("%ROOT_DIR%" "%NODE_DIR%" "%NPM_DIR%" "%NPM_CACHE%" "%HOME_DIR%" "%APPDATA_DIR%" "%LOCALAPPDATA_DIR%" "%TMP_DIR%" "%GAME_DIR%") do (

    if not exist "%%~D" mkdir "%%~D"

)



:: Ortam degiskenlerini bu tek klasore kilitle (AppData/UserProfile kirlenmesin)

set "HOME=%HOME_DIR%"

set "USERPROFILE=%HOME_DIR%"

set "APPDATA=%APPDATA_DIR%"

set "LOCALAPPDATA=%LOCALAPPDATA_DIR%"

set "TMP=%TMP_DIR%"

set "TEMP=%TMP_DIR%"

set "NPM_CONFIG_PREFIX=%NPM_DIR%"

set "NPM_CONFIG_CACHE=%NPM_CACHE%"

set "PATH=%NPM_DIR%;%NODE_DIR%;%PATH%"



:: 1. NODE.JS KONTROLU (Yoksa bu klasore portable olarak indirir)

where node >nul 2>&1 && (

    echo [1/4] Sistemde Node.js bulundu.

    goto :NODE_OK

)

if exist "%NODE_DIR%\node.exe" (

    echo [1/4] Klasordeki portable Node.js kullaniliyor.

    goto :NODE_OK

)



echo [1/4] Node.js bulunamadi. Tek klasore portable Node.js indiriliyor...

powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $txt = (Invoke-WebRequest -UseBasicParsing 'https://nodejs.org/dist/latest-v22.x/SHASUMS256.txt').Content; if ($txt -match '(node-v22\.\d+\.\d+-win-x64\.zip)') { $file = $Matches[1] } else { throw 'Node surumu bulunamadi' }; $url = 'https://nodejs.org/dist/latest-v22.x/' + $file; Write-Host ('Indiriliyor: ' + $url); $zip = Join-Path $env:TMP_DIR 'node.zip'; $ext = Join-Path $env:TMP_DIR 'node_ext'; Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip; Expand-Archive -Path $zip -DestinationPath $ext -Force; $inner = Get-ChildItem $ext | Select-Object -First 1; Copy-Item -Path (Join-Path $inner.FullName '*') -Destination $env:NODE_DIR -Recurse -Force; Remove-Item $zip,$ext -Recurse -Force"

if errorlevel 1 (

    echo [HATA] Node.js indirilemedi. Internet baglantinizi kontrol edin.

    pause

    exit /b 1

)



:NODE_OK



:: 2. FREEBUFF KURULUMU (Sadece bu klasorun icindeki npm'e kurulur)

if exist "%NPM_DIR%\freebuff.cmd" (

    echo [2/4] Freebuff CLI zaten kurulu.

    goto :FREEBUFF_OK

)



echo [2/4] Freebuff CLI tek klasore kuruluyor...

call npm install -g freebuff --prefix "%NPM_DIR%"

if errorlevel 1 (

    echo [HATA] Freebuff kurulamadi.

    pause

    exit /b 1

)



:FREEBUFF_OK



:: 3. STUDIOWORKFLOW ROBLOX KOPRUSU (Git yoksa ZIP indirir)

if exist "%SW_DIR%" (

    echo [3/4] StudioWorkflow klasoru zaten mevcut.

    goto :SW_OK

)



echo [3/4] StudioWorkflow Roblox koprusu indiriliyor...

where git >nul 2>&1

if not errorlevel 1 (

    git clone https://github.com/TrapstarKS/StudioWorkflow.git "%SW_DIR%"

    goto :SW_OK

)



powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $zip = Join-Path $env:TMP_DIR 'sw.zip'; $ext = Join-Path $env:TMP_DIR 'sw_ext'; Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/TrapstarKS/StudioWorkflow/archive/refs/heads/main.zip' -OutFile $zip; Expand-Archive -Path $zip -DestinationPath $ext -Force; $inner = Get-ChildItem $ext | Select-Object -First 1; Move-Item -Path $inner.FullName -Destination $env:SW_DIR -Force; Remove-Item $zip,$ext -Recurse -Force"



:SW_OK



:: 4. PYTHON SANAL ORTAMI VE ROBLOX OYUN BAGLANTISI

set "PY_CMD="

where py >nul 2>&1 && set "PY_CMD=py -3"

if "%PY_CMD%"=="" where python >nul 2>&1 && set "PY_CMD=python"



if "%PY_CMD%"=="" (

    echo [UYARI] Bilgisayarda Python 3.11+ bulunamadi.

    echo         Freebuff calisacak ancak Roblox Studio koprusu icin Python gereklidir.

    goto :SKIP_PY

)



if not exist "%SW_DIR%\.venv\Scripts\python.exe" (

    echo [4/4] StudioWorkflow Python sanal ortami kuruluyor...

    %PY_CMD% -m venv "%SW_DIR%\.venv"

    "%SW_DIR%\.venv\Scripts\python.exe" -m pip install --upgrade pip >nul

    "%SW_DIR%\.venv\Scripts\python.exe" -m pip install "%SW_DIR%"

)



if not exist "%GAME_DIR%\.studioworkflow" (

    echo.

    set /p "PLACE_ID=Roblox Place ID'nizi girin (bilmiyorsaniz bos birakip Enter'a basin): "

    if "!PLACE_ID!"=="" set "PLACE_ID=0"

    "%SW_DIR%\.venv\Scripts\python.exe" -m studioworkflow --root "%GAME_DIR%" init --place main=!PLACE_ID!

)



:SKIP_PY



:: Kolay baslatici olustur (Her seyi bu tek klasor icinden baslatir)

(

echo @echo off

echo chcp 65001 ^>nul

echo set "ROOT_DIR=%%~dp0"

echo if "%%ROOT_DIR:~-1%%"=="\" set "ROOT_DIR=%%ROOT_DIR:~0,-1%%"

echo set "HOME=%%ROOT_DIR%%\home"

echo set "USERPROFILE=%%ROOT_DIR%%\home"

echo set "APPDATA=%%ROOT_DIR%%\appdata"

echo set "LOCALAPPDATA=%%ROOT_DIR%%\localappdata"

echo set "TMP=%%ROOT_DIR%%\tmp"

echo set "TEMP=%%ROOT_DIR%%\tmp"

echo set "NPM_CONFIG_PREFIX=%%ROOT_DIR%%\npm"

echo set "NPM_CONFIG_CACHE=%%ROOT_DIR%%\npm-cache"

echo set "PATH=%%ROOT_DIR%%\npm;%%ROOT_DIR%%\node;%%PATH%%"

echo cd /d "%%ROOT_DIR%%\Roblox_Oyunum"

echo call "%%ROOT_DIR%%\npm\freebuff.cmd"

echo pause

) > "%ROOT_DIR%\Freebuff_Baslat.bat"



echo.

echo ========================================================

echo   KURULUM TAMAMLANDI!

echo   Tum dosyalar sadece su klasorde: "%ROOT_DIR%"

echo   Freebuff simdi Roblox_Oyunum klasorunde baslatiliyor...

echo ========================================================

echo.



cd /d "%GAME_DIR%"

call "%NPM_DIR%\freebuff.cmd"

pause