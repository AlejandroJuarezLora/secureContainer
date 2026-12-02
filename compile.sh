#!/bin/bash

# ==============================================================================
# REEMPLAZA ESTA VARIABLE CON TU USUARIO REAL DE DOCKER HUB
DOCKERHUB_USER="alejandrojuarezlora"
IMAGE_NAME="ubuntu-novnc-blocked"
TAG="latest"
FULL_IMAGE_NAME="$DOCKERHUB_USER/$IMAGE_NAME:$TAG"
# ==============================================================================

if [ "$DOCKERHUB_USER" = "TU_USUARIO_DOCKERHUB" ]; then
    echo "Error: Debes editar el archivo compilar.sh y colocar tu usuario real de Docker Hub en DOCKERHUB_USER."
    exit 1
fi

echo "=== 1. Autenticación en Docker Hub ==="
docker login
if [ $? -ne 0 ]; then
    echo "Error en la autenticación. Abortando."
    exit 1
fi

echo ""
echo "=== 2. Configurando entorno de compilación cruzada (Buildx) ==="
# Crear builder si no existe
if ! docker buildx inspect mi_builder >/dev/null 2>&1; then
    docker buildx create --name mi_builder --use
else
    docker buildx use mi_builder
fi
docker buildx inspect --bootstrap

echo ""
echo "=== 3. Compilando para linux/amd64 (Intel) y linux/arm64 (Apple Silicon) ==="
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t "$FULL_IMAGE_NAME" \
  --push .

if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================================="
    echo "¡Éxito! Imagen publicada en Docker Hub:"
    echo "-> $FULL_IMAGE_NAME"
    echo "=========================================================="
else
    echo ""
    echo "Error durante la compilación o subida a Docker Hub."
fi