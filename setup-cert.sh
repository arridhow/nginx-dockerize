#!/bin/bash
# Usage: 
# chmod +x setup-cert.sh
# ./setup-cert.sh domain1.com [domain2.com ...]

if [ "$#" -lt 1 ]; then
  echo "Usage: $0"
  exit 1
fi

EMAIL="hey@arridhow.com"    # change to your email
WEBROOT="./certbot"         # mapped to /var/www/certbot in Nginx
mkdir -p "$WEBROOT"
mkdir -p ./ssl

# Start temporary nginx for ACME challenge on port 8080
docker run -d --name temp-nginx-certbot \
  -v "./certbot:/var/www/certbot" \
  -p 8080:80 nginx:alpine

# Build domain arguments for certbot
DOMAINS=""
for domain in "$@"; do
  DOMAINS="$DOMAINS -d $domain"
done

# Request certificate
docker run --rm \
  -v "./certbot:/var/www/certbot" \
  -v "./ssl:/etc/letsencrypt" \
  certbot/certbot certonly \
  --webroot \
  --webroot-path /var/www/certbot \
  --email "$EMAIL" \
  --agree-tos \
  --no-eff-email \
  $DOMAINS \
  --http-01-port 8080

# Stop temporary nginx
docker stop temp-nginx-certbot
docker rm temp-nginx-certbot

echo "Certificate issued! Configure your main nginx container to use it."