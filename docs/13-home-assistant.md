# 13 - Home Assistant

## What it is

Home Assistant is an open-source home automation platform. It connects to
smart home devices (lights, switches, sensors, cameras) and provides a
unified dashboard, automation rules, and voice control.

## Deployment

```bash
docker compose -f docker-compose.services.yml up -d homeassistant
```

Access at `http://<server-ip>:8123`

## First-time setup

1. Open `http://<server-ip>:8123` in a browser
2. Create an account and set your home location
3. Home Assistant will auto-discover devices on your network

## Configuration

All configuration lives in `./services/homeassistant/config/`. Key files:

| File | Purpose |
|------|---------|
| `configuration.yaml` | Main config — integrations, automations, scripts |
| `automations.yaml` | Automation rules (also editable via UI) |
| `scripts.yaml` | Reusable scripts |
| `secrets.yaml` | Secrets referenced in config (passwords, tokens) |
| `custom_components/` | Custom integrations |

## Key features

- **Auto-discovery**: detects Zigbee, Z-Wave, MQTT, and many other protocols
- **Automations**: if-this-then-that rules (e.g., turn on lights at sunset)
- **Dashboards**: customizable UI with cards, entities, and views
- **Add-ons**: extend with Mosquitto (MQTT), Node-RED, Zigbee2MQTT, etc.
- **Voice assistants**: integrates with HomeKit, Google Home, Alexa

## NFS integration

Store backups on NFS:

```yaml
homeassistant:
  volumes:
    - ./services/homeassistant/config:/config
    - nfs-backups:/mnt/nfs/backups:rw

volumes:
  nfs-backups:
    external: true
```

## Common add-ons

| Add-on | Purpose |
|--------|---------|
| Mosquitto Broker | MQTT broker for Zigbee/Z-Wave devices |
| Zigbee2MQTT | Bridge Zigbee devices to MQTT |
| Node-RED | Visual automation editor |
| File Editor | Edit config files from the UI |
| Terminal & SSH | Terminal access from the UI |

## Backups

Home Assistant has built-in backup via the UI (Settings → System → Backups).
For automated backups, use the CLI:

```bash
docker exec homeassistant ha backup full --filename /config/backups/backup-$(date +%F).tar
```

## What I learned

- Home Assistant is the most "always on" service in the lab. Smart home
  devices expect the hub to be available 24/7. A crashed Home Assistant
  means lights don't respond to automations.
- The `privileged: true` flag and `/run/dbus` mount are needed for Bluetooth
  and hardware access. On a headless server without Bluetooth, these can
  be removed for better security.
