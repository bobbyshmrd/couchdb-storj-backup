#!/bin/sh

set -euo pipefail

BACKUP_DIR="/backups"
COUCH_URL="${COUCHDB_URL:-http://couchdb:5984}"
COUCH_USER="${COUCHDB_USER:-admin}"
COUCH_PASS="${COUCHDB_PASSWORD:-password}"
STORJ_BUCKET="${STORJ_BUCKET:-your-storj-bucket}"
BACKUP_INTERVAL="${BACKUP_INTERVAL:-43200}"  # 43200 = 12 hours in seconds

# Ensure backup directory exists
mkdir -p "$BACKUP_DIR"

# Validate CouchDB connectivity
echo "Checking CouchDB connectivity: $COUCH_URL"
curl -s -u "$COUCH_USER:$COUCH_PASS" "$COUCH_URL/_up" > /dev/null || {
  echo "Error: CouchDB is unreachable. Waiting 30s before exit."
  sleep 30
  exit 1
}

echo "CouchDB is reachable. Starting backup loop every $BACKUP_INTERVAL seconds."

while true; do
  DATE=$(date +%Y%m%d-%H%M)
  RUN_DIR="/tmp/couchbackup-$DATE"
  ARCHIVE="$BACKUP_DIR/backup-$DATE.tar.gz"

  echo "[$(date)] Starting backup..."

  # Create temp directory for this backup
  mkdir -p "$RUN_DIR"

  # Get list of databases
  echo "Fetching database list..."
  DBS=$(curl -s -u "$COUCH_USER:$COUCH_PASS" "$COUCH_URL/_all_dbs" | jq -r '.[]' 2>/dev/null)

  if [ -z "$DBS" ]; then
    echo "Warning: No databases found. Skipping backup."
    sleep 5
    continue
  fi

  # Backup each database using _all_docs (compatible with BusyBox)
  for DB in $DBS; do
    OUTPUT_FILE="$RUN_DIR/$DB.json"
    echo "Backing up database: $DB → $OUTPUT_FILE"

    # Use curl to fetch all docs, including design docs and attachments
    curl -s -u "$COUCH_USER:$COUCH_PASS" \
      "$COUCH_URL/$DB/_all_docs?include_docs=true" \
      > "$OUTPUT_FILE" || {
      echo "Failed to backup $DB. Skipping..."
      continue
    }

    # Validate that the file is not empty or malformed
    if [ ! -s "$OUTPUT_FILE" ] || ! grep -q '"rows"' "$OUTPUT_FILE"; then
      echo "Warning: Backup for $DB appears invalid (empty or malformed). Skipping."
      rm -f "$OUTPUT_FILE"
      continue
    fi
  done

  # Create archive
  echo "Creating archive: $ARCHIVE"
  tar -czf "$ARCHIVE" -C "$RUN_DIR" . 2>/dev/null

  # Clean up
  rm -rf "$RUN_DIR"

  # Check if archive is empty
  if [ ! -s "$ARCHIVE" ]; then
    echo "Error: Archive is empty. No backups created."
    sleep 5
    continue
  fi

  # Rclone config
  rclone config create storj s3 \
  provider Storj \
  access_key_id $AWS_ACCESS_KEY_ID \
  secret_access_key $AWS_SECRET_ACCESS_KEY \
  endpoint https://gateway.storjshare.io \
  region $AWS_DEFAULT_REGION

  # Upload to Storj using rclone
  echo "Uploading to Storj: $ARCHIVE"
  rclone copy "$ARCHIVE" "storj://$STORJ_BUCKET/backups/"

  if [ $? -eq 0 ]; then
    echo "Upload to Storj successful."
  else
    echo "Warning: Upload to Storj failed. File remains locally."
  fi

  # Keep only last 5 backups
  ls -t "$BACKUP_DIR"/backup-*.tar.gz | tail -n +6 | xargs -r rm -f

  echo "Backup completed: $ARCHIVE"

  # Wait for next cycle
  echo "Next backup in $BACKUP_INTERVAL seconds..."
  sleep "$BACKUP_INTERVAL"
done
