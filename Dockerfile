FROM python:3.13-slim

WORKDIR /app

# Install the "ping" tool that the app uses
RUN apt-get update \
    && apt-get install -y --no-install-recommends iputils-ping \
    && rm -rf /var/lib/apt/lists/*

# Install Flask, the web framework
RUN pip install --no-cache-dir flask==3.1.3

COPY app.py .

EXPOSE 5000

# FIX 4: create an ordinary user and run the app as that user, not as root.
RUN useradd --create-home --uid 10001 appuser
USER appuser

CMD ["flask", "run", "--host=0.0.0.0", "--port=5000"]