# syntax=docker/dockerfile:1
# =============================================================================
# docker/minio/Dockerfile — сборка MinIO Community Edition из исходников
# закреплённого релиза (официальные CE-образы больше не публикуются).
# Используется только в профиле backup-s3 (docker-compose.minio.yml).
# Обновление: поменяйте MINIO_RELEASE (тег из github.com/minio/minio/tags)
# в docker-compose.minio.yml и выполните `docker compose build minio`.
# =============================================================================
ARG GO_IMAGE=golang:1.25.0-alpine
ARG RUNTIME_IMAGE=alpine:3.22.2

FROM ${GO_IMAGE} AS build
ARG MINIO_RELEASE=RELEASE.2025-10-15T17-29-55Z
RUN apk add --no-cache git ca-certificates
WORKDIR /src
RUN git clone --depth 1 --branch "${MINIO_RELEASE}" https://github.com/minio/minio.git .
ENV CGO_ENABLED=0 \
    GOFLAGS=-trimpath
RUN go build -ldflags "-s -w" -o /out/minio . && /out/minio --version

FROM ${RUNTIME_IMAGE}
ARG MINIO_RELEASE=RELEASE.2025-10-15T17-29-55Z
LABEL org.opencontainers.image.title="minio (obs-lab source build)" \
      org.opencontainers.image.version="${MINIO_RELEASE}" \
      org.opencontainers.image.source="https://github.com/minio/minio" \
      org.opencontainers.image.licenses="AGPL-3.0"
RUN apk add --no-cache ca-certificates \
    && install -d -o 65534 -g 65534 /data
COPY --from=build /out/minio /usr/bin/minio
USER 65534:65534
EXPOSE 9000 9001
VOLUME ["/data"]
ENTRYPOINT ["/usr/bin/minio"]
