#!/usr/bin/env bash
set -euo pipefail

docker compose up --build -d
printf '\nWebsite:  http://localhost:8080\n'
printf 'MongoDB:  mongodb://127.0.0.1:27017/gcp_user_portal\n'
printf 'Demo:     rohit@example.com / Password@123\n\n'
docker compose ps
