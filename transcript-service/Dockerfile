# Dockerfile for InsightSphere Transcript Service
# Optimized for Azure Speech SDK + Whisper API

FROM python:3.11-slim

# Install system dependencies for Azure Speech SDK
RUN apt-get update && apt-get install -y \
    ffmpeg \
    libssl-dev \
    libasound2 \
    wget \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Expose port
EXPOSE 8000

# Environment variables (set these in your deployment platform)
# ENV OPENAI_API_KEY=""
# ENV AZURE_SPEECH_KEY=""
# ENV AZURE_SPEECH_REGION="westus2"

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:8000/health')"

# Start服务
CMD ["python", "main_final.py"]
