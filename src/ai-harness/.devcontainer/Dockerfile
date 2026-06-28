# syntax=docker/dockerfile:1

ARG PYTHON_VERSION=3.12
# renovate: datasource=docker depName=mcr.microsoft.com/devcontainers/python currentValue=1-3.12-bookworm
ARG PYTHON_IMAGE_DIGEST=sha256:7876580dc67fd460fd962f004cbeb480027e9bbc0657096f1087db11f9eaff39
FROM mcr.microsoft.com/devcontainers/python:1-${PYTHON_VERSION}-bookworm@${PYTHON_IMAGE_DIGEST}

ARG NODE_VERSION=22
# renovate: datasource=npm depName=@openai/codex
ARG CODEX_VERSION=latest
# renovate: datasource=npm depName=@anthropic-ai/claude-code
ARG CLAUDE_CODE_VERSION=latest
# renovate: datasource=npm depName=pnpm
ARG PNPM_VERSION=latest

USER root

RUN rm -f /etc/apt/sources.list.d/yarn.list \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
        fd-find \
        git \
        git-lfs \
        gh \
        gnupg \
        graphviz \
        iproute2 \
        ipset \
        iptables \
        jq \
        less \
        make \
        nano \
        pandoc \
        poppler-utils \
        ripgrep \
        shellcheck \
        sqlite3 \
        sudo \
        tar \
        tmux \
        tree \
        unzip \
        vim \
        wget \
        yq \
        zip \
        zsh \
    && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && git lfs install --system \
    && rm -rf /var/lib/apt/lists/*

RUN install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
        | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_VERSION}.x nodistro main" \
        > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends nodejs \
    && corepack enable \
    && corepack prepare "pnpm@${PNPM_VERSION}" --activate \
    && npm install --global \
        "@openai/codex@${CODEX_VERSION}" \
        "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
        tsx \
        typescript \
    && npm cache clean --force \
    && rm -rf /var/lib/apt/lists/*

RUN python -m pip install --no-cache-dir --upgrade \
        pip \
        pipx \
        uv \
        ruff \
        pytest \
        ipython \
        pre-commit \
        rust-just \
        duckdb-cli

# Optional heavier media tools. Add imagemagick and/or ffmpeg to the apt package
# list above when a project needs them. Jupyter can be added with `uv tool install jupyter`.

COPY scripts/init-firewall.sh /usr/local/bin/init-firewall.sh
COPY scripts/post-start.sh /usr/local/bin/post-start.sh
COPY scripts/doctor.sh /usr/local/bin/doctor.sh

RUN chmod 0755 \
        /usr/local/bin/init-firewall.sh \
        /usr/local/bin/post-start.sh \
        /usr/local/bin/doctor.sh \
    && mkdir -p /home/vscode/.codex /home/vscode/.claude /home/vscode/.cache /commandhistory \
    && chown -R vscode:vscode /home/vscode/.codex /home/vscode/.claude /home/vscode/.cache /commandhistory \
    && node --version \
    && npm --version \
    && python --version \
    && uv --version \
    && git --version \
    && rg --version \
    && jq --version \
    && command -v codex \
    && command -v claude

USER vscode
WORKDIR /workspace
