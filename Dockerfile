FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    xfce4 \
    xfce4-goodies \
    x11vnc \
    xvfb \
    chromium \
    sudo \
    supervisor \
    dbus-x11 \
    x11-utils \
    x11-xserver-utils \
    xdotool \
    wmctrl \
    scrot \
    python3-dogtail \
    python3-pymysql \
    node-playwright \
    ffmpeg \
    curl \
    wget \
    git \
    novnc \
    && rm -rf /var/lib/apt/lists/*


# Install Node.js 22
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y nodejs unzip \
    && rm -rf /var/lib/apt/lists/*

# Install Docker CLI
RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc \
    && chmod a+r /etc/apt/keyrings/docker.asc \
    && echo "Types: deb\nURIs: https://download.docker.com/linux/debian\nSuites: $(. /etc/os-release && echo "$VERSION_CODENAME")\nComponents: stable\nSigned-By: /etc/apt/keyrings/docker.asc" > /etc/apt/sources.list.d/docker.sources \
    && apt-get update \
    && apt-get install -y docker-ce-cli \
    && rm -rf /var/lib/apt/lists/*

RUN npm i -g pnpm

# Create OpenClaw user
RUN useradd -m -s /bin/bash openclaw && \
    echo "openclaw ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/openclaw \
    && chmod 0440 /etc/sudoers.d/openclaw

COPY assets/.bashrc /home/openclaw/.bashrc
COPY assets/supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY assets/bashrc.ini /etc/supervisor/conf.d/bashrc.ini

RUN mkdir -p /var/log/supervisor && chown -R openclaw:openclaw /home/openclaw /var/log/supervisor

USER openclaw
WORKDIR /home/openclaw

# Install bun
RUN curl -fsSL https://bun.com/install | bash

# Install QMD
RUN /home/openclaw/.bun/bin/bun install -g https://github.com/tobi/qmd


# Install OpenClaw
ARG OPENCLAW_UPDATE_DATE=20260324
RUN curl -fsSL https://openclaw.ai/install.sh | bash -s -- --no-onboard --no-prompt

RUN /home/openclaw/.npm-global/bin/openclaw config set gateway.controlUi.dangerouslyAllowHostHeaderOriginFallback true
RUN /home/openclaw/.npm-global/bin/openclaw skills install unbrowse-openclaw
RUN /home/openclaw/.npm-global/bin/openclaw plugins install @thisisjeron/openclaw-better-gateway


USER root

EXPOSE 5900

CMD ["/usr/bin/supervisord"]
