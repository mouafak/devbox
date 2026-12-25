FROM ubuntu:24.04

# Ubuntu 24.04 contient déjà un utilisateur « ubuntu » en UID 1000 : on le remplace
RUN userdel -r ubuntu || true

RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
      ca-certificates curl git zsh tmux jq unzip less vim openssh-client gosu tini \
 && rm -rf /var/lib/apt/lists/*

# Moteur Docker interne (ne fonctionne qu'avec le runtime Sysbox)
RUN curl -fsSL https://get.docker.com | sh
# Docker 29 utilise par défaut le stockage containerd, qui pose des problèmes
# connus dans Sysbox : on garde l'ancien stockage overlay2 pour le Docker interne
RUN mkdir -p /etc/docker \
 && echo '{"features":{"containerd-snapshotter":false}}' > /etc/docker/daemon.json

# Node LTS + CLI Dev ContainersS
RUN curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - \
 && apt-get install -y nodejs && npm install -g @devcontainers/cli

# Outils pour Claude Code et le diagnostic
RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 python3-venv python3-pip build-essential \
      ripgrep fd-find tree \
      lsof iproute2 netcat-openbsd procps dnsutils \
 && rm -rf /var/lib/apt/lists/*
# Bibliothèques système de Chromium ; les navigateurs eux-mêmes restent dans
# ~/.cache/ms-playwright (volume devbox-home), téléchargés par Playwright au besoin
RUN npx -y playwright install-deps chromium && rm -rf /var/lib/apt/lists/*

# code-server (VS Code dans le navigateur)
RUN curl -fsSL https://code-server.dev/install.sh | sh

# RUN useradd -m -u 1000 -s /bin/zsh dev && usermod -aG docker dev
RUN useradd -m -u 1000 -s /bin/bash dev && usermod -aG docker dev

RUN install -d -m 755 /etc/apt/keyrings \
 && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
 && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list \
 && apt-get update && apt-get install -y --no-install-recommends gh \
 && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "/entrypoint.sh"]