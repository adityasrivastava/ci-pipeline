#!/bin/sh
set -e

USERS_API="${BROWSER_USERS_API_URL:-http://localhost:8001}"
PRODUCTS_API="${BROWSER_PRODUCTS_API_URL:-http://localhost:8002}"

cat > /usr/share/nginx/html/config.js <<EOF
window.__USERS_API__ = "${USERS_API}";
window.__PRODUCTS_API__ = "${PRODUCTS_API}";
EOF

sed -i 's|</head>|<script src="/config.js"></script></head>|' /usr/share/nginx/html/index.html 2>/dev/null || true

exec "$@"
