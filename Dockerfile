FROM public.ecr.aws/debian/debian:trixie-slim

WORKDIR /app

ENV UV_COMPILE_BYTECODE=1
ENV UV_LINK_MODE=copy
ENV UV_CACHE_DIR=/app/.cache/uv

ENV PROMETHEUS_MULTIPROC_DIR=/tmp/prometheus
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

RUN --mount=from=ghcr.io/astral-sh/uv:0.9.18,source=/uv,target=/bin/uv \
    set -ex \
        && mkdir -p "$PROMETHEUS_MULTIPROC_DIR" \
        && uv python install 3.14

COPY pyproject.toml uv.lock ./

RUN --mount=type=cache,target=/app/.cache/uv \
    --mount=from=ghcr.io/astral-sh/uv:0.9.18,source=/uv,target=/bin/uv \
    uv sync --frozen --no-dev --no-install-project --python 3.14

COPY src/ ./src/
COPY README.md ./

RUN --mount=type=cache,target=/app/.cache/uv \
    --mount=from=ghcr.io/astral-sh/uv:0.9.18,source=/uv,target=/bin/uv \
    uv sync --frozen --no-dev --python 3.14

WORKDIR /app/src

EXPOSE 8000

ENTRYPOINT ["/app/.venv/bin/python3.14", "-m", "gunicorn", "server.asgi:application", "-c", "conf.d/gunicorn.conf.py"]
