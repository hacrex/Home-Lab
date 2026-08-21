# 11 - Nextcloud

## What it is

Nextcloud is a self-hosted cloud storage platform — a drop-in replacement for
Google Drive, Dropbox, or OneDrive. You own the data, no third party has access.

## Stack

| Component | Role |
|-----------|------|
| **nextcloud** | Web UI, API, file sync client |
| **nextcloud-db** | MariaDB database for metadata, shares, users |

## Deployment

```bash
docker compose -f docker-compose.services.yml up -d nextcloud nextcloud-db
```

Access at `http://<server-ip>:8080`

## First-time setup

1. Open `http://<server-ip>:8080` in a browser
2. Create admin account (choose a strong password)
3. Choose **MySQL/MariaDB** as database
4. Enter:
   - Database user: `nextcloud`
   - Database password: value of `NEXTCLOUD_DB_PASSWORD` in `.env`
   - Database name: `nextcloud`
   - Database host: `nextcloud-db`
5. Click **Install**

## Data storage

By default, Nextcloud stores files in the container at `/var/www/html/data`.
To persist data across container restarts, the compose file mounts:

```yaml
volumes:
  - ./services/nextcloud/html:/var/www/html
```

For NFS-backed storage (shared across multiple Nextcloud instances or for
backups), mount an NFS volume:

```yaml
volumes:
  - nfs-nextcloud:/mnt/nfs/nextcloud
```

## NFS integration

To store Nextcloud data on NFS shared storage:

1. Start the NFS server: `docker compose -f docker-compose.services.yml up -d nfs`
2. Add an NFS volume to the nextcloud service:

```yaml
nextcloud:
  # ...
  volumes:
    - ./services/nextcloud/html:/var/www/html
    - nfs-data:/mnt/nfs/nextcloud:rw

volumes:
  nfs-data:
    external: true
```

3. Inside the Nextcloud container, configure the data directory to
   `/mnt/nfs/nextcloud` via `config/config.php` or the admin settings.

## Backups

Back up the database and data directory:

```bash
# Database dump
docker exec nextcloud-db mariadb-dump -u root -p"${NEXTCLOUD_ROOT_PASSWORD}" nextcloud > nextcloud-backup.sql

# Data directory
tar -czf nextcloud-data.tar.gz ./services/nextcloud/
```

## What I learned

- Nextcloud is a full PHP application; it benefits from opcache and Redis
  for performance. Consider adding `redis` for file locking in production.
- The MariaDB container stores data in `./services/nextcloud/db` — that
  directory is the database. Losing it means losing all shares, users, and
  metadata (not the files themselves, which are in `html/data`).
