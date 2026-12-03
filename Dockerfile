FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1
ENV VNC_PORT=5901
ENV NOVNC_PORT=6080

# 1. Instalar dependencias del sistema, GUI liviana (XFCE), TigerVNC, noVNC y herramientas de ensamblador
RUN apt-get update && apt-get install -y \
    gedit \
    xfce4 \
    xfce4-terminal \
    tigervnc-standalone-server \
    novnc \
    websockify \
    software-properties-common \
    nasm \
    build-essential \
    curl \
    sudo \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 2. Instalar Firefox nativo (.deb) desde el PPA oficial de Mozilla (evita Snap y soporta x86/ARM64)
# RUN add-apt-repository -y ppa:mozillateam/ppa \
#     && echo 'Package: *\nPin: release o=LP-PPA-mozillateam\nPin-Priority: 1001' > /etc/apt/preferences.d/mozilla-firefox \
#     && apt-get update \
#     && apt-get install -y firefox \
#     && apt-get clean \
#     && rm -rf /var/lib/apt/lists/*

# 3. Crear usuario sin privilegios para la sesión de navegación
RUN useradd -m -s /bin/bash appuser

# 4. Crear carpeta compartida en el contenedor y dar permisos a appuser
RUN mkdir -p /home/appuser/Compartida && chown -R appuser:appuser /home/appuser/Compartida

# 5. Copiar scripts de configuración e inicio
COPY funciones.asm /home/appuser/funciones.asm
COPY ejemplo.asm /home/appuser/ejemplo.asm
COPY block_domains.txt /etc/blocked_domains.txt
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 6080

ENTRYPOINT ["/entrypoint.sh"]