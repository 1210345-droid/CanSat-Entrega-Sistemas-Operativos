# ============================================================
# Dockerfile — Estación Terrena SIMURG CanSat (FastAPI + Uvicorn)
# Unidad IV: Sistemas Distribuidos, Contenedores y Clústeres
# ============================================================
FROM python:3.11-slim

LABEL maintainer="Raul <1210345-droid>"
LABEL description="Microservicio de Decodificación de Telemetría LoRa y WebSockets en Tiempo Real (SIMURG CanSat)"

# Evitar archivos .pyc y habilitar logs en tiempo real
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    SERIAL_PORT=/dev/ttyUSB0 \
    BAUD_RATE=115200 \
    SIMULATE_SERIAL=true

WORKDIR /app

# Instalar utilidades de diagnóstico de red para pruebas del clúster
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    iputils-ping \
    && rm -rf /var/lib/apt/lists/*

# Instalar dependencias de Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiar código fuente del backend y dashboard estático
COPY main.py .
COPY static/ ./static/

# Crear directorio persistente para cajas negras CSV (accesible vía SFTP/Volumen)
RUN mkdir -p /app/logs

EXPOSE 8000

HEALTHCHECK --interval=15s --timeout=5s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/api/telemetria || exit 1

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
