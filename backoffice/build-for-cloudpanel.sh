#!/bin/bash

# Flutter Web Deployment Script for CloudPanel/IONOS
# This script builds and prepares the Flutter web app for CloudPanel deployment

set -e  # Exit on error

echo "🚀 Starting Flutter Web Build for CloudPanel..."
echo ""

# Step 1: Check if we're in the right directory
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: pubspec.yaml not found!"
    echo "Please run this script from the backoffice directory"
    exit 1
fi

# Step 2: Ask for environment
echo "Select environment:"
echo "1) Production (main_prod.dart)"
echo "2) Development (main_dev.dart)"
read -p "Enter choice [1-2]: " env_choice

case $env_choice in
    1)
        TARGET="lib/main_prod.dart"
        ENV_NAME="PRODUCTION"
        ;;
    2)
        TARGET="lib/main_dev.dart"
        ENV_NAME="DEVELOPMENT"
        ;;
    *)
        echo "❌ Invalid choice. Exiting."
        exit 1
        ;;
esac

echo ""
echo "📦 Building for: $ENV_NAME"
echo "🎯 Target: $TARGET"
echo ""

# Step 3: Clean previous build
echo "🧹 Cleaning previous build..."
flutter clean

# Step 4: Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Step 5: Build for web
echo "🔨 Building Flutter web app..."
flutter build web --release -t $TARGET --base-href /

# Step 6: Check if build was successful
if [ ! -f "build/web/flutter_bootstrap.js" ]; then
    echo "❌ Build failed! flutter_bootstrap.js not found"
    exit 1
fi

echo ""
echo "✅ Build completed successfully!"
echo ""

# Step 7: Create deployment archive
echo "📦 Creating deployment archive..."
cd build/web
zip -r backoffice-web.zip .
cd ../..

echo ""
echo "✅ Deployment archive created!"
echo ""
echo "📁 Build output: build/web/"
echo "📦 Archive: build/web/backoffice-web.zip"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎉 Ready for deployment to CloudPanel!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Next steps:"
echo ""
echo "OPTION 1 - Upload ZIP via SFTP:"
echo "  1. Connect to server with FileZilla (SFTP)"
echo "  2. Upload: build/web/backoffice-web.zip"
echo "  3. SSH into server and unzip files"
echo ""
echo "OPTION 2 - Upload all files via SFTP:"
echo "  1. Connect to server with FileZilla (SFTP)"
echo "  2. Navigate to: /home/[user]/htdocs/[domain]/"
echo "  3. Upload all files from: build/web/"
echo ""
echo "OPTION 3 - Copy files directly (if server is local):"
echo "  cp -r build/web/* /path/to/server/htdocs/"
echo ""
echo "📖 Full deployment guide:"
echo "  docs/generated/CLOUDPANEL_IONOS_DEPLOYMENT.md"
echo ""
