#!/bin/bash

IMAGE_NAME="alejandrojuarezlora/ubuntu-novnc-blocked:latest"
BASE_PORT=6000
BASE_DIR="$HOME/contenedores_alumnos"
CREDS_FILE="$BASE_DIR/credenciales_alumnos.txt"

read -p "Ingrese el número de instancias/usuarios a crear: " NUM_USERS

if ! [[ "$NUM_USERS" =~ ^[0-9]+$ ]] || [ "$NUM_USERS" -le 0 ]; then
    echo "Error: Debe ingresar un número entero válido mayor a 0."
    exit 1
fi

# Obtener IP local del servidor (compatible con Linux y macOS)
#ifconfig | grep "inet " para revisar cual es la ip
SERVER_IP=$(hostname -I 2>/dev/null | awk '{print $1}')
if [ -z "$SERVER_IP" ]; then
    SERVER_IP=$(ipconfig getifaddr en0 2>/dev/null || echo "<IP_DEL_SERVIDOR>")
fi

mkdir -p "$BASE_DIR"
echo "=== CREDENCIALES DE ACCESO ($(date)) ===" > "$CREDS_FILE"

echo ""
echo "=== Desplegando $NUM_USERS instancias de contenedores ==="

for (( i=1; i<=NUM_USERS; i++ ))
do
    CONTAINER_NAME="alumno_$i"
    PORT=$((BASE_PORT + i))
    USER_HOST_DIR="$BASE_DIR/alumno_$i"
    
    # Generar contraseña aleatoria alfanumérica de 8 caracteres
    RANDOM_PASS=$(LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 8)

    mkdir -p "$USER_HOST_DIR"

    if [ "$(docker ps -aq -f name=^/${CONTAINER_NAME}$)" ]; then
        docker stop "$CONTAINER_NAME" >/dev/null 2>&1
        docker rm "$CONTAINER_NAME" >/dev/null 2>&1
    fi

    docker run -d \
      -p ${PORT}:6080 \
      -e VNC_PASSWORD="$RANDOM_PASS" \
      -v "$USER_HOST_DIR:/home/appuser/Compartida" \
      --name "$CONTAINER_NAME" \
      "$IMAGE_NAME" >/dev/null

    LINEA="Alumno $i -> URL: http://$SERVER_IP:$PORT/vnc.html | Contraseña: $RANDOM_PASS"
    echo "✔ $LINEA"
    echo "$LINEA" >> "$CREDS_FILE"
done

echo ""
echo "=========================================================================="
echo "¡Servidor listo! Lista guardada también en: $CREDS_FILE"
echo "Carpeta raíz de archivos: $BASE_DIR"
echo "=========================================================================="