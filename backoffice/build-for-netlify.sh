#!/bin/bash

# Flutter Web Deployment Script for Netlify
# This script builds and commits the Flutter web app for Netlify deployment

set -e  # Exit on error

echo "🚀 Starting Flutter Web Build for Netlify..."

# Step 1: Clean previous build
echo "🧹 Cleaning previous build..."
flutter clean

# Step 2: Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Step 3: Build for web
echo "🔨 Building Flutter web app..."
flutter build web --release -t lib/main_dev.dart

# Step 4: Check if build was successful
if [ ! -f "build/web/flutter_bootstrap.js" ]; then
    echo "❌ Build failed! flutter_bootstrap.js not found"
    exit 1
fi

echo "✅ Build completed successfully!"
echo ""
echo "📁 Build output: build/web/"
echo ""
echo "Next steps:"
echo "1. Commit the build/web folder to Git"
echo "2. Push to your repository"
echo "3. Netlify will auto-deploy"
echo ""
echo "Commands:"
echo "  git add build/web"
echo "  git add netlify.toml"
echo "  git commit -m 'Deploy Flutter web build'"
echo "  git push"
