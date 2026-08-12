#!/bin/sh

mkdir -p /etc/nginx/ssl

if [ ! -f /etc/nginx/ssl/inception.crt ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=FR/ST=GrandEst/L=Mulhouse/O=42/OU=42/CN=avauclai.42.fr/emailAddress=avauclai@student.42.fr"
fi

exec nginx -g "daemon off;"
