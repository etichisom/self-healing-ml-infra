
#!/usr/bin/env bash

set -euo pipefail

CACHE_DIR="/data/cache"

echo "=== Disk cleanup started ==="

if [[ ! -d "$CACHE_DIR" ]]; then
    echo "ERROR: Cache directory does not exist: $CACHE_DIR"
    exit 1
fi

echo "Disk usage before cleanup:"
df -h /data

echo
echo "Temporary files selected for cleanup:"
find "$CACHE_DIR" -maxdepth 1 -type f -name 'dataset_*.tmp' -print

FILE_COUNT=$(find "$CACHE_DIR" -maxdepth 1 -type f -name 'dataset_*.tmp' | wc -l | tr -d ' ')

echo
echo "Files selected: $FILE_COUNT"

if [[ "${DRY_RUN:-true}" == "true" ]]; then
    echo "DRY RUN: No files have been deleted."
    echo "Set DRY_RUN=false to perform cleanup."
else
    find "$CACHE_DIR" -maxdepth 1 -type f -name 'dataset_*.tmp' -delete
    echo "Cleanup completed."
fi

echo
echo "Disk usage after cleanup:"
df -h /data

echo "=== Disk cleanup finished ==="
