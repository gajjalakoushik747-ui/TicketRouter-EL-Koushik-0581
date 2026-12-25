FROM python:3.11-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# Install download and extraction tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl unzip \
    && rm -rf /var/lib/apt/lists/*

# Install application dependencies
COPY requirements-serve.txt .

RUN pip install --no-cache-dir -r requirements-serve.txt

# Install CPU-only PyTorch
RUN pip install --no-cache-dir \
    torch --index-url https://download.pytorch.org/whl/cpu

# Copy backend and model source code
COPY app/ ./app/
COPY src/ ./src/

# Download production model from GitHub Release
RUN mkdir -p models && \
    curl -fL \
    "https://github.com/gajjalakoushik747-ui/TicketRouter-EL-Koushik-0581/releases/download/model-v1.0.3/ticketrouter-model-v1.zip" \
    -o /tmp/ticketrouter-model.zip && \
    unzip -q /tmp/ticketrouter-model.zip -d models && \
    test -f models/config.json && \
    test -f models/model.pt && \
    test -f models/featurizer.json && \
    test -f models/weights.npz && \
    rm /tmp/ticketrouter-model.zip

# Start FastAPI server
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
