# GCP Two-Tier User File Portal

Architecture:

Internet → Frontend VM (public) → Backend VM (private) → MongoDB

## Important networking rule

The browser must not call the backend VM private IP directly. Nginx on the
frontend VM exposes `/api/` and proxies the request internally to the backend
VM private IP.

## Demo login

- Email: `rohit@example.com`
- Password: `Password@123`

## Backend VM installation

```bash
sudo apt update
sudo apt install -y python3-venv python3-pip mongodb-org
sudo mkdir -p /opt/gcp-user-portal
sudo chown -R $USER:$USER /opt/gcp-user-portal
```

Copy the `backend` directory to:

```bash
/opt/gcp-user-portal/backend
```

Then run:

```bash
cd /opt/gcp-user-portal/backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
nano .env
python seed.py
gunicorn --bind 0.0.0.0:5000 app:app
```

Test on the backend VM:

```bash
curl http://127.0.0.1:5000/api/health
```

For systemd:

```bash
sudo cp gcp-user-portal.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now gcp-user-portal
sudo systemctl status gcp-user-portal
```

## Frontend VM installation

```bash
sudo apt update
sudo apt install -y nginx
sudo mkdir -p /var/www/gcp-user-portal
sudo cp frontend/* /var/www/gcp-user-portal/
```

Edit the Nginx file and replace `10.0.2.10` with the actual backend internal IP:

```bash
sudo cp nginx/gcp-user-portal.conf /etc/nginx/sites-available/gcp-user-portal
sudo ln -s /etc/nginx/sites-available/gcp-user-portal /etc/nginx/sites-enabled/gcp-user-portal
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl restart nginx
```

Open:

```text
http://FRONTEND_EXTERNAL_IP
```

## GCP firewall rules

Allow:

1. Internet to frontend VM: TCP 80 and 443.
2. Your admin IP to required VMs: TCP 22.
3. Frontend VM to backend VM: TCP 5000.
4. Backend VM to MongoDB: TCP 27017.
5. Do not assign an external IP to the backend VM.
6. Do not expose MongoDB to the internet.

Use network tags such as:

- `frontend-server`
- `backend-server`
- `mongodb-server`

For production, store `JWT_SECRET` and database credentials in Google Secret
Manager, enable HTTPS, use strong passwords, and restrict firewall source tags.


## GCP services dashboard

After sign in, the dashboard displays searchable cards for Compute Engine, GKE,
Cloud Run, Cloud Storage, Cloud SQL, VPC, Load Balancing, IAM, Secret Manager,
Cloud Build, Monitoring, BigQuery, Vertex AI, and other common Google Cloud services.
