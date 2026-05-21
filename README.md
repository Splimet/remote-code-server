# Remote Code Server with Nested DinD

A professional, self-hosted remote development environment featuring VS Code (`code-server`), integrated Docker-in-Docker (DinD) capabilities, and an SSL-secured Nginx reverse proxy.

## 🚀 Features

-   **Web-based IDE**: Access a full VS Code instance from any browser.
-   **Nested Docker (DinD)**: Build and run containers *inside* your IDE without exposing the host's Docker socket.
-   **Automatic SSL**: Nginx reverse proxy with Let's Encrypt / Certbot integration.
-   **Persistent Workspace**: Your projects, extensions, and VS Code settings are preserved across restarts.
-   **Dev-Ready**: Pre-installed Node.js (via NVM), Docker CLI, and Gemini CLI.

## 🏗️ Architecture

The project uses Docker Compose to orchestrate two primary services:

1.  **`code-server`**: The core IDE container.
    -   Runs a custom entrypoint to launch a nested `dockerd`.
    -   Uses the `vfs` storage driver for internal Docker stability.
2.  **`nginx-proxy`**: The gateway.
    -   Handles TLS termination.
    -   Proxies WebSocket and HTTP traffic to the IDE.

## 🛠️ Getting Started

### Prerequisites

-   Docker and Docker Compose installed on the host machine.
-   A domain name pointed to your server IP (configured as `splimet.ru` in this repo).

### Installation

1.  **Clone the repository**:
    ```bash
    git clone <repository-url>
    cd remote-code-server
    ```

2.  **Configure Nginx**:
    -   Update `nginx/nginx.conf` with your actual domain if it differs from `splimet.ru`.
    -   Ensure your SSL certificates are in `nginx/certs` or manage them via the integrated Certbot volume.

3.  **Launch the environment**:
    ```bash
    docker-compose up -d --build
    ```

4.  **Access the IDE**:
    Navigate to `https://your-domain.com`.

## 📂 Project Structure

```text
├── code-server/        # Dockerfile and custom entrypoint for the IDE
├── config/             # code-server configuration (config.yaml)
├── nginx/              # Nginx configuration and SSL certificates
├── projects/           # Your source code (mounted to /home/coder/projects)
├── share/              # VS Code extensions and user data persistence
└── docker-compose.yml  # Service orchestration
```

## 🐳 Using Docker inside the IDE

The IDE environment is configured to use an **isolated nested Docker daemon**. 

-   The `DOCKER_HOST` environment variable is automatically set to `unix:///var/run/docker-nested.sock`.
-   You can run `docker ps`, `docker build`, and `docker-compose` directly from the VS Code terminal.
-   **Internal logs**: If you encounter issues with the nested daemon, check `/tmp/dockerd.log` inside the container.

## 🔒 Security

-   The `code-server` container runs in `--privileged` mode to allow the nested Docker daemon to manage network interfaces and storage.
-   Access is proxied through Nginx with SSL. It is highly recommended to set a strong password in `config/code-server/config.yaml`.

