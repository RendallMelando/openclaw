#!/bin/bash

# Always run from the openclaw directory
cd /home/rendall/openclaw

echo "Stopping OpenClaw + LibreTranslate..."
docker compose -f docker-compose.local.yml down
echo "OpenClaw + LibreTranslate stopped."