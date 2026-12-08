#!/usr/bin/env bash

# Simulates an ML training job filling /data
set -euo pipefail

mkdir -p /data/checkpoints /data/cache /data/logs

for epoch in $(seq 1 40); do
  dd if=/dev/zero of=/data/checkpoints/epoch_${epoch}.ckpt bs=1M count=10 status=none

  dd if=/dev/zero of=/data/cache/dataset_${epoch}.tmp bs=1M count=3 status=none

  echo "epoch ${epoch} loss=$RANDOM" >> /data/logs/train.log

  echo "epoch ${epoch} done"
  sleep 2
done
