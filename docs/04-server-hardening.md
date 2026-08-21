# 04 - Server hardening: IP stability

## Problem: the server's IP address changed on every restart

The server's IP address wasn't fixed. It changed slightly after each
reboot (DHCP reassigning a different address from the pool), which meant
having to look up the current address every time before connecting, and
broke any bookmarks, saved SSH commands, or links to services that assumed
a fixed address.

## Fix

Set up a **DHCP address reservation** on the router itself, binding the
server's MAC address to a fixed IP:

- Router admin panel → Advanced → Network → DHCP Server → Address Reservation
- MAC Address: `XX-XX-XX-XX-XX-XX` (your server's MAC)
- Reserved IP: `192.168.1.100` (your chosen IP)

This is different from setting a static IP on the server itself: the
server still requests an address via DHCP as usual, but the router always
hands out the same one for that MAC address. No netplan changes needed.

## Result

The server now always comes up on the same IP after any restart. SSH
commands, Grafana links, and documentation can all reference a fixed
address without needing to check `ip a` first.

## Laptop-specific: disable suspend on lid close

If you're using a laptop as a server, Linux will suspend the machine when
the lid is closed. Disable this:

```bash
sudo vim /etc/systemd/logind.conf
```

Uncomment and change:

```
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
```

Apply without reboot:

```bash
sudo systemctl restart systemd-logind
```

## What I learned

- DHCP reservation on the router is the cleaner fix for IP stability
  compared to a static config on the machine itself: it's centralized,
  visible in one place, and survives OS reinstalls.
- A machine repurposed as a server inherits power behavior (lid switch,
  sleep) that has to be explicitly disabled. It isn't a server just
  because it runs Ubuntu Server; it becomes one once these assumptions
  are removed.
- Small infrastructure details like these are exactly what tutorials skip,
  and exactly what breaks a "toy" homelab versus a machine you can
  actually rely on.
