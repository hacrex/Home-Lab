# 12 - Immich

## What it is

Immich is a self-hosted photo and video backup solution — a high-performance
replacement for Google Photos. It provides automatic face recognition, object
detection, reverse geocoding, and a timeline view.

## Stack

| Component | Role |
|-----------|------|
| **immich-server** | API, web UI, upload handler |
| **immich-machine-learning** | Face/object recognition, CLIP embeddings |
| **immich-redis** | Caching and job queue |
| **immich-db** | PostgreSQL with pgvector for vector search |

## Deployment

```bash
docker compose -f docker-compose.services.yml up -d
```

Access at `http://<server-ip>:2283`

## First-time setup

1. Open `http://<server-ip>:2283` in a browser
2. Create admin account
3. Configure storage location (default: `/usr/src/app/upload`)

## Mobile app

Immich has iOS and Android apps. Connect to `http://<server-ip>:2283` and
enable auto-backup on your phone.

## Machine learning

The `immich-machine-learning` container handles:
- Face detection and recognition
- Object detection and tagging
- CLIP embeddings for smart search

First run downloads ~2GB of ML models. Subsequent runs use the cached models
in `./services/immich/model-cache`.

## NFS integration

For large photo libraries, store uploads on NFS:

```yaml
immich-server:
  volumes:
    - ./services/immich/photos:/usr/src/app/upload
    - nfs-photos:/mnt/nfs/photos:rw

volumes:
  nfs-photos:
    external: true
```

## Performance notes

- Immich benefits from 4+ GB RAM, especially with machine learning enabled
- PostgreSQL with pgvector requires significant memory for vector operations
- Consider disabling ML if running on very old hardware with < 4GB RAM
- SSD storage is strongly recommended for the database

## What I learned

- Immich is more resource-intensive than expected due to the ML pipeline.
  The 4-container architecture (server, ML, redis, db) is necessary for
  proper separation of concerns.
- Face recognition is compute-heavy. On old hardware, initial indexing of
  a large photo library can take hours. Once indexed, it's fast.
