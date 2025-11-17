#!/bin/sh
set -e

# Path where nginx serves files
WWW_DIR=/usr/share/nginx/html
ENV_FILE=${WWW_DIR}/env-config.js

# Compose runtime environment variables into a JS file
cat > $ENV_FILE <<EOF
// This file is generated at container start
window.__ENV__ = {
  REACT_APP_API_BASE: "${REACT_APP_API_BASE:-}",
  OTHER_ENV: "${OTHER_ENV:-}"
};
EOF

# optional: show content in logs for debugging (comment out in prod)
echo "---- Runtime config ----"
cat $ENV_FILE
echo "------------------------"

# exec CMD from Dockerfile (nginx)
exec "$@"
