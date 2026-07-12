FROM python:3.12-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY requirements.txt requirements-dev.txt ./
RUN pip install --no-cache-dir -r requirements.txt -r requirements-dev.txt

COPY app.py .
COPY static/ static/
COPY templates/ templates/
COPY tests/ tests/

# Language-agnostic pattern: RUN your test command here; failure fails the build immediately.
RUN echo "=== [unit-test] START ===" && \
    python -m pytest tests/ -v --tb=short && \
    echo "=== [unit-test] PASSED ==="

EXPOSE 5000

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "app:app"]
