# 14 - NFS shared storage

## What it is

NFS (Network File System) provides shared storage accessible by multiple
containers and services. Instead of each service managing its own volumes,
NFS centralizes data on one server and mounts it wherever needed.

## Architecture

```
NFS Server (nfs-ganesha container)
├── /mnt/data/shared     → General purpose
├── /mnt/data/photos     → Immich photo library
├── /mnt/data/nextcloud  → Nextcloud data
└── /mnt/data/backups    → Backups
         ↓
   Mounted by other containers via NFS volumes
```

## Deployment

```bash
docker compose -f docker-compose.services.yml up -d nfs
```

The NFS server runs on port `2049` (standard NFS port).

## Exports configuration

Edit `services/nfs/exports` to define what is shared and who can access it:

```
/mnt/data/shared    192.168.1.0/24(rw,sync,no_subtree_check,no_root_squash)
/mnt/data/photos    192.168.1.0/24(rw,sync,no_subtree_check,no_root_squash)
/mnt/data/nextcloud 192.168.1.0/24(rw,sync,no_subtree_check,no_root_squash)
/mnt/data/backups   192.168.1.0/24(rw,sync,no_subtree_check,no_root_squash)
```

| Option | Meaning |
|--------|---------|
| `rw` | Read-write access |
| `sync` | Flush to disk before replying (safer, slightly slower) |
| `no_subtree_check` | Recommended for reliability |
| `no_root_squash` | Allow root access from client (use cautiously) |

## Using NFS volumes in other services

### In Docker Compose

```yaml
services:
  immich-server:
    volumes:
      - nfs-photos:/mnt/photos:rw

volumes:
  nfs-photos:
    driver: local
    driver_opts:
      type: nfs
      o: addr=192.168.1.100,rw,nfsvers=4
      device: ":/mnt/data/photos"
```

### For Kubernetes (PersistentVolume)

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: nfs-photos
spec:
  capacity:
    storage: 100Gi
  accessModes:
    - ReadWriteMany
  nfs:
    server: 192.168.1.100
    path: "/mnt/data/photos"
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: nfs-photos
  namespace: immich
spec:
  accessModes:
    - ReadWriteMany
  resources:
    requests:
      storage: 100Gi
```

## Mounting NFS from the host (outside Docker)

```bash
# Install NFS client
sudo apt install -y nfs-common

# Test mount
sudo mount -t nfs 192.168.1.100:/mnt/data/shared /mnt/shared

# Permanent mount via /etc/fstab
echo "192.168.1.100:/mnt/data/shared /mnt/shared nfs defaults,_netdev 0 0" | sudo tee -a /etc/fstab
```

## Security considerations

- `no_root_squash` gives root access to the NFS client. Use `root_squash`
  on public networks.
- NFS v4 supports Kerberos authentication. NFS v3 has no authentication
  beyond IP-based exports.
- Restrict exports to your LAN subnet (`192.168.1.0/24`), never `*`.

## What I learned

- NFS is the glue that makes a multi-service homelab practical. Without it,
  each service manages its own isolated storage, and moving data between
  them requires manual copies.
- `no_subtree_check` is off by default on some systems and causes intermittent
  failures. Explicitly setting it prevents mysterious "stale file handle"
  errors.
- NFS v4 is preferred over v3 for better locking and security, but v3 is
  more widely supported by container images.
