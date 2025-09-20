# CouchDB Deployment with Automated Backups

This repository contains an Akash SDL (Stack Definition Language) configurations for deploying CouchDB with an automated backup service to Storj using the Akash Console.

## Overview

This deployment consists of two services:
- **CouchDB**: A NoSQL database server (version 3.5.0)
- **couchdb-backup**: An automated backup service that periodically backs up your CouchDB data to Storj

## Prerequisites

- Akash account with sufficient AKT tokens
- Storj account with:
  - Bucket created
  - Access Key ID
  - Secret Access Key

## Deployment via Akash Console

### Step 1: Prepare Environment Variables
You'll need to set the following values in the deployment form:

**Required Variables:**
- `COUCHDB_USER` - Your CouchDB admin username
- `COUCHDB_PASSWORD` - Your secure CouchDB password  
- `STORJ_BUCKET` - Your Storj bucket name
- `AWS_ACCESS_KEY_ID` - Your Storj access key
- `AWS_SECRET_ACCESS_KEY` - Your Storj secret key
- `BACKUP_INTERVAL` - Backup frequency in seconds
 
### Step 2: Deploy via Console
1. Navigate to [Akash Console](https://console.akash.network)
2. Click "Deploy" and "Run Custom Container"
3. Upload the SDL file or paste its contents (deploy.yaml for basic deployment or deploy-shm.yaml for deployment with SHM feature)
4. Fill in the environment variables in the deployment form
5. Review the deployment details and submit
6. Wait for the lease to be created (may take a few minutes)

### Step 3: Access Your Deployment
Once deployed:
- Access CouchDB Fauxton UI through the provided endpoint
- Monitor deployment status in the Console logs

## Resources

- [Akash Console Documentation](https://akash.network/docs/)
- [CouchDB Documentation](https://docs.couchdb.org/en/stable/)
- [Storj Documentation](https://storj.dev/)
