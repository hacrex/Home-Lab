# 01 - Ubuntu Server setup

## Goal

Turn an old PC or laptop into a headless Linux server,
managed over SSH from your main machine.

## Steps

1. Download Ubuntu Server 24.04 LTS ISO
2. Flash to USB with balenaEtcher or Rufus
3. Boot from USB (usually F12, F2, or Del for boot menu)
4. Installer: choose your keyboard layout, entire disk wipe
5. **Enable "Install OpenSSH server"**. Without this, no remote access.
6. Reboot, remove installation media

## Result

Headless Ubuntu Server, accessible via `ssh user@<ip>` from your workstation.

## Notes / gotchas

- Use letters + digits only for the password to avoid keyboard layout surprises
  at first login.
- Irrelevant after SSH works. From then on you type on your own keyboard and the
  server's layout stops mattering.
- Network may not work out of the box. See [02-wifi-troubleshooting.md](02-wifi-troubleshooting.md)
- For a laptop, disable suspend on lid close: see [04-server-hardening.md](04-server-hardening.md)
