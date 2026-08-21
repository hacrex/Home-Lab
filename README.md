# Home Lab

> An old PC, wiped and turned into a self-hosted server.
> Everything here was built, broken, and fixed by hand.

Self-hosted home lab running on repurposed hardware.
Cloud services you own, not rent.

**Started:** July 2026

## Hardware

- Any old PC or laptop (4+ GB RAM recommended, 8GB+ ideal)
- Ubuntu Server 24.04 LTS (headless)
- Managed remotely over SSH

## Services

| Service | Purpose | URL |
|---------|---------|-----|
| **Traefik** | Reverse proxy + auto SSL | `https://traefik.home.lab` |
| **Nextcloud** | Self-hosted cloud storage | `https://cloud.home.lab` |
| **Immich** | Self-hosted photo & video backup | `https://photos.home.lab` |
| **Home Assistant** | Home automation hub | `https://ha.home.lab` |
| **AdGuard Home** | DNS-level ad blocking | `https://dns.home.lab` |
| **Uptime Kuma** | Service status monitoring | `https://status.home.lab` |
| **Prometheus** | Metrics collection & alerting | `http://localhost:9090` |
| **Grafana** | Metrics dashboards | `http://localhost:3000` |
| **Portainer** | Container management UI | `https://localhost:9443` |
| **CapRover** | Self-hosted PaaS | `https://caprover.home.lab` |
| **Dokploy** | Self-hosted PaaS | `https://dokploy.home.lab` |
| **NFS Server** | Shared storage | `nfs://server:2049` |

## Architecture

```
Old PC / Laptop (Ubuntu Server 24.04 LTS)
├── Docker Compose — Primary deployment method
│   ├── docker-compose.monitoring.yml  — Prometheus + Grafana + Node Exporter + Loki
│   ├── docker-compose.services.yml    — Nextcloud + Immich + HA + NFS + AdGuard + Uptime Kuma
│   └── docker-compose.platform.yml    — Traefik + Portainer + CapRover + Dokploy + Watchtower
│
├── Kubernetes (k3s) — Learning reference
│   ├── k8s/charts/monitoring/   — Helm chart for monitoring stack
│   ├── k8s/argocd/              — GitOps application manifests
│   └── k8s/kyverno/             — Policy enforcement
│
├── Shared NFS Storage
│   ├── /mnt/data/shared    — General purpose
│   ├── /mnt/data/photos    — Immich library
│   ├── /mnt/data/nextcloud — Nextcloud data
│   └── /mnt/data/backups   — Backups (restic)
│
└── Automated Backups
    └── scripts/backup.sh   — Restic backup with 3-2-1 strategy
```

## Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/youruser/Home-Lab.git
cd Home-Lab

# 2. Copy and configure environment variables
cp env.example .env
# Edit .env with your passwords and domain

# 3. Start platform (Traefik first)
docker compose -f docker-compose.platform.yml up -d

# 4. Start services
docker compose -f docker-compose.services.yml up -d

# 5. Start monitoring
docker compose -f docker-compose.monitoring.yml up -d
```

## Current Stack

| Component | Technology |
|-----------|------------|
| OS | Ubuntu Server 24.04 LTS |
| Container runtime | Docker (Engine + Compose plugin) |
| Reverse proxy | Traefik v3 |
| Orchestration | k3s (lightweight Kubernetes) |
| Package management | Helm 3 |
| GitOps | ArgoCD |
| Monitoring | Prometheus + Grafana + node-exporter |
| Log aggregation | Loki + Promtail |
| Service status | Uptime Kuma |
| DNS / Ad blocking | AdGuard Home |
| Auto-updates | Watchtower |
| Backups | restic (encrypted, deduplicated) |
| CI/CD | GitHub Actions |
| Security scanning | Trivy |
| Policy enforcement | Kyverno |

## Roadmap

- [x] Ubuntu Server install + SSH access
- [x] Docker installed, first containers running
- [x] Prometheus + Grafana via docker-compose
- [x] Alerting rules (disk, memory, target down)
- [x] k3s (lightweight Kubernetes)
- [x] Migrated monitoring stack from Docker Compose to Kubernetes
- [x] Helm chart for one-command deployment
- [x] GitHub Actions CI pipeline (lint, template validation, Trivy)
- [x] ArgoCD GitOps — push to repo = automatic cluster sync
- [x] Kyverno policy enforcement (disallow :latest tag)
- [x] Nextcloud — self-hosted cloud storage
- [x] Immich — self-hosted photo backup
- [x] Home Assistant — home automation
- [x] NFS shared storage
- [x] Portainer — container management UI
- [x] CapRover — self-hosted PaaS
- [x] Dokploy — self-hosted PaaS
- [x] Traefik reverse proxy + auto SSL
- [x] AdGuard Home — DNS ad blocking
- [x] Uptime Kuma — service status monitoring
- [x] Loki + Promtail — log aggregation
- [x] Watchtower — auto-updates
- [x] Automated backups (restic)
- [ ] WireGuard VPN — secure remote access
- [ ] Fail2ban — brute force protection
- [ ] UFW firewall — network hardening
- [ ] Ansible — automated provisioning
- [ ] Pi-hole (alternative to AdGuard)
- [ ] Sealed Secrets
- [ ] Terraform

## Docs

### Setup & Troubleshooting
- [01 - Ubuntu Server setup](docs/01-ubuntu-setup.md)
- [02 - WiFi troubleshooting](docs/02-wifi-troubleshooting.md)
- [04 - Server hardening: IP stability](docs/04-server-hardening.md)

### Monitoring & DevOps
- [03 - Monitoring stack: Prometheus + Grafana](docs/03-monitoring.md)
- [05 - Building a custom Docker image](docs/05-custom-dockerfile.md)
- [06 - Kubernetes with k3s](docs/06-k3s.md)
- [07 - Helm](docs/07-helm.md)
- [08 - GitHub Actions](docs/08-github-actions.md)
- [09 - ArgoCD](docs/09-argocd.md)
- [10 - Kyverno](docs/10-kyverno.md)

### Home Lab Services
- [11 - Nextcloud](docs/11-nextcloud.md)
- [12 - Immich](docs/12-immich.md)
- [13 - Home Assistant](docs/13-home-assistant.md)
- [14 - NFS shared storage](docs/14-nfs-storage.md)
- [15 - Portainer, CapRover, Dokploy](docs/15-portainer-caprover-dokploy.md)
- [16 - Traefik reverse proxy](docs/16-reverse-proxy.md)
- [17 - AdGuard Home](docs/17-adguard-home.md)
- [18 - Automated backups](docs/18-automated-backups.md)

## Notes

- Images are pinned to `:latest` for now — a known shortcut. Pinning to explicit
  versions is on the list.
- All secrets are kept in a local `.env`, excluded via `.gitignore`.
- SSID, WiFi password and local IPs are redacted throughout this repo.

## Why this exists

Cloud infrastructure is easy to click together and hard to understand.
This lab is where I break things on purpose and learn how they actually work.
