# Firebase Deploy - Dev vs Prod

**Date:** 2026-01-21

## Project Aliases

The Firebase CLI has been configured with the following aliases:

| Alias | Project ID | Description |
|-------|------------|-------------|
| `default` | `depot-camp---dev` | Default (dev) |
| `dev` | `depot-camp---dev` | Development environment |
| `prod` | `depotcamp-prod` | Production environment |

## Deployment Commands

### Deploy to DEV
```bash
cd /path/to/depotcamp_apis

# Option 1: Using alias
firebase deploy --project dev

# Option 2: Using default
firebase deploy

# Deploy specific function only
firebase deploy --only functions:updatePriceGauge --project dev
```

### Deploy to PROD
```bash
cd /path/to/depotcamp_apis

# Using alias
firebase deploy --project prod

# Deploy specific function only
firebase deploy --only functions:updatePriceGauge --project prod
```

### Check Current Project
```bash
firebase use
```

### Switch Active Project (optional)
```bash
# Switch to dev
firebase use dev

# Switch to prod
firebase use prod
```

## ⚠️ Important Notes

1. **Always verify** which project you're deploying to before running `firebase deploy`
2. **Test on DEV first** before deploying to PROD
3. Use `--only functions:functionName` to deploy specific functions instead of everything
4. Production deployments should be done carefully - consider having a deployment checklist
