FROM python:3.13-slim

WORKDIR /app

# Minimal system libs needed by Pillow/opencv-python-headless/reportlab at runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender1 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN chmod +x start.sh

# Render (and most platforms) inject the listen port via $PORT at runtime
EXPOSE 8000

CMD ["./start.sh"]
