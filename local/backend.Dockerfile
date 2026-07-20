FROM python:3.12-slim
WORKDIR /app
COPY gcp-two-tier-user-portal/backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY gcp-two-tier-user-portal/backend/ .
EXPOSE 5000
CMD ["sh", "-c", "python seed.py && gunicorn --workers 2 --bind 0.0.0.0:5000 app:app"]
