"""
obs-lab demo-app — небольшой FastAPI-сервис, который генерирует осмысленную
телеметрию для стенда наблюдаемости:

* RED-метрики: http_requests_total{method,route,status},
  http_request_duration_seconds (histogram), http_requests_in_progress;
* метрики БД: app_db_query_duration_seconds{operation}, app_db_up;
* структурированные JSON-логи в stdout с request_id (из X-Request-ID или uuid4)
  и trace_id/span_id текущего спана — корреляция логи <-> трейсы;
* трейсы OpenTelemetry: серверные спаны FastAPI (автоинструментирование) и
  клиентские спаны запросов к PostgreSQL; экспорт OTLP/HTTP в Alloy
  (OTEL_EXPORTER_OTLP_ENDPOINT), оттуда — в VictoriaTraces;
* эндпоинты для искусственной нагрузки: /api/slow, /api/error, /api/cpu;
* chaos-режим: POST /admin/chaos (доля 5xx + доп. задержка на время);
* chaos «взрыв кардинальности»: POST /admin/chaos/cardinality — N синтетических
  рядов app_chaos_cardinality_series{series_id} на время (проверка series_limit vmagent).
"""

from __future__ import annotations

import asyncio
import contextvars
import json
import logging
import os
import random
import sys
import time
import uuid
from contextlib import asynccontextmanager
from datetime import datetime, timezone
from typing import Any

os.environ.setdefault("PROMETHEUS_DISABLE_CREATED_SERIES", "True")

import psycopg  # noqa: E402
import uvicorn  # noqa: E402
from fastapi import APIRouter, Depends, FastAPI, HTTPException, Query, Request  # noqa: E402
from fastapi.responses import JSONResponse, Response  # noqa: E402
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Gauge, Histogram, generate_latest  # noqa: E402
from psycopg.conninfo import make_conninfo  # noqa: E402
from psycopg.rows import dict_row  # noqa: E402
from psycopg_pool import AsyncConnectionPool, PoolTimeout  # noqa: E402
from pydantic import BaseModel, Field  # noqa: E402
from opentelemetry import trace  # noqa: E402
from opentelemetry.exporter.otlp.proto.http.trace_exporter import OTLPSpanExporter  # noqa: E402
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor  # noqa: E402
from opentelemetry.sdk.resources import Resource  # noqa: E402
from opentelemetry.sdk.trace import TracerProvider  # noqa: E402
from opentelemetry.sdk.trace.export import BatchSpanProcessor  # noqa: E402
from opentelemetry.trace import SpanKind, Status, StatusCode  # noqa: E402

SERVICE_NAME = "demo-app"
APP_VERSION = os.getenv("APP_VERSION", "dev")
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO").upper()
SILENT_PATHS = {"/metrics", "/livez"}
# Трейсинг выключается стандартной переменной SDK: OTEL_SDK_DISABLED=true.
TRACING_ENABLED = os.getenv("OTEL_SDK_DISABLED", "false").strip().lower() != "true"

request_id_ctx: contextvars.ContextVar[str | None] = contextvars.ContextVar("request_id", default=None)


# ----------------------------------------------------------------------------
# Логирование: одна JSON-строка на событие (парсится VictoriaLogs автоматически)
# ----------------------------------------------------------------------------
class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        payload: dict[str, Any] = {
            "ts": datetime.fromtimestamp(record.created, tz=timezone.utc).isoformat(timespec="milliseconds"),
            "level": record.levelname.lower(),
            "logger": record.name,
            "msg": record.getMessage(),
            "service": SERVICE_NAME,
            "version": APP_VERSION,
        }
        request_id = request_id_ctx.get()
        if request_id:
            payload["request_id"] = request_id
        span_ctx = trace.get_current_span().get_span_context()
        if span_ctx.is_valid:
            payload["trace_id"] = format(span_ctx.trace_id, "032x")
            payload["span_id"] = format(span_ctx.span_id, "016x")
        extra = getattr(record, "extra_fields", None)
        if isinstance(extra, dict):
            payload.update(extra)
        if record.exc_info:
            payload["exception"] = self.formatException(record.exc_info)
        return json.dumps(payload, ensure_ascii=False, default=str)


def setup_logging() -> None:
    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(JsonFormatter())
    root = logging.getLogger()
    root.handlers[:] = [handler]
    root.setLevel(LOG_LEVEL)
    for name in ("uvicorn", "uvicorn.error", "uvicorn.access"):
        lg = logging.getLogger(name)
        lg.handlers = []
        lg.propagate = True
    logging.getLogger("psycopg.pool").setLevel(logging.WARNING)


setup_logging()
logger = logging.getLogger("demo_app")


def log_event(level: int, msg: str, **fields: Any) -> None:
    logger.log(level, msg, extra={"extra_fields": fields})


# ----------------------------------------------------------------------------
# Трейсинг OpenTelemetry. Endpoint, sampler и атрибуты ресурса берутся из
# стандартных переменных OTEL_* (см. docker-compose.yml, сервис demo-app).
# ----------------------------------------------------------------------------
def setup_tracing() -> None:
    if not TRACING_ENABLED:
        return
    resource = Resource.create({"service.name": SERVICE_NAME, "service.version": APP_VERSION})
    provider = TracerProvider(resource=resource)
    provider.add_span_processor(BatchSpanProcessor(OTLPSpanExporter()))
    trace.set_tracer_provider(provider)


setup_tracing()
tracer = trace.get_tracer("demo_app")


# ----------------------------------------------------------------------------
# Метрики Prometheus
# ----------------------------------------------------------------------------
HTTP_REQUESTS = Counter(
    "http_requests_total", "Total HTTP requests", ["method", "route", "status"]
)
HTTP_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency in seconds",
    ["method", "route"],
    buckets=(0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0, 10.0),
)
HTTP_IN_PROGRESS = Gauge("http_requests_in_progress", "In-flight HTTP requests", ["method"])
DB_QUERY_LATENCY = Histogram(
    "app_db_query_duration_seconds",
    "Database query latency in seconds",
    ["operation"],
    buckets=(0.001, 0.0025, 0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5),
)
DB_UP = Gauge("app_db_up", "1 if the last background DB health check succeeded")
ITEMS_CREATED = Counter("app_items_created_total", "Items created via API")
CHAOS_ERROR_RATE = Gauge("app_chaos_error_rate", "Injected error probability (0..1)")
CHAOS_LATENCY = Gauge("app_chaos_extra_latency_seconds", "Injected extra latency in seconds")
# Только для chaos-сценария cardinality: метка с уникальными значениями — ровно то,
# чего нельзя делать в настоящих метриках (id запроса, пользователя, URL с параметрами).
CHAOS_CARDINALITY = Gauge(
    "app_chaos_cardinality_series",
    "Synthetic high-cardinality series (chaos scenario: cardinality explosion)",
    ["series_id"],
)
APP_INFO = Gauge("app_info", "Static application info", ["version"])
APP_INFO.labels(version=APP_VERSION).set(1)


# ----------------------------------------------------------------------------
# Конфигурация БД и chaos-состояние
# ----------------------------------------------------------------------------
def read_secret(env_file: str, env_plain: str) -> str:
    path = os.getenv(env_file)
    if path:
        with open(path, encoding="utf-8") as fh:
            return fh.read().strip()
    return os.getenv(env_plain, "")


DB_HOST = os.getenv("DATABASE_HOST", "postgres")
DB_PORT = int(os.getenv("DATABASE_PORT", "5432"))
DB_NAME = os.getenv("DATABASE_NAME", "demo")

DB_CONNINFO = make_conninfo(
    host=DB_HOST,
    port=DB_PORT,
    dbname=DB_NAME,
    user=os.getenv("DATABASE_USER", "app"),
    password=read_secret("DATABASE_PASSWORD_FILE", "DATABASE_PASSWORD"),
    connect_timeout=3,
    application_name=SERVICE_NAME,
)

pool = AsyncConnectionPool(conninfo=DB_CONNINFO, min_size=1, max_size=10, timeout=5, open=False)


class ChaosState:
    def __init__(self) -> None:
        self.error_rate = 0.0
        self.extra_latency_s = 0.0
        self.until = 0.0
        self.cardinality = 0
        self.cardinality_until = 0.0

    def active(self) -> bool:
        return time.time() < self.until

    def set(self, error_rate: float, extra_latency_ms: int, duration_s: int) -> None:
        self.error_rate = error_rate
        self.extra_latency_s = extra_latency_ms / 1000.0
        self.until = time.time() + duration_s
        self.publish()

    def reset(self) -> None:
        self.error_rate = 0.0
        self.extra_latency_s = 0.0
        self.until = 0.0
        self.clear_cardinality()
        self.publish()

    def set_cardinality(self, series: int, duration_s: int) -> None:
        CHAOS_CARDINALITY.clear()
        for i in range(series):
            CHAOS_CARDINALITY.labels(series_id=f"s{i:05d}").set(1)
        self.cardinality = series
        self.cardinality_until = time.time() + duration_s

    def clear_cardinality(self) -> None:
        CHAOS_CARDINALITY.clear()
        self.cardinality = 0
        self.cardinality_until = 0.0

    def publish(self) -> None:
        on = self.active()
        CHAOS_ERROR_RATE.set(self.error_rate if on else 0.0)
        CHAOS_LATENCY.set(self.extra_latency_s if on else 0.0)
        if self.cardinality and time.time() >= self.cardinality_until:
            self.clear_cardinality()
            log_event(logging.WARNING, "chaos: cardinality series expired")

    def as_dict(self) -> dict[str, Any]:
        return {
            "active": self.active(),
            "error_rate": self.error_rate,
            "extra_latency_ms": int(self.extra_latency_s * 1000),
            "seconds_left": max(0, int(self.until - time.time())),
            "cardinality_series": self.cardinality,
            "cardinality_seconds_left": max(0, int(self.cardinality_until - time.time())) if self.cardinality else 0,
        }


chaos = ChaosState()


async def db_query(operation: str, query: str, params: tuple[Any, ...] = ()) -> list[dict[str, Any]]:
    start = time.perf_counter()
    # Клиентский спан БД (семантические соглашения OTel для баз данных).
    with tracer.start_as_current_span(f"{operation} demo", kind=SpanKind.CLIENT) as span:
        span.set_attribute("db.system.name", "postgresql")
        span.set_attribute("db.namespace", DB_NAME)
        span.set_attribute("db.operation.name", operation)
        span.set_attribute("db.query.text", query)
        span.set_attribute("server.address", DB_HOST)
        span.set_attribute("server.port", DB_PORT)
        span.set_attribute("peer.service", "postgres")
        try:
            async with pool.connection() as conn:
                async with conn.cursor(row_factory=dict_row) as cur:
                    await cur.execute(query, params)
                    if cur.description is None:
                        return []
                    rows = await cur.fetchall()
                    span.set_attribute("db.response.returned_rows", len(rows))
                    return rows
        except (psycopg.Error, PoolTimeout) as exc:
            span.record_exception(exc)
            span.set_status(Status(StatusCode.ERROR, type(exc).__name__))
            log_event(logging.ERROR, "database error", operation=operation, error=str(exc))
            raise HTTPException(status_code=503, detail="database unavailable") from exc
        finally:
            DB_QUERY_LATENCY.labels(operation=operation).observe(time.perf_counter() - start)


async def background_maintenance() -> None:
    """Пинг БД каждые 10 с (метрика app_db_up) и истечение chaos-режима."""
    was_up: bool | None = None
    while True:
        up = False
        try:
            async with pool.connection(timeout=3) as conn:
                await conn.execute("SELECT 1")
            up = True
        except Exception as exc:  # noqa: BLE001 - любая ошибка = БД недоступна
            if was_up is not False:
                log_event(logging.ERROR, "db health check failed", error=str(exc))
        if up and was_up is False:
            log_event(logging.INFO, "db connection restored")
        was_up = up
        DB_UP.set(1 if up else 0)
        chaos.publish()
        await asyncio.sleep(10)


@asynccontextmanager
async def lifespan(_: FastAPI):
    await pool.open(wait=False)
    task = asyncio.create_task(background_maintenance())
    log_event(logging.INFO, "demo-app started", version=APP_VERSION, db_host=DB_HOST, tracing=TRACING_ENABLED)
    try:
        yield
    finally:
        task.cancel()
        await pool.close()
        log_event(logging.INFO, "demo-app stopped")


app = FastAPI(title="obs-lab demo-app", version=APP_VERSION, lifespan=lifespan, docs_url="/docs", redoc_url=None)
if TRACING_ENABLED:
    # Серверный спан на каждый запрос; служебные /livez и /metrics не трассируются.
    FastAPIInstrumentor.instrument_app(app, excluded_urls="livez,metrics")


# ----------------------------------------------------------------------------
# Middleware: request_id, RED-метрики, access-лог
# ----------------------------------------------------------------------------
@app.middleware("http")
async def telemetry_middleware(request: Request, call_next):
    request_id = request.headers.get("x-request-id") or uuid.uuid4().hex
    token = request_id_ctx.set(request_id)
    # Серверный спан (его открыл OpenTelemetry-middleware снаружи) получает
    # request_id: трейс находится и по trace_id из лога, и по request_id.
    server_span = trace.get_current_span()
    server_span.set_attribute("app.request_id", request_id)
    span_ctx = server_span.get_span_context()
    trace_id = format(span_ctx.trace_id, "032x") if span_ctx.is_valid else None
    method = request.method
    path = request.url.path
    start = time.perf_counter()
    HTTP_IN_PROGRESS.labels(method=method).inc()
    try:
        try:
            response = await call_next(request)
        except Exception:  # noqa: BLE001 - превращаем любую ошибку в 500 с request_id
            logger.exception("unhandled exception")
            response = JSONResponse({"error": "internal_error", "request_id": request_id}, status_code=500)
        elapsed = time.perf_counter() - start
        route = request.scope.get("route")
        route_label = getattr(route, "path", "unmatched")
        status = response.status_code
        if path not in SILENT_PATHS:
            HTTP_REQUESTS.labels(method=method, route=route_label, status=str(status)).inc()
            HTTP_LATENCY.labels(method=method, route=route_label).observe(elapsed)
            level = logging.ERROR if status >= 500 else logging.WARNING if status >= 400 else logging.INFO
            log_event(
                level,
                "request completed",
                method=method,
                path=path,
                route=route_label,
                status=status,
                duration_ms=round(elapsed * 1000, 2),
                client_ip=request.headers.get("x-real-ip") or (request.client.host if request.client else None),
                user_agent=request.headers.get("user-agent"),
            )
        response.headers["X-Request-ID"] = request_id
        if trace_id:
            response.headers["X-Trace-ID"] = trace_id
        return response
    finally:
        HTTP_IN_PROGRESS.labels(method=method).dec()
        request_id_ctx.reset(token)


# ----------------------------------------------------------------------------
# Служебные эндпоинты
# ----------------------------------------------------------------------------
@app.get("/livez")
async def livez() -> dict[str, str]:
    return {"status": "alive"}


@app.get("/health")
async def health() -> JSONResponse:
    try:
        async with pool.connection(timeout=2) as conn:
            await conn.execute("SELECT 1")
        return JSONResponse({"status": "ok", "db": "up", "version": APP_VERSION})
    except Exception as exc:  # noqa: BLE001
        log_event(logging.WARNING, "health check: db down", error=str(exc))
        return JSONResponse({"status": "degraded", "db": "down", "version": APP_VERSION}, status_code=503)


@app.get("/metrics")
async def metrics() -> Response:
    return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)


# ----------------------------------------------------------------------------
# Бизнес-API (+ chaos-инъекции для всех /api/*)
# ----------------------------------------------------------------------------
async def chaos_guard() -> None:
    if not chaos.active():
        return
    if chaos.extra_latency_s > 0:
        await asyncio.sleep(chaos.extra_latency_s)
    if random.random() < chaos.error_rate:  # noqa: S311 - не криптография
        trace.get_current_span().add_event("chaos.injected_failure", {"chaos.error_rate": chaos.error_rate})
        log_event(logging.WARNING, "chaos: injected failure", error_rate=chaos.error_rate)
        raise HTTPException(status_code=503, detail="chaos: injected failure")


api = APIRouter(prefix="/api", dependencies=[Depends(chaos_guard)])


class ItemIn(BaseModel):
    name: str = Field(min_length=1, max_length=200)


@api.get("/items")
async def list_items(limit: int = Query(20, ge=1, le=200)) -> list[dict[str, Any]]:
    return await db_query(
        "select_items",
        "SELECT id, name, created_at FROM items ORDER BY id DESC LIMIT %s",
        (limit,),
    )


@api.get("/items/{item_id}")
async def get_item(item_id: int) -> dict[str, Any]:
    rows = await db_query("select_item", "SELECT id, name, created_at FROM items WHERE id = %s", (item_id,))
    if not rows:
        raise HTTPException(status_code=404, detail="item not found")
    return rows[0]


@api.post("/items", status_code=201)
async def create_item(item: ItemIn) -> dict[str, Any]:
    rows = await db_query(
        "insert_item",
        "INSERT INTO items (name) VALUES (%s) RETURNING id, name, created_at",
        (item.name,),
    )
    ITEMS_CREATED.inc()
    return rows[0]


@api.get("/slow")
async def slow(ms: int = Query(1000, ge=0, le=10000)) -> dict[str, Any]:
    await asyncio.sleep(ms / 1000)
    return {"slept_ms": ms}


@api.get("/error")
async def error(
    code: int = Query(500, ge=400, le=599),
    probability: float = Query(1.0, ge=0.0, le=1.0),
) -> dict[str, Any]:
    if random.random() < probability:  # noqa: S311
        log_event(logging.WARNING, "synthetic error requested", code=code)
        raise HTTPException(status_code=code, detail="synthetic error")
    return {"status": "lucky", "probability": probability}


def burn_cpu(ms: int) -> int:
    deadline = time.perf_counter() + ms / 1000
    counter = 0
    while time.perf_counter() < deadline:
        counter += 1
    return counter


@api.get("/cpu")
async def cpu(ms: int = Query(200, ge=1, le=2000)) -> dict[str, Any]:
    iterations = await asyncio.to_thread(burn_cpu, ms)
    return {"burned_ms": ms, "iterations": iterations}


app.include_router(api)


# ----------------------------------------------------------------------------
# Chaos-управление (снаружи закрыто nginx: location /admin/ -> 403)
# ----------------------------------------------------------------------------
class ChaosIn(BaseModel):
    error_rate: float = Field(0.5, ge=0.0, le=1.0)
    extra_latency_ms: int = Field(0, ge=0, le=10000)
    duration_s: int = Field(300, ge=1, le=3600)


@app.get("/admin/chaos")
async def chaos_get() -> dict[str, Any]:
    return chaos.as_dict()


@app.post("/admin/chaos")
async def chaos_set(cfg: ChaosIn) -> dict[str, Any]:
    chaos.set(cfg.error_rate, cfg.extra_latency_ms, cfg.duration_s)
    log_event(logging.WARNING, "chaos mode enabled", **cfg.model_dump())
    return chaos.as_dict()


@app.delete("/admin/chaos")
async def chaos_reset() -> dict[str, Any]:
    chaos.reset()
    log_event(logging.WARNING, "chaos mode disabled")
    return chaos.as_dict()


class CardinalityIn(BaseModel):
    # Верхняя граница защищает сам demo-app: 20000 рядов ≈ 1.5 МБ ответа /metrics.
    series: int = Field(5000, ge=1, le=20000)
    duration_s: int = Field(300, ge=1, le=3600)


@app.post("/admin/chaos/cardinality")
async def chaos_cardinality_set(cfg: CardinalityIn) -> dict[str, Any]:
    chaos.set_cardinality(cfg.series, cfg.duration_s)
    log_event(logging.WARNING, "chaos: cardinality explosion enabled", **cfg.model_dump())
    return chaos.as_dict()


@app.delete("/admin/chaos/cardinality")
async def chaos_cardinality_reset() -> dict[str, Any]:
    chaos.clear_cardinality()
    log_event(logging.WARNING, "chaos: cardinality series removed")
    return chaos.as_dict()


if __name__ == "__main__":
    uvicorn.run(
        app,
        host="0.0.0.0",  # noqa: S104 - внутри контейнера
        port=int(os.getenv("PORT", "8000")),
        log_config=None,
        access_log=False,
        proxy_headers=True,
        forwarded_allow_ips="*",
        server_header=False,
        workers=1,
    )
