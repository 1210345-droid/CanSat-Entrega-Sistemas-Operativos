# 🛰️ SIMURG CanSat — Montaje en Infraestructuras de Contenedores, Máquinas Virtuales y Clúster

**Unidad IV: Sistemas Distribuidos**  
**Objetivo:** Desarrollar sistemas de software utilizando principios de Ingeniería de Software en distintas plataformas de Sistemas Operativos.  
**Autor:** Raul (`1210345-droid`)  
**Documento Técnico Completo (PDF):** [`docs/Documentacion_Infraestructura_Contenedores_VM_Cluster_SIMURG_CanSat.pdf`](docs/Documentacion_Infraestructura_Contenedores_VM_Cluster_SIMURG_CanSat.pdf)

---

## 1. Descripción del Proyecto Integrador y Arquitectura del Clúster

El sistema **SIMURG CanSat Ground Station** es una plataforma distribuida de recepción, decodificación, almacenamiento y visualización en tiempo real de telemetría aeroespacial recibida por radiofrecuencia **LoRa (915 MHz)** desde un picosatélite CanSat (Carga Primaria y Carga Secundaria).

### Orientación del Clúster
1. **Pruebas de Decodificación en Tiempo Real:** Hilo concurrente con bloqueo de memoria (`threading.Lock`) que decodifica tramas CSV de 12/16 campos (formato oficial SIMURG) y 9 campos, filtrando paquetes corruptos por interferencia de radio.
2. **Balanceo de Cargas y Replicación:** Clúster de contenedores (`cansat-node-1`, `cansat-node-2`) balanceado mediante **Nginx** (`least_conn`) con soporte de túneles persistentes **WebSockets** (`/ws/telemetria`) y despliegue de 3 réplicas en **Kubernetes**.
3. **Procesamiento de Gráficos y Telemetría:** Dashboard Mission Control con **Chart.js** y **Leaflet Maps** que grafica perfiles de altitud barométrica, presión atmosférica, temperatura y separación GPS 2D en tiempo real.

---

## 2. Estructura del Repositorio

```text
CanSat-Entrega-Sistemas-Operativos/
├── Dockerfile                          # Imagen Docker (Python 3.11 + FastAPI + Healthcheck)
├── docker-compose.yml                  # Clúster Multi-Contenedor (2 Nodos Backend + Nginx LB + SFTP)
├── Vagrantfile                         # Clúster de 2 Máquinas Virtuales Ubuntu (Master + Worker1)
├── main.py                             # Backend FastAPI, Decodificador Serial/Simulador y WebSockets
├── requirements.txt                    # Dependencias Python (FastAPI, Uvicorn, PySerial)
├── static/
│   ├── index.html                      # Dashboard Mission Control (Gráficas + Mapa GPS + Telemando)
│   └── logo.jpg                        # Identidad oficial del equipo SIMURG
├── nginx/
│   └── nginx.conf                      # Reverse Proxy, Balanceador de Carga y Upgrade de WebSockets
├── k8s/
│   └── k8s-deployment.yaml             # Manifiesto Kubernetes (Namespace, PVC, Deployment 3 réplicas, Ingress)
├── ansible/
│   └── playbook.yml                    # Aprovisionamiento IaC (SSH, SFTP, Nginx, Postfix, Docker)
├── .github/workflows/
│   └── ci-cd.yml                       # Pipeline CI/CD (Pruebas de decodificación + Docker Build & Test)
├── firmware/
│   ├── estacion_terrena.ino            # Firmware LoRa 915 MHz de la Estación Terrena (Heltec V2)
│   └── carga_primaria/                 # Firmware del Satélite CanSat (BMP280, GPS, IMU, Servos)
└── docs/
    └── Documentacion_Infraestructura_Contenedores_VM_Cluster_SIMURG_CanSat.pdf
```

---

## 3. Servicios de Red Configurados

* **Nginx (`nginx/nginx.conf`):** Proxy inverso y balanceador de carga en el puerto `8080` (`80` interno) para peticiones HTTP REST (`/api/telemetria`, `/api/comando`) y conexiones bidireccionales WebSocket (`/ws/telemetria`).
* **OpenSSH & Subsistema SFTP (`docker-compose.yml` / `ansible/playbook.yml`):** Servidor SFTP expuesto en el puerto `2222` montado sobre el volumen compartido `telemetry_logs` para descargar de forma segura las cajas negras de vuelo (`simurg_oficial_*.csv`).
* **Postfix / Mailutils (`ansible/playbook.yml`):** Servicio MTA instalado en los nodos virtuales para notificación de alertas del sistema operativo y caídas de nodos.

---

## 4. Guía Rápida de Instalación, Montaje y Pruebas

### A. Ejecución con Docker Compose (Clúster de Contenedores + Balanceador Nginx + SFTP)
```bash
docker-compose up -d --build
docker-compose ps
```
* **Dashboard Web Balanceado por Nginx:** `http://127.0.0.1:8080`
* **API Telemetría JSON:** `http://127.0.0.1:8080/api/telemetria`
* **Acceso SFTP a los logs CSV de vuelo:**
  ```bash
  sftp -P 2222 simurg@127.0.0.1
  # Contraseña: cansat2026
  sftp> ls logs/
  ```

### B. Despliegue en Clúster de Kubernetes (Minikube / K3s / K8s)
```bash
kubectl apply -f k8s/k8s-deployment.yaml
kubectl get all -n simurg-cansat
```

### C. Levantamiento del Clúster de Máquinas Virtuales con Vagrant y Ansible
```bash
vagrant up
vagrant ssh cansat-master
```

### D. Ejecución Directa en Linux (Con Hardware Heltec LoRa o Simulación)
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Modo Simulación:
SIMULATE_SERIAL=true uvicorn main:app --reload --host 0.0.0.0 --port 8000

# Modo Hardware Real (Heltec conectada por USB):
SERIAL_PORT=/dev/ttyUSB0 BAUD_RATE=115200 uvicorn main:app --host 0.0.0.0 --port 8000
```
