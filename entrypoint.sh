#!/bin/bash

# 1. Aplicar bloqueo de dominios en /etc/hosts
if [ -f /etc/blocked_domains.txt ]; then
    echo "Aplicando reglas de bloqueo de dominios IA..."
    while IFS= read -r line || [ -n "$line" ]; do
        [[ -z "$line" || "$line" =~ ^# ]] && continue
        echo "127.0.0.1 $line" >> /etc/hosts
        echo "127.0.0.1 www.$line" >> /etc/hosts
    done < /etc/blocked_domains.txt
fi

# 2. Configurar entorno VNC para appuser
mkdir -p /home/appuser/.vnc
chown -R appuser:appuser /home/appuser

# Usar la variable VNC_PASSWORD enviada desde docker run (o 'abc123' por defecto)
PASS="${VNC_PASSWORD:-abc123}"
su - appuser -c "echo '$PASS' | vncpasswd -f > /home/appuser/.vnc/passwd"
chmod 600 /home/appuser/.vnc/passwd

# Configurar XFCE + arranque automático de Firefox dentro de la misma sesión X11
cat << 'EOF' > /home/appuser/.vnc/xstartup
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
xrdb $HOME/.Xresources
mv /home/appuser/funciones.asm /home/appuser/Compartida/funciones.asm
mv /home/appuser/ejemplo.asm /home/appuser/Compartida/ejemplo.asm
(sleep 3) &
startxfce4 
EOF
chmod +x /home/appuser/.vnc/xstartup
chown appuser:appuser /home/appuser/.vnc/xstartup

# 3. Iniciar TigerVNC Server con redimensionamiento dinámico y sin portapapeles
su - appuser -c "vncserver :1 -geometry 1920x1080 -depth 24 -AcceptCutText=0 -SendCutText=0"

# 4. Iniciar noVNC en segundo plano (Websockify)
/usr/share/novnc/utils/launch.sh --vnc localhost:5901 --listen 6080 &

# Mantener el contenedor activo leyendo logs
tail -f /home/appuser/.vnc/*.log