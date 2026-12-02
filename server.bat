@echo off
setlocal enabledelayedexpansion

SET IMAGE_NAME=alejandrojuarezlora/ubuntu-novnc-blocked:latest
SET BASE_PORT=6000
SET BASE_DIR=%USERPROFILE%\contenedores_alumnos
SET CREDS_FILE=%BASE_DIR%\credenciales_alumnos.txt

set /p NUM_USERS="Ingrese el numero de instancias/usuarios a crear: "

IF "%NUM_USERS%"=="" (
    echo Error: No ingreso ningun valor.
    pause
    exit /b
)

REM Obtener IP local de Windows
FOR /F "tokens=2 delims=:" %%a IN ('ipconfig ^| findstr /c:"IPv4"') DO (
    SET SERVER_IP=%%a
    GOTO :IP_ENCONTRADA
)
:IP_ENCONTRADA
SET SERVER_IP=%SERVER_IP: =%

IF NOT EXIST "%BASE_DIR%" mkdir "%BASE_DIR%"
echo === CREDENCIALES DE ACCESO (%DATE% %TIME%) === > "%CREDS_FILE%"

echo.
echo === Desplegando %NUM_USERS% instancias de contenedores ===

FOR /L %%i IN (1,1,%NUM_USERS%) DO (
    SET CONTAINER_NAME=alumno_%%i
    SET /A PORT=%BASE_PORT% + %%i
    SET USER_HOST_DIR=%BASE_DIR%\alumno_%%i

    REM Generar contrasena aleatoria alfanumerica de 8 caracteres usando PowerShell
    FOR /F "usebackq delims=" %%p IN (`powershell -NoProfile -Command "-join ((48..57) + (65..90) + (97..122) | Get-Random -Count 8 | ForEach-Object {[char]$_})"`) DO (
        SET RANDOM_PASS=%%p
    )

    IF NOT EXIST "!USER_HOST_DIR!" mkdir "!USER_HOST_DIR!"

    REM Limpiar contenedor previo si existe
    docker ps -a --format "{{.Names}}" | findstr /R "^!CONTAINER_NAME!$" >nul
    IF !ERRORLEVEL! EQU 0 (
        docker stop !CONTAINER_NAME! >nul 2>&1
        docker rm !CONTAINER_NAME! >nul 2>&1
    )

    REM Iniciar contenedor con puerto, variable VNC_PASSWORD y volumen unico
    docker run -d ^
      -p !PORT!:6080 ^
      -e VNC_PASSWORD="!RANDOM_PASS!" ^
      -v "!USER_HOST_DIR!:/home/appuser/Compartida" ^
      --name "!CONTAINER_NAME!" ^
      %IMAGE_NAME% >nul

    SET LINEA=Alumno %%i -^> URL: http://%SERVER_IP%:!PORT!/vnc.html ^| Contrasena: !RANDOM_PASS!
    echo [OK] !LINEA!
    echo !LINEA! >> "%CREDS_FILE%"
)

echo.
echo ==========================================================================
echo ¡Servidor listo! Lista guardada tambien en: %CREDS_FILE%
echo Carpeta raiz de archivos: %BASE_DIR%
echo ==========================================================================
pause