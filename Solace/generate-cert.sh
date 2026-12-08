#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p certs data
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \\
  -keyout certs/server.key \\
  -out certs/server.crt \\
  -subj "/CN=localhost" \\
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
cat certs/server.crt certs/server.key > certs/server.pem
chmod 600 certs/server.key certs/server.pem
echo "Created certs/server.pem"
