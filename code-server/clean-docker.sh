#!/bin/bash
echo "Pruning nested Docker data..."
DOCKER_HOST=unix:///var/run/docker-nested.sock docker system prune -af --volumes
echo "Cleanup complete."
