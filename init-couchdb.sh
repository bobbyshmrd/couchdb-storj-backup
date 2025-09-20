#!/bin/sh

set -euo pipefail

COUCH_URL="http://${COUCHDB_USER:-admin}:${COUCHDB_PASSWORD:-password}@couchdb:5984"
MAX_RETRIES=30
RETRY_DELAY=2

echo "Waiting for CouchDB to be ready..."

for i in $(seq 1 $MAX_RETRIES); do
  if curl -s -f "$COUCH_URL/_up" > /dev/null; then
    echo "CouchDB is ready."
    break
  fi
  echo "Still waiting... ($i/$MAX_RETRIES)"
  sleep $RETRY_DELAY
done

# Create _users if missing
if curl -s -f "$COUCH_URL/_users" > /dev/null; then
  echo "_users database already exists."
else
  echo "Creating _users database..."
  curl -X PUT "$COUCH_URL/_users" -H "Content-Type: application/json"
fi

# Create _replicator if missing
if curl -s -f "$COUCH_URL/_replicator" > /dev/null; then
  echo "_replicator database already exists."
else
  echo "Creating _replicator database..."
  curl -X PUT "$COUCH_URL/_replicator" -H "Content-Type: application/json"
fi

# Create the admin user document in _users
USER_DOC=$(cat <<EOF
{
  "_id": "org.couchdb.user:admin",
  "name": "${COUCHDB_USER:-admin}",
  "password": "${COUCHDB_PASSWORD:-password}",
  "roles": [],
  "type": "user"
}
EOF
)

echo "Creating admin user in _users..."
curl -X PUT "$COUCH_URL/_users/org.couchdb.user:admin" \
  -H "Content-Type: application/json" \
  -d "$USER_DOC" \
  && echo "Admin user created successfully." \
  || { echo "Failed to create admin user."; exit 1; }

echo "CouchDB initialization complete."
