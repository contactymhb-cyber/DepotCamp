#!/bin/bash

# Deploy Firebase Storage Rules to Production
# Run this script after the Google Cloud API quota resets (5-10 minutes)

echo "🚀 Deploying Storage Rules to Production..."
echo ""
echo "Project: depotcamp-prod"
echo "Rules file: storage.rules"
echo ""

cd /Users/tchisky/StudioProjects/DepotCamp

firebase deploy --only storage --project prod

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Production deployment successful!"
    echo ""
    echo "Test the chat attachments:"
    echo "1. Open mobile app in production mode"
    echo "2. Go to chat screen"
    echo "3. Try sending an attachment"
    echo ""
    echo "Firebase Console: https://console.firebase.google.com/project/depotcamp-prod/storage"
else
    echo ""
    echo "❌ Deployment failed!"
    echo ""
    echo "If you see quota error, wait a few more minutes and try again."
    echo ""
    echo "Or manually enable Storage API:"
    echo "https://console.cloud.google.com/apis/library/firebasestorage.googleapis.com?project=depotcamp-prod"
fi
