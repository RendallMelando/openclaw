#!/bin/bash

# Always run from the openclaw directory 
cd /home/rendall/openclaw

echo "Checking Docker daemon..."

# Check if docker is responding
if ! docker ps >/dev/null 2>&1; then
    echo "Docker is not running. Starting Docker service..."
    sudo service docker start

    echo "Waiting for Docker to become ready..."
    # Loop until docker responds
    until docker ps >/dev/null 2>&1; do
        sleep 1
    done

    echo "Docker is now running."
else
    echo "Docker is already running."
fi

echo "Starting OpenClaw + LibreTranslate..."
docker compose -f docker-compose.local.yml up -d
echo "OpenClaw + LibreTranslate started."
