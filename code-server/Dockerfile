FROM codercom/code-server:4.118.0-debian

USER root

# Install Docker CLI and curl
RUN apt-get update && apt-get install -y docker.io docker-compose curl libcap2-bin iptables

# Copy and set up the custom entrypoint and cleanup script
COPY code-server/custom-entrypoint.sh /usr/local/bin/custom-entrypoint.sh
COPY code-server/clean-docker.sh /usr/local/bin/clean-docker.sh

# Fix Windows line endings and set permissions
RUN sed -i 's/\r$//' /usr/local/bin/custom-entrypoint.sh && \
    chmod +x /usr/local/bin/custom-entrypoint.sh && \
    sed -i 's/\r$//' /usr/local/bin/clean-docker.sh && \
    chmod +x /usr/local/bin/clean-docker.sh

# Switch to coder user for nvm installation
USER coder

# Install NVM, Node.js and gemini-cli
ENV NVM_DIR /home/coder/.nvm
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash \
    && . $NVM_DIR/nvm.sh \
    && nvm install --lts \
    && nvm use --lts \
    && npm install -g @google/gemini-cli

ENTRYPOINT ["/usr/local/bin/custom-entrypoint.sh"]
CMD ["--bind-addr", "0.0.0.0:8080", "."]
