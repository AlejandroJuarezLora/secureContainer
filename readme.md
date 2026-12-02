# Entorno de Laboratorio Aislado en Ubuntu + noVNC

Entorno contenedorizado basado en **Ubuntu 22.04** diseñado para aulas, laboratorios de cómputo y evaluaciones académicas. Proporciona escritorios gráficos aislados accesibles directamente desde un navegador web mediante **noVNC**, con bloqueo de sitios de Inteligencia Artificial a nivel de red local, portapapeles deshabilitado y herramientas preinstaladas para desarrollo y lenguaje ensamblador.

## Características Principales

* **Acceso 100% vía Navegador (noVNC + TigerVNC):** Los estudiantes acceden a una sesión de escritorio **XFCE** completa sin instalar clientes adicionales en sus equipos.

* **Resolución Dinámica Real:** Integración de `tigervnc-standalone-server` con soporte `RANDR` (`?resize=remote`) para adaptar automáticamente la resolución del escritorio al tamaño de la ventana del navegador.

* **Control y Seguridad de Examen:**

  * **Bloqueo de dominios IA:** Redirección automática a `127.0.0.1` en `/etc/hosts` a partir de la lista configurada en `block_domains.txt`.

  * **Portapapeles Aislado:** Transferencia de texto deshabilitada en ambas direcciones (`-AcceptCutText=0` y `-SendCutText=0`) para impedir copiar/pegar entre el equipo anfitrión y el contenedor.

  * **Credenciales Únicas por Alumno:** Generación automática de contraseñas aleatorias de 8 caracteres para cada instancia desplegada.

* **Herramientas Preinstaladas:**

  * **Firefox nativo (`.deb`):** Instalado desde el PPA oficial de Mozilla (evita dependencias de Snap en Docker y garantiza compatibilidad en `amd64` y `arm64`).

  * **Compilación y Ensamblador:** Incluye `nasm` y `build-essential` (`gcc`, `ld`, `make`).

* **Persistencia de Archivos:** Montaje de volúmenes individuales por usuario (`/home/appuser/Compartida`) hacia el servidor anfitrión.

## Estructura del Proyecto

```text
.
├── Dockerfile          # Definición de la imagen Ubuntu 22.04 + XFCE + TigerVNC + Firefox + NASM
├── entrypoint.sh       # Script de arranque: aplica bloqueos DNS, configura VNC y lanza servicios
├── block_domains.txt   # Lista de dominios restringidos (uno por línea)
├── compilar.sh         # Script para compilar la imagen localmente desde el Dockerfile
├── iniciar.sh          # Despliegue de una instancia individual de prueba (Linux / macOS)
├── iniciar.bat         # Despliegue de una instancia individual de prueba (Windows)
├── server.sh           # Despliegue masivo multiusuario con credenciales aleatorias (Linux / macOS)
├── server.bat          # Despliegue masivo multiusuario con credenciales aleatorias (Windows)
├── server_stop.sh      # Detiene y elimina todas las instancias de alumnos (Linux / macOS)
└── server_stop.bat     # Detiene y elimina todas las instancias de alumnos (Windows)
```

## Requisitos Previos

* **Docker Engine** o **Docker Desktop** instalado y en ejecución.

* Conexión a Internet durante la fase inicial de compilación (`compilar.sh`).

* Puertos disponibles en el servidor anfitrión (`6080` para pruebas individuales; rango `6001` en adelante para despliegue multiusuario).

## Variables de Entorno

| Variable | Valor por Defecto | Descripción | 
| ----- | ----- | ----- | 
| `VNC_PASSWORD` | `abc123` | Contraseña de acceso a la sesión noVNC (VNC utiliza los primeros 8 caracteres). Se inyecta dinámicamente mediante `-e VNC_PASSWORD=...` en `server.sh` y `server.bat`. | 
| `DISPLAY` | `:1` | Identificador de pantalla virtual X11 utilizada por TigerVNC y XFCE. | 
| `VNC_PORT` | `5901` | Puerto interno del servidor TigerVNC dentro del contenedor. | 
| `NOVNC_PORT` | `6080` | Puerto interno del proxy Websockify / noVNC expuesto hacia el anfitrión. | 
| `DEBIAN_FRONTEND` | `noninteractive` | Evita prompts interactivos durante la instalación de paquetes en la construcción de la imagen. | 

## Guía de Uso

### 1. Personalizar Dominios Bloqueados (Opcional)

Edita el archivo `block_domains.txt` agregando un dominio por línea (sin `http://` ni `www.`). El script `entrypoint.sh` bloqueará automáticamente tanto el dominio raíz como su subdominio `www.`:

```text
chatgpt.com
openai.com
claude.ai
gemini.google.com
copilot.microsoft.com
perplexity.ai
```

### 2. Compilar la Imagen Docker

En **Linux / macOS**, otorga permisos de ejecución a los scripts y construye la imagen local (`ubuntu-novnc-blocked:latest`):

```bash
chmod +x compilar.sh iniciar.sh server.sh server_stop.sh
./compilar.sh
```

En **Windows** (PowerShell o CMD en la raíz del proyecto):

```cmd
docker build -t ubuntu-novnc-blocked:latest .
```

> **Nota para prácticas de ensamblador (`nasm`) en Mac Apple Silicon (M1/M2/M3/M4):** Si los alumnos compilarán y ejecutarán binarios de arquitectura `x86_64`, compila forzando la plataforma Intel mediante:
> `docker build --platform linux/amd64 -t ubuntu-novnc-blocked:latest .`

### 3. Modo Local / Pruebas (1 Usuario)

Levanta un único contenedor en el puerto `6080` con la contraseña por defecto (`abc123`) y carpeta compartida en `~/docker_compartida` (o `%USERPROFILE%\docker_compartida` en Windows):

* **Linux / macOS:** `./iniciar.sh`

* **Windows:** Doble clic en `iniciar.bat`

**Acceso desde el navegador:**

```text
http://localhost:6080/vnc.html?resize=remote
```

### 4. Modo Servidor / Laboratorio (Multiusuario)

Despliega *N* contenedores aislados de forma simultánea. Cada instancia recibe:

1. Un puerto consecutivo (`6001`, `6002`, ..., `6000 + N`).

2. Una carpeta persistente propia en `~/contenedores_alumnos/alumno_X`.

3. Una contraseña aleatoria de 8 caracteres.

* **Linux / macOS:** `./server.sh`

* **Windows:** Doble clic en `server.bat`

Al finalizar, el script imprimirá en consola los enlaces listos para compartir y guardará un respaldo administrativo en `~/contenedores_alumnos/credenciales_alumnos.txt`:

```text
Alumno 1 -> URL: http://192.168.1.50:6001/vnc.html | Contraseña: k9P2mX7a
Alumno 2 -> URL: http://192.168.1.50:6002/vnc.html | Contraseña: R4t8nB1q
```

## Administración y Limpieza

### Detener y eliminar instancias de alumnos (Scripts automatizados)

Al finalizar la sesión o evaluación, puedes apagar y limpiar todos los contenedores generados (`alumno_*`) sin borrar las carpetas compartidas de archivos entregados por los estudiantes:

* **Linux / macOS:**
  ```bash
  ./server_stop.sh
  ```

* **Windows:**
  Doble clic en `server_stop.bat`

### Comandos manuales de inspección

* **Ver contenedores activos:**
  ```bash
  docker ps
  ```

* **Eliminar también las carpetas de archivos de alumnos (Limpieza total):**
  * **Linux / macOS:** `rm -rf ~/contenedores_alumnos`
  * **Windows:** Eliminar la carpeta `%USERPROFILE%\contenedores_alumnos`