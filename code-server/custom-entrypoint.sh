#!/bin/bash


# 1. Start isolated dockerd (DinD)
echo "Starting nested Docker daemon..."
sudo nohup /usr/sbin/dockerd \
  --storage-driver=vfs \
  --host=unix:///var/run/docker-nested.sock \
  --pidfile=/var/run/docker-nested.pid \
  > /tmp/dockerd.log 2>&1 &

# 2. Wait for nested socket
for i in {1..10}; do
    [ -S /var/run/docker-nested.sock ] && break
    echo "Waiting for docker-nested.sock..."
    sleep 2
done

# 3. Set permissions for nested socket
if [ -S /var/run/docker-nested.sock ]; then
    sudo chmod 666 /var/run/docker-nested.sock
    echo "Nested Docker daemon started successfully."
    
    # Optional: Bind mount nested socket to default socket if host socket is NOT provided
    # Or just export DOCKER_HOST for the current session and user
    export DOCKER_HOST=unix:///var/run/docker-nested.sock
    
    # Add to .bashrc for future sessions if not already there
    if ! grep -q "DOCKER_HOST" ~/.bashrc; then
        echo "export DOCKER_HOST=unix:///var/run/docker-nested.sock" >> ~/.bashrc
    fi
else
    echo "Failed to start nested Docker daemon. Check /tmp/dockerd.log"
fi

# Ensure coder user has rights to the shared volume
sudo chown -R coder:coder /home/coder/.local/share/code-server

exec dumb-init /usr/bin/entrypoint.sh "$@"
