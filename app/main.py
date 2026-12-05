import json
import logging
import time
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.responses import Response
from prometheus_client import (
    CONTENT_TYPE_LATEST,
    Counter,
    Histogram,
    generate_latest,
)

from app.config import settings


# JSON structured logging
class JSONFormatter(logging.Formatter):
    def format(self, record):
        log_data = {
            "timestamp": self.formatTime(record),
            "level": record.levelname,
            "message": record.getMessage(),
        }

        if hasattr(record, "request_path"):
            log_data["path"] = record.request_path

        return json.dumps(log_data)


handler = logging.StreamHandler()
handler.setFormatter(JSONFormatter())

logger = logging.getLogger("careguide")
logger.handlers.clear()
logger.addHandler(handler)
logger.setLevel(settings.log_level.upper())
logger.propagate = False


# Prometheus metrics
REQUEST_COUNT = Counter(
    "careguide_http_requests_total",
    "Total HTTP requests",
    ["method", "path", "status"],
)

ERROR_COUNT = Counter(
    "careguide_http_errors_total",
    "Total HTTP error responses",
    ["method", "path", "status"],
)

REQUEST_LATENCY = Histogram(
    "careguide_http_request_duration_seconds",
    "HTTP request latency in seconds",
    ["method", "path"],
    buckets=(0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5),
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info("Application started")
    yield
    logger.info("Application shutting down")


app = FastAPI(
    title=settings.name,
    version=settings.version,
    lifespan=lifespan,
)


@app.middleware("http")
async def metrics_and_logging_middleware(request: Request, call_next):
    start_time = time.perf_counter()
    status_code = 500

    try:
        response = await call_next(request)
        status_code = response.status_code
        return response

    except Exception:
        logger.exception("Unhandled request exception")
        raise

    finally:
        duration = time.perf_counter() - start_time
        path = request.url.path
        method = request.method

        REQUEST_COUNT.labels(
            method=method,
            path=path,
            status=str(status_code),
        ).inc()

        if status_code >= 400:
            ERROR_COUNT.labels(
                method=method,
                path=path,
                status=str(status_code),
            ).inc()

        REQUEST_LATENCY.labels(
            method=method,
            path=path,
        ).observe(duration)

        logger.info(
            "HTTP request completed",
            extra={"request_path": path},
        )


@app.get("/")
async def root():
    return {
        "message": "Hello from DevOps Task!",
        "status": "running",
        "version": settings.version,
    }


@app.get("/health")
async def health():
    return {
        "status": "healthy",
        "environment": settings.environment,
    }


@app.get("/metrics", include_in_schema=False)
async def metrics():
    return Response(
        content=generate_latest(),
        media_type=CONTENT_TYPE_LATEST,
    )
