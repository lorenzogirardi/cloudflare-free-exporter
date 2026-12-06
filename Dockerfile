# Cloudflare free-plan exporter on the lg-python distroless image: no shell, no package manager, no curl, uid 65532.
# The exporter is standard library only (no wheels, no build stage), so the application is copied straight onto the
# base. Fixes for CPython, glibc, OpenSSL and the CA bundle come from a new lg-python, not from this repository.
ARG BASE_IMAGE=lgirardi/lg-python:3.15.2-20261206
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.title="cloudflare-free-exporter" \
      org.opencontainers.image.description="Prometheus exporter for the Cloudflare metrics a free account exposes" \
      org.opencontainers.image.source="https://github.com/lorenzogirardi/cloudflare-free-exporter" \
      org.opencontainers.image.base.name="lgirardi/lg-python"

WORKDIR /srv
COPY app/ /srv/app/
COPY pyproject.toml /srv/

# Prove at build time that every module of the application imports on this interpreter (RUN has no shell here)
RUN ["python3", "-c", "import app.exporter, app.collectors, app.cloudflare, app.metrics, app.queries, app.config"]

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=8080

EXPOSE 8080
# Health is checked by the Kubernetes probes (/healthz, /readyz): the image has no curl for a HEALTHCHECK.
ENTRYPOINT ["python3", "-m", "app.exporter"]
