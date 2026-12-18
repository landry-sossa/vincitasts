# --- Étape 1 : Build des dépendances ---
FROM python:3.12-slim AS builder

WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# --- Étape 2 : Image finale légère ---
FROM python:3.12-slim

# Mettre à jour les paquets système avant d'installer l'application
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Argument de build transmis en variable d'environnement
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION} \
    VINCITASKS_DB=/app/data/vincitasks.db \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Création de l'utilisateur non-root UID 10001
RUN useradd --uid 10001 --create-home --shell /bin/bash appuser \
    && mkdir -p /app/data \
    && chown 10001:10001 /app/data

WORKDIR /app

# Copie uniquement les dépendances compilées depuis le stage builder
COPY --from=builder /install /usr/local

# Copie du code applicatif
COPY app ./app
COPY wsgi.py .

# Passage à l'utilisateur non-root
USER 10001

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health')" || exit 1

CMD ["gunicorn", "-b", "0.0.0.0:8000", "wsgi:app"]