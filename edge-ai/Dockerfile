FROM python:3.11-slim-bookworm

LABEL author="Khafi Akbar Velayathie"
LABEL nim="2505110022"
LABEL description="UAS Edge AI Face Detection Worker"

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    DATA_DIR=/app/data \
    MAX_UPLOAD_MB=10 \
    PORT=5000

WORKDIR /app

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    libglib2.0-0 \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd --gid 10001 edgegroup && \
    useradd --uid 10001 --gid 10001 \
    --create-home --shell /usr/sbin/nologin edgeuser

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY app.py face_detector.py ./
COPY models/ ./models/

RUN mkdir -p /app/data && \
    chown 10001:10001 /app/data && \
    chmod 770 /app/data

USER 10001:10001

EXPOSE 5000

HEALTHCHECK --interval=15s --timeout=5s --start-period=30s --retries=3 \
    CMD python -c "import urllib.request,json; assert json.load(urllib.request.urlopen('http://127.0.0.1:5000/health',timeout=4))['model_ready']" || exit 1

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "--threads", "1", "--timeout", "120", "--access-logfile", "-", "--error-logfile", "-", "app:app"]
