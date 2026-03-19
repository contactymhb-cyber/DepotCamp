#!/bin/bash

# Firebase Crashlytics dSYM Upload Script
# This script automatically uploads debug symbols to Firebase Crashlytics
# after each build to enable proper crash symbolication in production

# Exit on error
set -e

# Check if this is a release build (skip for debug/simulator builds)
if [ "${CONFIGURATION}" != "Release" ] && [ "${CONFIGURATION}" != "Release-prod" ] && [ "${CONFIGURATION}" != "Release-dev" ]; then
    echo "⚠️ Skipping dSYM upload for ${CONFIGURATION} configuration"
    exit 0
fi

# Check if building for device (not simulator)
if [ "${EFFECTIVE_PLATFORM_NAME}" == "-iphonesimulator" ]; then
    echo "⚠️ Skipping dSYM upload for simulator build"
    exit 0
fi

echo "📤 Uploading dSYMs to Firebase Crashlytics..."

# Find the Crashlytics upload script
CRASHLYTICS_SCRIPT="${PODS_ROOT}/FirebaseCrashlytics/upload-symbols"

if [ ! -f "${CRASHLYTICS_SCRIPT}" ]; then
    echo "❌ Error: Firebase Crashlytics upload script not found"
    echo "   Expected location: ${CRASHLYTICS_SCRIPT}"
    echo "   Make sure you have run 'pod install' in the ios directory"
    exit 1
fi

# Find GoogleService-Info.plist
GOOGLE_SERVICE_INFO="${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"

if [ ! -f "${GOOGLE_SERVICE_INFO}" ]; then
    echo "❌ Error: GoogleService-Info.plist not found"
    echo "   Expected location: ${GOOGLE_SERVICE_INFO}"
    exit 1
fi

# Upload dSYMs
"${CRASHLYTICS_SCRIPT}" \
    -gsp "${GOOGLE_SERVICE_INFO}" \
    -p ios \
    "${DWARF_DSYM_FOLDER_PATH}/${DWARF_DSYM_FILE_NAME}"

if [ $? -eq 0 ]; then
    echo "✅ Successfully uploaded dSYMs to Firebase Crashlytics"
else
    echo "❌ Failed to upload dSYMs to Firebase Crashlytics"
    exit 1
fi
