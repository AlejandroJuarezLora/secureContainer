#!/bin/bash

# Cambia TU_USUARIO_DOCKERHUB por tu usuario real
IMAGE_NAME="alejandrojuarezlora/ubuntu-novnc-blocked:latest"
CONTAINER_NAME="mi_navegador_seguro"
HOST_DIR="$HOME/docker_compartida"

echo "=== Configurando entorno ==="
if [ ! -d "$HOST_DIR" ]; then
    echo "Creando carpeta compartida local en: $HOST_DIR"
    mkdir -p "$HOST_DIR"
fi

if [ "$(docker ps -aq -f name=^/${CONTAINER_NAME}$)" ]; then
    echo "Deteniendo y eliminando contenedor previo..."
    docker stop "$CONTAINER_NAME" >/dev/null 2>&1
    docker rm "$CONTAINER_NAME" >/dev/null 2>&1
fi

echo "=== Descargando imagen desde Docker Hub ==="
docker pull "$IMAGE_NAME"

if [ $? -eq 0 ]; then
    echo "=== Iniciando el contenedor ==="
    docker run -d \
      -p 6080:6080 \
      -v "$HOST_DIR:/home/appuser/Compartida" \
      --name "$CONTAINER_NAME" \
      "$IMAGE_NAME"

    echo ""
    echo "¡Listo! El contenedor se está ejecutando."
    echo "Accede desde tu navegador en: http://localhost:6080/vnc.html"
    echo "Carpeta compartida host: $HOST_DIR"
else
    echo "Error: No se pudo descargar la imagen desde Docker Hub."
fi