FROM python:3.11-slim-bookworm
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
COPY templates/ templates/
# Escape uploaded filenames before inserting rows via innerHTML.
RUN python - <<'PY'
from pathlib import Path
p = Path("templates/index.html")
html = p.read_text()
field = "${r.filename}"
assert html.count(field) == 1, "Review filename rendering in index.html"
p.write_text(html.replace(field, """${String(r.filename).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;")}"""))
PY
USER 10002:10002
EXPOSE 8000
HEALTHCHECK --interval=15s --timeout=5s --start-period=15s --retries=3 CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health',timeout=4).close()"
CMD ["gunicorn","--bind","0.0.0.0:8000","--workers","1","--threads","2","--access-logfile","-","--error-logfile","-","app:app"]
