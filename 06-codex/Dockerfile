FROM node:22-trixie-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends bubblewrap ca-certificates git ripgrep \
 && rm -rf /var/lib/apt/lists/* \
 && npm install -g @openai/codex@0.177.1 \
 && npm cache clean --force \
 && codex --version && /usr/bin/bwrap --version

COPY start.sh /usr/local/bin/start-codex
ENV HOME=/home/node CODEX_HOME=/home/node/.codex
WORKDIR /workspace
USER node
ENTRYPOINT ["/bin/sh", "/usr/local/bin/start-codex"]
