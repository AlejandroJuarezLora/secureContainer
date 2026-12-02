@echo off
REM Cambia TU_USUARIO_DOCKERHUB por tu usuario real
SET IMAGE_NAME=alejandrojuarezlora/ubuntu-novnc-blocked:latest
SET CONTAINER_NAME=mi_navegador_seguro
SET HOST_DIR=%USERPROFILE%\docker_compartida

echo === Configurando entorno ===
IF NOT EXIST "%HOST_DIR%" (
    echo Creando carpeta compartida local en: %HOST_DIR%
    mkdir "%HOST_DIR%"
)

docker ps -a --format "{{.Names}}" | findstr /R "^%CONTAINER_NAME%$" >nul
IF %ERRORLEVEL% EQU 0 (
    echo Deteniendo y eliminando contenedor previo...
    docker stop %CONTAINER_NAME% >nul 2>&1
    docker rm %CONTAINER_NAME% >nul 2>&1
)

echo === Descargando imagen desde Docker Hub ===
docker pull %IMAGE_NAME%

IF %ERRORLEVEL% EQU 0 (
    echo === Iniciando el contenedor ===
    docker run -d ^
      -p 6080:6080 ^
      -v "%HOST_DIR%:/home/appuser/Compartida" ^
      --name %CONTAINER_NAME% ^
      %IMAGE_NAME%

    echo.
    echo ¡Listo! El contenedor se esta ejecutando.
    echo Accede desde tu navegador en: http://localhost:6080/vnc.html
    echo Carpeta compartida host: %HOST_DIR%
) ELSE (
    echo.
    echo Error: No se pudo descargar la imagen desde Docker Hub.
)

pause