# 18 - Automated Backups

## Why backups matter

Databases (Immich, Nextcloud, Home Assistant) are stateful. A corrupted disk,
accidental deletion, or failed update can wipe months of data. Backups are
the only safety net.

## Strategy: 3-2-1 rule

- **3** copies of data
- **2** different storage media
- **1** offsite (cloud or remote location)

## What to back up

| Service | Path | Type |
|---------|------|------|
| Nextcloud | `services/nextcloud/` | Files + MariaDB dump |
| Immich | `services/immich/` | Photos + PostgreSQL dump |
| Home Assistant | `services/homeassistant/config/` | Config + automations |
| NFS shared data | `services/nfs/` | All shared files |
| Monitoring configs | `monitoring/` | Prometheus/Grafana config |
| Docker compose | Root directory | Compose files, .env |

## Tool: restic

[restic](https://restic.net/) is a modern backup program with:
- **Encryption**: backups are encrypted at rest
- **Deduplication**: only stores unique data blocks
- **Compression**: reduces storage usage
- **Integrity checking**: verifies backup health

## Setup

### 1. Install restic

```bash
sudo apt install restic
```

### 2. Create password file

```bash
echo "your-secure-backup-password" | sudo tee /root/.restic-password
sudo chmod 600 /root/.restic-password
```

### 3. Set environment variables

Add to `.env`:

```bash
RESTIC_REPOSITORY=/mnt/data/backups/restic
RESTIC_PASSWORD_FILE=/root/.restic-password
```

### 4. Initialize the repository

```bash
export RESTIC_REPOSITORY=/mnt/data/backups/restic
export RESTIC_PASSWORD_FILE=/root/.restic-password
restic init
```

## Running backups

### Manual

```bash
bash scripts/backup.sh backup
```

### Automated (cron)

```bash
# Edit crontab
sudo crontab -e

# Add: run backup daily at 2 AM
0 2 * * * /opt/home-lab/scripts/backup.sh backup >> /var/log/homelab-backup.log 2>&1
```

### Automated (systemd timer)

Create `/etc/systemd/system/homelab-backup.service`:

```ini
[Unit]
Description=Home Lab Backup

[Service]
Type=oneshot
ExecStart=/opt/home-lab/scripts/backup.sh backup
EnvironmentFile=/opt/home-lab/.env
```

Create `/etc/systemd/system/homelab-backup.timer`:

```ini
[Unit]
Description=Run Home Lab backup daily

[Timer]
OnCalendar=*-*-* 02:00:00
Persistent=true

[Install]
WantedBy=timers.target
```

Enable:

```bash
sudo systemctl enable --now homelab-backup.timer
```

## Restoring backups

### List snapshots

```bash
restic snapshots
```

### Restore latest

```bash
restic restore latest --target /restore/path
```

### Restore specific snapshot

```bash
restic restore abc1234 --target /restore/path
```

### Restore specific files

```bash
restic restore latest --target /restore/path --include services/immich/
```

## Offsite backup (Backblaze B2)

```bash
# Set up B2 repository
export RESTIC_REPOSITORY="b2:your-bucket-name:"
export RESTIC_PASSWORD_FILE=/root/.restic-password
export B2_ACCOUNT_ID="your-key-id"
export B2_ACCOUNT_KEY="your-application-key"

# Init and backup
restic init
restic backup /mnt/data/shared
```

## Verification

The backup script runs `restic check` after each backup to verify repository
integrity. Run manually:

```bash
restic check
```

## What I learned

- Backups that aren't tested aren't backups. Periodically restore to verify
  they actually work.
- `restic forget --prune` is safe — it only removes snapshots not covered
  by the retention policy and then frees unused space.
- Encrypted backups mean you need both the repository AND the password.
  Lose either, lose everything. Store the password separately.
