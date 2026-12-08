FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY relay.py .
ENV PORT=8080 PYTHONUNBUFFERED=1
EXPOSE 8080
USER 65534:65534
CMD ["python", "relay.py"]
