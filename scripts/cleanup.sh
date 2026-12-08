#!/usr/bin/env bash

# Safe cleanup for the ML training runner
set -euo pipefail

DATA_DIR="/data"
CHECKPOINT_DIR="$DATA_DIR/checkpoints"
CACHE_DIR="$DATA_DIR/cache"
LOG_DIR="$DATA_DIR/logs"

DRY_RUN=false

if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
fi

echo "=== ML runner cleanup ==="
echo "Dry run: $DRY_RUN"

echo
echo "Disk usage before cleanup:"
df -h "$DATA_DIR"



echo
echo "=== Checkpoint retention ==="

if [[ -d "$CHECKPOINT_DIR" ]]; then
    mapfile -t CHECKPOINTS < <(
        find "$CHECKPOINT_DIR" -maxdepth 1 -type f -name 'epoch_*.ckpt' -printf '%f\n' | sort -V
    )

    TOTAL=${#CHECKPOINTS[@]}
    echo "Checkpoints found: $TOTAL"

    if (( TOTAL > 3 )); then
        DELETE_COUNT=$((TOTAL - 3))

        for ((i = 0; i < DELETE_COUNT; i++)); do
            FILE="$CHECKPOINT_DIR/${CHECKPOINTS[$i]}"

            if [[ "$DRY_RUN" == "true" ]]; then
                echo "[DRY RUN] Would delete: $FILE"
            else
                echo "Deleting: $FILE"
                rm -- "$FILE"
            fi
        done
    else
        echo "No old checkpoints to remove."
    fi
else
    echo "Checkpoint directory does not exist. Skipping."
fi


echo
echo "=== Cache cleanup ==="

if [[ -d "$CACHE_DIR" ]]; then
    echo "Cache contents selected for cleanup:"
    find "$CACHE_DIR" -mindepth 1 -maxdepth 1 -print

    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY RUN] Cache contents would be deleted."
    else
        find "$CACHE_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
        echo "Cache cleanup completed."
    fi
else
    echo "Cache directory does not exist. Skipping."
fi



echo
echo "=== Log cleanup ==="

if [[ -d "$LOG_DIR" ]]; then
    find "$LOG_DIR" -maxdepth 1 -type f -name '*.log' -size +50M -print |
    while IFS= read -r FILE; do
        if [[ "$DRY_RUN" == "true" ]]; then
            echo "[DRY RUN] Would truncate: $FILE"
        else
            echo "Truncating: $FILE"
            : > "$FILE"
        fi
    done

    echo "Log cleanup completed."
else
    echo "Log directory does not exist. Skipping."
fi



echo
echo "=== Disk usage after cleanup ==="
df -h "$DATA_DIR"

echo
echo "=== Cleanup finished ==="
