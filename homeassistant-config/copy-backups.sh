#!/bin/sh
# Copies Home Assistant's backups to a second NAS. Runs in the ha-backup-copy container.
# /source is Home Assistant's backup folder (read-only); /dest is the other NAS (NFS).
# Copies of automatic backups are deleted from /dest after KEEP_DAYS days.
SOURCE=/source
DEST=/dest
KEEP_DAYS=30
OK_FILE=/tmp/last-success   # the container's health check reads this

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*"; }

run() {
  # Skip files changed in the last 10 minutes: Home Assistant may still be writing them.
  find "$SOURCE" -maxdepth 1 -type f -name '*.tar' -mmin +10 > /tmp/files || return 1
  while IFS= read -r file; do
    name=${file##*/}
    [ -f "$DEST/$name" ] && [ "$(stat -c %s "$file")" = "$(stat -c %s "$DEST/$name")" ] && continue
    if cp "$file" "$DEST/$name.partial" && cmp -s "$file" "$DEST/$name.partial" &&
      touch -r "$file" "$DEST/$name.partial" && mv "$DEST/$name.partial" "$DEST/$name"; then
      log "copied $name"
    else
      log "ERROR: could not copy $name"
      return 1
    fi
  done < /tmp/files

  # Also fail if Home Assistant has stopped making backups.
  if [ -z "$(find "$SOURCE" -maxdepth 1 -type f -name '*.tar' -mtime -2)" ]; then
    log "ERROR: no Home Assistant backup from the last 2 days"
    return 1
  fi
  # Fail if the other NAS has gone away, even when there is nothing new to copy.
  ls "$DEST" > /dev/null || { log "ERROR: cannot read the other NAS"; return 1; }

  # Only reached when everything above worked, so old copies stay if backups stop.
  # Skips anything Home Assistant still has, and backups made by hand.
  find "$DEST" -maxdepth 1 -type f -name 'Automatic_backup_*.tar' -mtime "+$KEEP_DAYS" > /tmp/old || return 1
  while IFS= read -r file; do
    [ -e "$SOURCE/${file##*/}" ] && continue
    rm "$file" || { log "ERROR: could not delete ${file##*/}"; return 1; }
    log "deleted ${file##*/} (older than $KEEP_DAYS days)"
  done < /tmp/old
  touch "$OK_FILE"
}

trap 'exit 0' TERM INT
log "checking for new backups every hour"
while :; do
  run
  sleep 3600 &
  wait $!
done
