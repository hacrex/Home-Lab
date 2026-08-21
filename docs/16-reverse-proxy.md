# 16 - Traefik Reverse Proxy

## What it is

Traefik is a modern reverse proxy that automatically discovers Docker containers
and routes traffic to them. It handles HTTPS via Let's Encrypt, load balancing,
and middleware (security headers, rate limiting, etc.).

## Architecture

```
Internet / LAN
    ↓
Traefik (:80 HTTP, :443 HTTPS)
    ├── cloud.home.lab    → Nextcloud (:80)
    ├── photos.home.lab   → Immich (:2283)
    ├── ha.home.lab       → Home Assistant (:8123)
    ├── grafana.home.lab  → Grafana (:3000)
    ├── status.home.lab   → Uptime Kuma (:3001)
    └── traefik.home.lab  → Traefik Dashboard (:8080)
```

## Deployment

```bash
docker compose -f docker-compose.platform.yml up -d traefik
```

## Configuration

### Static config (`platform/traefik/traefik.yml`)

Defines entry points, certificate resolvers, and TLS options.

### Dynamic config (`platform/traefik/dynamic.yml`)

Defines middleware, TLS cipher suites, and provider settings.

### Labels

Each service gets Traefik labels to be discovered:

```yaml
labels:
  - "traefik.enable=true"
  - "traefik.http.routers.nextcloud.rule=Host(`cloud.${DOMAIN}`)"
  - "traefik.http.routers.nextcloud.entrypoints=websecure"
  - "traefik.http.routers.nextcloud.tls.certresolver=letsencrypt"
  - "traefik.http.services.nextcloud.loadbalancer.server.port=80"
```

## First-time setup

1. Set `DOMAIN` and `ACME_EMAIL` in `.env`
2. Create a DNS A record for `*.yourdomain.com` pointing to your server
3. Start Traefik: `docker compose -f docker-compose.platform.yml up -d traefik`
4. Access dashboard at `https://traefik.yourdomain.com`

## Let's Encrypt

Traefik automatically requests and renews SSL certificates via Let's Encrypt.
Certificates are stored in `platform/traefik/acme.json`.

Requirements:
- Port 80 must be accessible from the internet
- DNS A records must point to your server
- A valid email address for certificate expiry notifications

## Security headers

The `dynamic.yml` config enables:
- HSTS (HTTP Strict Transport Security)
- Content-Type nosniff
- XSS filter
- Frame denial (clickjacking protection)
- Referrer policy

## What I learned

- Traefik's Docker provider auto-discovers containers via labels — no manual
  config file per service. Add a label, restart Traefik, new route appears.
- `exposedByDefault: false` is critical. Without it, every container with
  a port gets a route, including databases you don't want public.
- HTTP-to-HTTPS redirect is built into the entry point config. No separate
  container needed.
