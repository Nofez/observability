# syntax=docker/dockerfile:1
# =============================================================================
# app/Dockerfile — демо-приложение (FastAPI + PostgreSQL), multi-stage,
# запуск от non-root UID 10001, совместимо с read_only rootfs.
# =============================================================================
ARG PYTHON_IMAGE=python:3.12.11-slim-bookworm

FROM ${PYTHON_IMAGE} AS build
ENV PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /build
COPY requirements.txt .
RUN python -m venv /opt/venv \
    && /opt/venv/bin/pip install --upgrade pip==25.1.1 \
    && /opt/venv/bin/pip install -r requirements.txt

FROM ${PYTHON_IMAGE}
ARG APP_VERSION=1.0.0
ENV PATH=/opt/venv/bin:$PATH \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_VERSION=${APP_VERSION}
LABEL org.opencontainers.image.title="obs-lab demo-app" \
      org.opencontainers.image.version="${APP_VERSION}"
RUN groupadd --system --gid 10001 app \
    && useradd --system --uid 10001 --gid app --no-create-home --shell /usr/sbin/nologin app
COPY --from=build /opt/venv /opt/venv
WORKDIR /app
COPY main.py /app/main.py
USER 10001:10001
EXPOSE 8000
HEALTHCHECK --interval=15s --timeout=5s --start-period=15s --retries=5 \
  CMD ["python", "-c", "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/livez', timeout=3).status == 200 else 1)"]
ENTRYPOINT ["python", "/app/main.py"]
