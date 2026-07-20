#!/bin/bash
set -euo pipefail
exec > >(tee /var/log/gcp-user-portal-frontend-startup.log) 2>&1
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y nginx curl

install -d -m 0755 /var/www/gcp-user-portal
printf '%s' '${index_html_b64}' | base64 -d > /var/www/gcp-user-portal/index.html
printf '%s' '${app_js_b64}' | base64 -d > /var/www/gcp-user-portal/app.js
printf '%s' '${style_css_b64}' | base64 -d > /var/www/gcp-user-portal/style.css
chown -R www-data:www-data /var/www/gcp-user-portal

cat > /etc/nginx/sites-available/gcp-user-portal <<'NGINX'
server {
    listen 80;
    listen [::]:80;
    server_name _;

    root /var/www/gcp-user-portal;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://${backend_ip}:5000/api/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 10s;
        proxy_read_timeout 30s;
    }
}
NGINX

rm -f /etc/nginx/sites-enabled/default
ln -sf /etc/nginx/sites-available/gcp-user-portal /etc/nginx/sites-enabled/gcp-user-portal
nginx -t
systemctl enable --now nginx
systemctl restart nginx

for i in $(seq 1 60); do
  curl --fail http://${backend_ip}:5000/api/health && exit 0
  sleep 5
done

exit 1
