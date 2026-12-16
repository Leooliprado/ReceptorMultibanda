
@echo off
setlocal
title Radio - Tunel SSH

set "CHAVE=%~dp0vps_ed25519.pem"
set "HOST=SEU_USUARIO@SEU_SERVIDOR"
set "URL=http://localhost:8080/radio"
set "PERFIL=%TEMP%\ChromeRadioSSH"

set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not exist "%CHROME%" set "CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not exist "%CHROME%" set "CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe"

if not exist "%CHAVE%" (
    echo ERRO: Chave SSH nao encontrada!
    pause
    exit /b
)

if not exist "%CHROME%" (
    echo ERRO: Google Chrome nao encontrado!
    pause
    exit /b
)

echo.
echo Iniciando tunel SSH...

start "Radio SSH" /min ssh -o ExitOnForwardFailure=yes -N -i "%CHAVE%" -L 8080:localhost:8090 %HOST%

echo Aguardando tunel SSH...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$ok=$false; for($i=0;$i -lt 30;$i++){try{$t=New-Object Net.Sockets.TcpClient;$t.Connect('127.0.0.1',8080);$t.Dispose();$ok=$true;break}catch{Start-Sleep -Milliseconds 500}};if(-not $ok){exit 1}"

if errorlevel 1 (
    echo ERRO: Nao foi possivel iniciar o tunel.
    taskkill /IM ssh.exe /F >nul 2>&1
    pause
    exit /b
)

echo Tunel ativo!
echo Abrindo radio...

start "" "%CHROME%" --user-data-dir="%PERFIL%" --no-first-run --new-window --start-fullscreen "%URL%"

echo.
echo Aguardando fechar o navegador...

:AGUARDAR
timeout /t 2 /nobreak >nul

powershell -NoProfile -Command ^
"if(Get-CimInstance Win32_Process -Filter ""name='chrome.exe'"" | Where-Object {$_.CommandLine -like '*ChromeRadioSSH*'}){exit 1}else{exit 0}"

if errorlevel 1 goto AGUARDAR

echo.
echo Navegador fechado!
echo Encerrando tunel SSH...

taskkill /IM ssh.exe /F >nul 2>&1

echo Tunel encerrado!
timeout /t 2 >nul

exit
