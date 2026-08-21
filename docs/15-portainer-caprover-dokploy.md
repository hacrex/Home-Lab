# 15 - Portainer, CapRover, and Dokploy

## Overview

Three self-hosted platforms for managing containers and deploying applications.
They serve different purposes and can coexist on the same server.

| Platform | Type | Port | Best for |
|----------|------|------|----------|
| **Portainer** | Container management UI | 9443 | Managing existing containers, images, volumes |
| **CapRover** | PaaS (Heroku alternative) | 3000 | Deploying apps with auto-SSL and domain routing |
| **Dokploy** | PaaS (Vercel alternative) | 3001 | Deploying apps from Git repos with CI/CD |

## Portainer

A lightweight web UI over the Docker API. Manages containers, images, networks,
volumes, and stacks. No deployment pipelines — pure infrastructure management.

```bash
docker compose -f docker-compose.platform.yml up -d portainer
```

Access at `https://<server-ip>:9443`

### First-time setup

1. Open `https://<server-ip>:9443` (self-signed cert — browser warning is normal)
2. Create admin account within 5 minutes of startup
3. Choose **Local** environment to manage the Docker instance on this machine

### Key features

- Container start/stop/restart/logs/exec
- Image pull and management
- Volume and network management
- Stack deployment (Docker Compose from UI)
- App templates for one-click installs
- Resource monitoring (CPU, memory, disk)

## CapRover

A PaaS that turns a Docker host into a Heroku-like platform. Includes
Nginx reverse proxy, Let's Encrypt SSL, and a one-click app marketplace.

```bash
docker compose -f docker-compose.platform.yml up -d caprover
```

Access at `http://<server-ip>:3000`

### First-time setup

1. Open `http://<server-ip>:3000`
2. Set `DEFAULT_PASSWORD` in `.env` before starting
3. Configure a domain in Captain → Apps → Default App

### Key features

- One-click app deployment (100+ templates)
- Automatic HTTPS via Let's Encrypt
- Built-in Nginx reverse proxy
- Docker Swarm for clustering
- Persistent volume management
- Custom Dockerfile deployment

### Deploying an app

```bash
# Via CLI
caprover deploy -a my-app -d /path/to/app

# Or push to a Git repo and connect it in the dashboard
```

## Dokploy

A modern PaaS focused on Git-based deployments. Built around Docker with
Traefik for automatic HTTPS. Similar to Dokku but with a web UI.

```bash
docker compose -f docker-compose.platform.yml up -d dokploy
```

Access at `http://<server-ip>:3001`

### First-time setup

1. Open `http://<server-ip>:3001`
2. Create admin account
3. Connect a Git provider (GitHub, GitLab, Gitea)

### Key features

- Git-based deployments (push to deploy)
- Automatic HTTPS via Traefik
- Built-in monitoring and logs
- Database management (PostgreSQL, MySQL, MongoDB)
- Docker Compose project support
- Multi-server support (Docker Swarm)

### Deploying an app

1. Create a new project in the Dokploy UI
2. Connect your Git repository
3. Configure build settings (Dockerfile path, port)
4. Deploy — Dokploy builds and runs the container automatically

## Comparison

| Feature | Portainer | CapRover | Dokploy |
|---------|-----------|----------|---------|
| Primary use | Manage containers | Deploy apps | Deploy apps |
| Auto SSL | No | Yes (Nginx+LE) | Yes (Traefik) |
| Git deploy | No | Yes | Yes |
| One-click apps | Templates | 100+ marketplace | Templates |
| Reverse proxy | No | Nginx (built-in) | Traefik (built-in) |
| RAM usage | ~60-80MB | ~500-700MB | ~600MB |
| Learning curve | Low | Medium | Medium |

## Running all three

All three can run simultaneously. Assign different ports to avoid conflicts:

```yaml
# Already configured in docker-compose.platform.yml:
portainer:  9443 (HTTPS), 9000 (HTTP)
caprover:   3000, 80, 443
dokploy:    3001
```

**Note:** CapRover and Dokploy both want ports 80/443 for their reverse
proxies. If running both, either:
- Use only one for production traffic
- Assign different external ports and use a separate reverse proxy

## What I learned

- Portainer is essential for visibility — seeing all running containers,
  their resource usage, and logs in one place. It's a management tool,
  not a deployment tool.
- CapRover is the most complete PaaS — built-in reverse proxy, SSL, and
  a marketplace. Good for deploying many apps quickly.
- Dokploy is the most modern — Git-first workflow, clean UI, multi-server
  support. Good if you deploy from Git repos.
- Running all three is overkill for most homelabs. Pick one PaaS and
  Portainer for management. The third is for learning.
