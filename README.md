# Clawdesk Docker Recipe

This repository builds and runs a desktop-enabled OpenClaw environment in Docker.

It provides:
- A Debian-based container with an XFCE desktop session.
- Headless X server (`Xvfb`) plus VNC (`x11vnc`) for remote desktop access.
- noVNC (`websockify`) so the desktop can also be accessed from a browser inside the container.
- OpenClaw gateway started by Supervisor.
- Common automation and tooling packages (Chromium, Playwright package, ffmpeg, xdotool/wmctrl/scrot, Node.js 22, Bun, pnpm, Docker CLI).

## What This Setup Does

At container start, `supervisord` launches and keeps these processes running:
- `Xvfb` on display `:0` (virtual display)
- `x11vnc` on port `5900` (VNC server)
- `websockify` on port `8081` (noVNC bridge)
- `xfce4-session` (desktop environment)
- `openclaw gateway --bind lan --port 18789`
- A persistent bash process that sources the custom shell profile

OpenClaw state is persisted on the host under `./data/openclaw`.

## Ports

From `docker-compose.yml`:
- `18789:18789` -> OpenClaw gateway
- `18791:18791` -> Additional OpenClaw-related service/UI port (if enabled by runtime config)
- `5908:5900` -> VNC desktop access
- `8081:8081` -> noVNC

## Volumes

- `./data/openclaw:/home/openclaw/.openclaw`
  - Persists OpenClaw configuration, sessions, logs, and browser profile data.
- `/var/run/docker:/var/run/docker`
- `/var/run/docker.sock:/var/run/docker.sock`
  - Gives the container access to the host Docker daemon via Docker CLI.

## Quick Start

1. Build and start:

```bash
docker compose up -d --build
```

2. Watch logs:

```bash
docker compose logs -f openclaw
```

3. Stop:

```bash
docker compose down
```

## Access

- OpenClaw gateway: `http://localhost:19789`
- VNC desktop: connect a VNC client to `localhost:5908`

Note: noVNC runs internally on port `8081` in the container but is not published in the compose file by default.

## Notable Build Details

The Docker image:
- Installs Node.js 22 and global `pnpm`.
- Installs Bun and `qmd`.
- Installs OpenClaw non-interactively.
- Applies OpenClaw config and installs one skill/plugin:
  - `unbrowse-openclaw`
  - `@thisisjeron/openclaw-better-gateway`

## Security Notes

This recipe is intended for trusted local/dev environments.

Important implications:
- Mounting `docker.sock` gives the container high privilege over the host Docker environment.
- `seccomp:unconfined` reduces container isolation.
- The OpenClaw gateway is started with `--bind lan` (listens on all container interfaces).

If you expose this beyond localhost, add proper network controls and authentication at your edge/proxy layer.
