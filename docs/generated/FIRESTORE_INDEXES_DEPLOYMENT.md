# Firestore Indexes Deployment Guide

**Date:** 2026-01-21

## Overview

Firestore composite indexes are required for queries that use multiple fields with `where` clauses or combine `where` with `orderBy`. Without these indexes, queries will fail with a "requires an index" error.

## Index File Location

```
firebase_functions/firestore.indexes.json
```

## Configured Indexes

Only **composite indexes** (2+ fields) need to be defined. Single-field indexes are created automatically by Firestore.

| Collection | Fields | Purpose |
|------------|--------|---------|
| `clientsOffers` | `clientUid` + `status` | Check max active/pending offers per client |
| `clientsOffers` | `clientUid` + `createdAt` (desc) | Get all offers for a client, sorted |
| `clientsOffers` | `status` + `scheduleTime` | Find pending offers ready to activate |
| `scheduledNotifications` | `status` + `scheduleTime` | Find pending notifications to send |
| `scheduledNotifications` | `clientUid` + `scheduleTime` (desc) | Get client's scheduled notifications, sorted |
| `anomalies` | `clientUid` + `createdAt` (desc) | Get client's anomalies, sorted |

### Automatic Single-Field Indexes (no config needed)

These are created automatically by Firestore:
- `notifications.timestamp`
- `messages.timestamp`
- `levels.order`

## Deployment Commands

### Deploy Indexes to DEV
```bash
cd /Users/tchisky/StudioProjects/DepotCamp/firebase_functions
firebase deploy --only firestore:indexes --project dev
```

### Deploy Indexes to PROD
```bash
cd /Users/tchisky/StudioProjects/DepotCamp/firebase_functions
firebase deploy --only firestore:indexes --project prod
```

### Deploy Both Functions AND Indexes
```bash
# To DEV
firebase deploy --only functions,firestore:indexes --project dev

# To PROD
firebase deploy --only functions,firestore:indexes --project prod
```

### Deploy Everything (Functions + Indexes)
```bash
# To DEV
firebase deploy --project dev

# To PROD
firebase deploy --project prod
```

## Project Aliases

| Alias | Project ID | Environment |
|-------|------------|-------------|
| `default` | `depot-camp---dev` | Development |
| `dev` | `depot-camp---dev` | Development |
| `prod` | `depotcamp-prod` | Production |

## Verification

After deploying indexes, verify them in the Firebase Console:
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project (dev or prod)
3. Navigate to **Firestore Database** → **Indexes**
4. Confirm all indexes show status "Enabled" (✓)

## ⚠️ Important Notes

1. **Index creation takes time**: Composite indexes may take several minutes to build, especially on collections with many documents.

2. **Deploy to DEV first**: Always test on development before deploying to production.

3. **Index status**: New indexes will show as "Building" initially. Wait for them to become "Enabled" before testing.

4. **No downtime**: Deploying indexes doesn't affect existing queries. New indexes are built in the background.

5. **Order matters**: Some queries require specific field ordering (ascending vs descending). The index configuration must match.

## Troubleshooting

### "Missing index" error
If you see an error like:
```
The query requires an index. You can create it here: https://...
```
Click the link to create the missing index in Firebase Console, then add it to `firestore.indexes.json` for future deployments.

### Slow index building
For large collections, index building can take 10-30 minutes. Check progress in Firebase Console → Firestore → Indexes.

### Deploy fails
Ensure you're authenticated:
```bash
firebase login
firebase projects:list  # Verify you have access
```
