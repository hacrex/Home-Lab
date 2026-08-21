#!/bin/bash
# ──────────────────────────────────────────────
# Home Lab Automated Backup Script
# Uses restic for encrypted, deduplicated backups
# ──────────────────────────────────────────────
set -euo pipefail

# ── Configuration ─────────────────────────────
# Backup repository (local or remote)
export RESTIC_REPOSITORY="${RESTIC_REPOSITORY:-/mnt/data/backups/restic}"
export RESTIC_PASSWORD_FILE="${RESTIC_PASSWORD_FILE:-/root/.restic-password}"

# Directories to back up
BACKUP_PATHS=(
    "/opt/home-lab/services/nextcloud"
    "/opt/home-lab/services/immich"
    "/opt/home-lab/services/homeassistant"
    "/opt/home-lab/services/nfs"
    "/opt/home-lab/monitoring"
    "/opt/home-lab/platform"
)

# Retention policy
KEEP_DAILY=7
KEEP_WEEKLY=4
KEEP_MONTHLY=12

# ── Functions ─────────────────────────────────
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

check_prerequisites() {
    if ! command -v restic &> /dev/null; then
        log "ERROR: restic not installed. Install with: apt install restic"
        exit 1
    fi

    if [ ! -f "$RESTIC_PASSWORD_FILE" ]; then
        log "ERROR: Password file not found at $RESTIC_PASSWORD_FILE"
        log "Create one with: echo 'your-password' > $RESTIC_PASSWORD_FILE"
        exit 1
    fi

    if [ ! -d "$RESTIC_REPOSITORY" ]; then
        log "Initializing new backup repository..."
        restic init
    fi
}

backup() {
    log "Starting backup..."

    for path in "${BACKUP_PATHS[@]}"; do
        if [ -d "$path" ]; then
            log "Backing up: $path"
            restic backup "$path" \
                --verbose \
                --tag "homelab" \
                --tag "$(basename "$path")"
        else
            log "WARNING: Path not found, skipping: $path"
        fi
    done

    log "Backup complete."
}

cleanup() {
    log "Cleaning up old snapshots..."
    restic forget \
        --keep-daily "$KEEP_DAILY" \
        --keep-weekly "$KEEP_WEEKLY" \
        --keep-monthly "$KEEP_MONTHLY" \
        --prune
    log "Cleanup complete."
}

verify() {
    log "Verifying backup integrity..."
    restic check
    log "Verification complete."
}

# ── Main ──────────────────────────────────────
case "${1:-backup}" in
    backup)
        check_prerequisites
        backup
        cleanup
        verify
        ;;
    restore)
        log "Available snapshots:"
        restic snapshots
        log "To restore, run: restic restore latest --target /restore/path"
        ;;
    snapshots)
        restic snapshots
        ;;
    *)
        echo "Usage: $0 {backup|restore|snapshots}"
        exit 1
        ;;
esac
