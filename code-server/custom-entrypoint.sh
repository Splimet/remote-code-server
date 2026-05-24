#!/bin/bash

# 0. Cleanup stale files from previous runs to ensure fresh start on restart
echo "Cleaning up stale Docker files..."
sudo rm -f /var/run/docker-nested.pid
sudo rm -f /var/run/docker-nested.sock

# 1. Start isolated dockerd (DinD)
echo "Starting nested Docker daemon..."
sudo nohup /usr/sbin/dockerd \
  --storage-driver=vfs \
  --host=unix:///var/run/docker-nested.sock \
  --pidfile=/var/run/docker-nested.pid \
  --log-opt max-size=10m \
  --log-opt max-file=3 \
  > /tmp/dockerd.log 2>&1 &

# 2. Wait for nested socket
for i in {1..15}; do
    if [ -S /var/run/docker-nested.sock ]; then
        break
    fi
    echo "Waiting for docker-nested.sock... ($i)"
    sleep 2
done

# 3. Set permissions and standard socket link
if [ -S /var/run/docker-nested.sock ]; then
    sudo chmod 666 /var/run/docker-nested.sock
    echo "Nested Docker daemon started successfully."
    
    # Bind mount to default socket location for better tool compatibility
    # This allows standard docker commands and extensions to work without DOCKER_HOST
    if [ ! -S /var/run/docker.sock ]; then
        sudo touch /var/run/docker.sock
    fi
    # Use mount --bind to redirect standard socket to our nested one
    sudo mount --bind /var/run/docker-nested.sock /var/run/docker.sock
    sudo chmod 666 /var/run/docker.sock
    
    export DOCKER_HOST=unix:///var/run/docker-nested.sock
    
    # Add to .bashrc if not already there
    if ! grep -q "DOCKER_HOST" ~/.bashrc; then
        echo "export DOCKER_HOST=unix:///var/run/docker-nested.sock" >> ~/.bashrc
    fi
    if ! grep -q "alias clean-docker" ~/.bashrc; then
        echo "alias clean-docker='/usr/local/bin/clean-docker.sh'" >> ~/.bashrc
    fi

    # Optional: uncomment to clean up old images/containers on every start
    # /usr/local/bin/clean-docker.sh
else
    echo "Failed to start nested Docker daemon. Check /tmp/dockerd.log"
    sudo cat /tmp/dockerd.log
fi

# Ensure coder user has rights to the shared volume
sudo chown -R coder:coder /home/coder/.local/share/code-server

exec dumb-init /usr/bin/entrypoint.sh "$@"
