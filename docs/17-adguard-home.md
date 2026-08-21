# 17 - AdGuard Home

## What it is

AdGuard Home is a network-wide ad blocker and DNS server. It blocks ads,
trackers, and malicious domains at the DNS level — before they reach any
device on your network.

## Architecture

```
Device (phone/laptop/TV)
    ↓ DNS query
AdGuard Home (:53)
    ├── Blocklist check → blocked domains return 0.0.0.0
    ├── Allowlist check → permitted domains pass through
    └── Upstream DNS → Cloudflare (1.1.1.1), Google (8.8.8.8)
```

## Deployment

```bash
docker compose -f docker-compose.services.yml up -d adguard
```

Access web UI at `http://<server-ip>:3003`

## First-time setup

1. Open `http://<server-ip>:3003` in a browser
2. Complete the setup wizard:
   - Admin username and password
   - DNS listen port (default: 3000 for web, 53 for DNS)
   - Upstream DNS servers (default: Google + Cloudflare)
3. Go to **Filters → DNS blocklists** and add:
   - AdGuard DNS filter (built-in)
   - OAD's (Steven Black's hosts)
   - DigitalSide's Threat-Intel

## Network configuration

To use AdGuard as your network's DNS server:

### Option A: Router-level (all devices)
Set your router's DNS server to `<server-ip>`. All devices automatically use it.

### Option B: Per-device
Set each device's DNS to `<server-ip>` manually.

### Option C: DHCP option
In your DHCP server (router), set the DNS option to `<server-ip>`.

## Statistics dashboard

The web UI shows:
- **Query log**: every DNS request with blocked/allowed status
- **Statistics**: top queried domains, top blocked, top clients
- **Blocked requests**: percentage of blocked queries over time

## Blocklists

| Blocklist | Purpose |
|-----------|---------|
| AdGuard DNS filter | General ad blocking |
| OAD (Steven Black) | Comprehensive ad/tracker blocking |
| DigitalSide Threat-Intel | Malware and phishing domains |
| oisd.nl | Large, well-maintained blocklist |

## SafeSearch and parental controls

AdGuard can enforce SafeSearch on Google, Bing, YouTube, and other search
engines. Enable under **Settings → General → SafeSearch**.

## What I learned

- DNS-level blocking is transparent to devices — they don't know ads are
  being blocked. No browser extension needed.
- Some IoT devices (smart TVs, cameras) use hardcoded DNS (8.8.8.8) and
  ignore router settings. Use firewall rules to redirect port 53 traffic
  to AdGuard instead.
- Running AdGuard on the same server as other services means one machine
  handles all DNS. If it goes down, nothing resolves. Consider a fallback.
