#!/usr/bin/env bash

set -Eeuo pipefail

LOG_FILE="/var/log/ci-docker-cleanup.log"
LOCK_FILE="/run/lock/ci-docker-cleanup.lock"
RETENTION="168h"

exec >> "$LOG_FILE" 2>&1

echo
echo "=========================================="
echo "Cleanup started: $(date)"
echo "=========================================="

# Prevent overlapping cleanup executions.
exec 9>"$LOCK_FILE"

if ! flock -n 9; then
    echo "Another cleanup process is running. Exiting."
    exit 0
fi

# Verify Docker is available.
if ! docker info >/dev/null 2>&1; then
    echo "ERROR: Docker daemon is unavailable."
    exit 1
fi

echo "Docker status: available"

echo "Disk usage before cleanup:"
df -h /

echo "Docker storage before cleanup:"
docker system df

echo "Removing build cache older than $RETENTION..."
docker builder prune \
    --filter "until=$RETENTION" \
    --force

echo "Removing unused images older than $RETENTION..."
docker image prune -a \
    --filter "until=$RETENTION" \
    --force

echo "Docker storage after cleanup:"
docker system df

echo "Disk usage after cleanup:"
df -h /

echo "Cleanup completed: $(date)"
echo "Volumes were not targeted."
