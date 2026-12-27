#!/bin/bash
# downtime.sh - warn players, save the world, power off, wake at WAKE (local time).

WAKE="05:30"      # when the BIOS alarm wakes the machine
BACK="05:35"      # what players are told (wake + boot time)
MC_COMPOSE="/opt/docker/minecraft/compose.yml"
FAST="${FAST:-0}" # FAST=1 skips the waiting, for testing

pause() { [ "$FAST" = 1 ] || sleep "$1"; }
mc() { timeout 20 docker compose -f "$MC_COMPOSE" exec -T mc rcon-cli "$@" || echo "rcon failed: $*"; }

echo "Sending MC-server warnings..."
mc "say Server shuts down for the night in 10 minutes, back around $BACK."
pause 300
mc "say Server shuts down in 5 minutes."
pause 240
mc "say Server shuts down in 1 minute."
pause 60

# let a running backup finish (up to 20 minutes)
for _ in $(seq 40); do
  pgrep -f minecraft-backup.sh >/dev/null || break      # Check if backup.sh is running (ignore output). If not running, break loop 
  pause 30
done

mc "save-all flush"
pause 10

# absolute wake time in local time; use tomorrow if today's is already past
wake=$(date -d "$WAKE" +%s)
[ "$wake" -le "$(date -d '+5 min' +%s)" ] && wake=$(date -d "tomorrow $WAKE" +%s)

echo "Powering off, waking at $(date -d @"$wake")"
exec /usr/sbin/rtcwake -m off -t "$wake"