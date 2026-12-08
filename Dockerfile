FROM python:3.12-alpine3.24@sha256:c5ba3deef00c7758561a0f03c26f44f10589263d40e732b8748e0d1f38f6dd89 AS app
ARG BUILD_REVISION=development
LABEL org.opencontainers.image.source="https://github.com/3115a083/obsidian-mcp" \
      org.opencontainers.image.version="2.2.1" \
      org.opencontainers.image.revision=$BUILD_REVISION
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 HOME=/tmp BUILD_REVISION=$BUILD_REVISION
WORKDIR /app
RUN apk upgrade --no-cache
COPY requirements.txt ./
RUN pip install --no-cache-dir --require-hashes -r requirements.txt
COPY app.py auth.py bridge.py connection.py deployment.py settings.py state.py ui.py vault.py web.py worker.py ./
USER 568:568
EXPOSE 8000
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000", "--no-access-log", "--no-proxy-headers"]

FROM nginx:1.30.7-alpine@sha256:caf4e1e032a20f9c3c5e28fc7f25ffd768ad8677b4975c54193075997b3a97e3 AS gateway
ARG BUILD_REVISION=development
LABEL org.opencontainers.image.source="https://github.com/3115a083/obsidian-mcp" \
      org.opencontainers.image.revision=$BUILD_REVISION
# Apply Alpine security updates before scanning and publishing the pinned base.
RUN apk upgrade --no-cache
COPY nginx.conf /etc/nginx/nginx.conf
USER 568:568
