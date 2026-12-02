@echo off
setlocal enabledelayedexpansion

echo === Buscando instancias activas de alumnos ===

set FOUND=0

FOR /F "tokens=*" %%i IN ('docker ps -aq --filter "name=^/alumno_"') DO (
    set FOUND=1
    echo Deteniendo y eliminando contenedor ID: %%i ...
    docker stop %%i >nul 2>&1
    docker rm %%i >nul 2>&1
)

echo.
IF %FOUND% EQU 0 (
    echo No se encontraron contenedores activos o detenidos de alumnos.
) ELSE (
    echo ==========================================================================
    echo [OK] Todas las instancias de 'alumno_*' han sido detenidas y eliminadas.
    echo Nota: Los archivos guardados en %USERPROFILE%\contenedores_alumnos se conservan.
    echo ==========================================================================
)

pause