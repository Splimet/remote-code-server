# Remote Code Server

A robust, cloud-ready development environment powered by `code-server` (VS Code), featuring integrated Docker-in-Docker (DinD) capabilities and an SSL-secured Nginx reverse proxy.

## Project Overview

This project provides a complete, portable IDE accessible via a web browser. It's designed for developers who need a consistent environment across devices with the ability to build and run Docker containers directly from within the IDE.

### Core Technologies
- **code-server (v4.x)**: Browser-based VS Code IDE.
- **Docker-in-Docker (DinD)**: Nested Docker daemon using the `overlay2` storage driver.
- **Nginx**: Reverse proxy with SSL termination via Let's Encrypt.
- **Pre-installed Tools**: Node.js (via NVM), Docker CLI, Docker Compose, and `gemini-cli`.

## Architecture & Services

The environment is orchestrated using `docker-compose`:

1.  **`code-server`**:
    - **Base Image**: `codercom/code-server`
    - **Privileges**: Runs in `privileged` mode to support nested Docker.
    - **Entrypoint**: `code-server/custom-entrypoint.sh` starts a background `dockerd`.
    - **Socket**: Nested Docker uses `unix:///var/run/docker-nested.sock`.

2.  **`nginx`**:
    - Handles SSL/TLS termination for `splimet.ru`.
    - Proxies traffic to the `code-server` service on port `8080`.
    - Integrated with Certbot for automated certificate management.

## Setup & Running

### Building and Starting
```bash
# Build the code-server image and start all services
docker-compose up -d --build
```

### Accessing the IDE
Once started, the IDE is available at `https://splimet.ru` (as configured in `nginx.conf`).

## Development Guidelines

### Docker-in-Docker (DinD) Usage
To use Docker within the terminal of `code-server`, the `DOCKER_HOST` environment variable is automatically set to `unix:///var/run/docker-nested.sock`.
- **Note**: The nested daemon uses the `overlay2` storage driver for efficiency and layer sharing.
- **Persistence**: Docker data is persisted in a named volume `docker-data`.

### Volume Management
- `./projects`: Main workspace for development projects.
- `./share/code-server`: Persists extensions, user settings, and VS Code history.
- `./config/code-server`: Persists server configuration (`config.yaml`).
- `docker-data`: (Named volume) Persists nested Docker images and containers.

## Project Conventions

- **Security**: Never expose the `code-server` password or SSL private keys in logs or commits.
- **Efficiency**: Avoid looking into the `/projects` directory unless specifically tasked, to keep context usage low.
- **Task Focus**: Execute only the assigned task as per user instructions.

---
*Note: This file is used as instructional context for Gemini CLI.*
