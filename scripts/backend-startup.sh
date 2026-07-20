#!/bin/bash
set -euo pipefail
exec > >(tee /var/log/gcp-user-portal-backend-startup.log) 2>&1
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y curl gnupg ca-certificates python3 python3-venv python3-pip

curl -fsSL https://www.mongodb.org/static/pgp/server-8.0.asc \
  | gpg --dearmor --yes -o /usr/share/keyrings/mongodb-server-8.0.gpg

echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg] https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/8.0 multiverse" \
  > /etc/apt/sources.list.d/mongodb-org-8.0.list

apt-get update -y
apt-get install -y mongodb-org

# MongoDB is reachable only on the private VPC IP. GCP firewall permits it only from the frontend VM.
sed -i 's/^  bindIp:.*$/  bindIp: 127.0.0.1,10.0.2.10/' /etc/mongod.conf
systemctl enable --now mongod
systemctl restart mongod

install -d -m 0755 /opt/gcp-user-portal/backend
printf '%s' '${app_py_b64}' | base64 -d > /opt/gcp-user-portal/backend/app.py
printf '%s' '${seed_py_b64}' | base64 -d > /opt/gcp-user-portal/backend/seed.py
printf '%s' '${requirements_b64}' | base64 -d > /opt/gcp-user-portal/backend/requirements.txt

cd /opt/gcp-user-portal/backend
python3 -m venv venv
./venv/bin/pip install --upgrade pip
./venv/bin/pip install -r requirements.txt

cat > .env <<ENV
MONGO_URI=mongodb://127.0.0.1:27017/
MONGO_DB=gcp_user_portal
JWT_SECRET=${jwt_secret}
ENV

./venv/bin/python seed.py

cat > /etc/systemd/system/gcp-user-portal.service <<'SERVICE'
[Unit]
Description=GCP User Portal Flask API
After=network-online.target mongod.service
Wants=network-online.target
Requires=mongod.service

[Service]
Type=simple
User=root
WorkingDirectory=/opt/gcp-user-portal/backend
EnvironmentFile=/opt/gcp-user-portal/backend/.env
ExecStart=/opt/gcp-user-portal/backend/venv/bin/gunicorn --workers 3 --bind 0.0.0.0:5000 app:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now gcp-user-portal

for i in $(seq 1 30); do
  curl --fail http://127.0.0.1:5000/api/health && exit 0
  sleep 5
done

systemctl status gcp-user-portal --no-pager
exit 1
