#!/bin/bash

echo "=== Buscando instancias activas de alumnos ==="

# Buscar todos los contenedores cuyo nombre empiece con 'alumno_'
CONTAINERS=$(docker ps -aq --filter "name=^/alumno_")

if [ -z "$CONTAINERS" ]; then
    echo "No se encontraron contenedores activos o detenidos de alumnos."
    exit 0
fi

echo "Deteniendo y eliminando contenedores..."
docker stop $CONTAINERS >/dev/null 2>&1
docker rm $CONTAINERS >/dev/null 2>&1

echo ""
echo "=========================================================================="
echo "✔ Todas las instancias de 'alumno_*' han sido detenidas y eliminadas."
echo "Nota: Los archivos guardados en ~/contenedores_alumnos se conservan."
echo "=========================================================================="