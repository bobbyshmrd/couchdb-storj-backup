#!/bin/sh

set -euo pipefail

# Step 1: Initialize CouchDB (create _users and _replicator)
echo "Initializing CouchDB..."
/usr/local/bin/init-couchdb.sh

# Step 2: Start the backup loop as PID 1 (replaces this shell process)
echo "Starting backup loop..."
exec /usr/local/bin/backup-couchdb.sh
