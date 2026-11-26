# syntax=docker/dockerfile:1.7

# Frozen by the semester version manifest. Students may override this build
# argument only with another instructor-approved digest.
ARG PYTHON_IMAGE=python:3.12-slim@sha256:44ff437bba879d4941b710a369a8f19266aea34b29002807f0c487fabc9eec9b

FROM ${PYTHON_IMAGE} AS builder
ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONDONTWRITEBYTECODE=1
WORKDIR /build
COPY requirements.txt ./


RUN pip install --require-hashes --prefix=/install -r requirements.txt


FROM ${PYTHON_IMAGE} AS runtime

ARG APP_VERSION
ARG GIT_SHA
ARG SOURCE_URL
LABEL org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.source="${SOURCE_URL}" \
      org.opencontainers.image.revision="${GIT_SHA}"

ENV GIT_SHA="${GIT_SHA}" \
    APP_VERSION="${APP_VERSION}"
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 app \
    && useradd --uid 10001 --gid 10001 app

COPY --from=builder /install /usr/local
WORKDIR /app
COPY wsgi.py gunicorn.conf.py ./
COPY app/ app/

USER 10001:10001
EXPOSE 8000

# docker stop envoie SIGTERM : Gunicorn (PID 1) l'intercepte et s'arrête proprement.
HEALTHCHECK --interval=30s --timeout=3s \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/healthz', timeout=2)"]

CMD ["gunicorn", "-c", "gunicorn.conf.py", "wsgi:application"]
