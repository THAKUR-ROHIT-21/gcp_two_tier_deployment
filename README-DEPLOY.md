# GCP Two-Tier User Portal

This project creates everything with Terraform:

- Custom VPC and separate frontend/backend subnets
- Public frontend Ubuntu VM with Nginx
- Private backend Ubuntu VM with Flask, Gunicorn, and MongoDB 8
- Cloud NAT for the private VM
- Firewall rules
- Terraform-generated SSH key
- Website and API deployment through VM startup scripts

## 1. Prerequisites

Install Terraform and Google Cloud CLI, then authenticate:

```bash
gcloud auth application-default login
gcloud config set project project-03803aec-3f89-45cb-896
```

The project must already exist, billing must be enabled, and your account must have permission to enable APIs and create Compute Engine resources.

## 2. Test locally

Docker Desktop or Docker Engine with Compose is required.

```bash
chmod +x run-local.sh stop-local.sh
./run-local.sh
```

Open:

```text
http://localhost:8080
```

Demo login:

```text
rohit@example.com
Password@123
```

Local MongoDB URI:

```text
mongodb://127.0.0.1:27017/gcp_user_portal
```

Stop local containers:

```bash
./stop-local.sh
```

## 3. Deploy to GCP

Only run:

```bash
terraform init
terraform plan
terraform apply
```

Type `yes` when Terraform asks for approval.

After apply, Terraform prints:

- Website URL
- Frontend external IP
- Frontend SSH command
- Backend SSH command through the frontend bastion
- MongoDB SSH tunnel command

Show outputs again:

```bash
terraform output
```

Open the website:

```bash
terraform output -raw website_url
```

Connect to frontend:

```bash
$(terraform output -raw frontend_ssh_command)
```

Connect directly to private backend through the frontend VM:

```bash
$(terraform output -raw backend_ssh_command)
```

## 4. Connect MongoDB from your computer

Keep this command running in one terminal:

```bash
$(terraform output -raw mongodb_tunnel_command)
```

Then use MongoDB Compass or mongosh with:

```text
mongodb://127.0.0.1:27017/gcp_user_portal
```

MongoDB is not exposed to the public internet. The connection goes through the frontend VM SSH tunnel.

## 5. Troubleshooting

Frontend startup log:

```bash
sudo tail -f /var/log/gcp-user-portal-frontend-startup.log
```

Backend startup log:

```bash
sudo tail -f /var/log/gcp-user-portal-backend-startup.log
sudo systemctl status gcp-user-portal
sudo systemctl status mongod
```

Destroy all GCP resources:

```bash
terraform destroy
```

## Security note

Terraform creates the SSH private key at `keys/gcp-user-portal.pem`. The private key is also stored in Terraform state, so protect the project directory and never commit `terraform.tfstate` or the `keys/` directory to Git.
