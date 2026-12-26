FROM python:3.12-slim-bookworm@sha256:632b142d1919e68b62ff253ce73cec78dc0ea7ae7809f096f50e36311ac3d0b2 AS base
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --root-user-action=ignore -r requirements.txt

FROM base AS test
COPY requirements-dev.txt .
RUN pip install -q --no-cache-dir --root-user-action=ignore -r requirements-dev.txt
COPY . .
RUN pytest -q -m "not integration and not network"

FROM base
COPY app ./app
COPY static ./static
COPY templates ./templates
COPY run.py .
RUN useradd --create-home --uid 10001 appuser
USER appuser
EXPOSE 8080
CMD ["gunicorn", "--workers", "2", "--threads", "4", "--timeout", "120", \
     "--bind", "0.0.0.0:8080", "--access-logfile", "-", "run:app"]
