#!/usr/bin/env sh

set -eu

mkdir -p /var/www/html/data

if [ -n "${CERTIFICATE_BASE64:-}" ]; then
    printf '%s' "$CERTIFICATE_BASE64" | base64 -d > /var/www/html/data/cert.pem
    chmod 600 /var/www/html/data/cert.pem
fi

if [ -n "${LOGO_BASE64:-}" ]; then
    printf '%s' "$LOGO_BASE64" | base64 -d > /var/www/html/data/logo.png
    chmod 644 /var/www/html/data/logo.png
fi

ARGS="--host 0.0.0.0 --port ${PORT:-8000}"

# symfony bootstrap
ARGS="$ARGS --bootstrap=symfony --app-env=$APP_ENV --logging=0 --debug=0"

# make sure static-directory is not served by php-pm
ARGS="$ARGS --static-directory=''"

# no limits
ARGS="$ARGS --max-execution-time 0"

# increase body buffer for large payloads (logo base64, etc). Default is 64KB.
ARGS="$ARGS --request-body-buffer=524288"

php vendor/bin/ppm start $ARGS $@
