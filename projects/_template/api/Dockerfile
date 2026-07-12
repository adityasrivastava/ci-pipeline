FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt requirements-dev.txt ./
RUN pip install --no-cache-dir -r requirements.txt -r requirements-dev.txt

COPY app.py .
COPY tests/ tests/

# Language-agnostic pattern: put your test command in a RUN step.
# Non-zero exit fails the build immediately (no separate test stage or extra image).
RUN echo "=== [unit-test] START ===" && \
    python -m pytest tests/ -v --tb=short && \
    echo "=== [unit-test] PASSED ==="

EXPOSE 8000
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
