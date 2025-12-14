# Firebase Crashlytics Production Configuration
**Date:** December 14, 2025
**Purpose:** Ensure crash reporting works with code obfuscation (ProGuard/R8) and resource shrinking

---

## 🎯 Overview

This guide ensures that Firebase Crashlytics will correctly capture and display detailed crash reports in production, even with:
- ✅ **Android**: ProGuard/R8 code minification & obfuscation
- ✅ **Android**: Resource shrinking
- ✅ **iOS**: Code optimization and symbol stripping
- ✅ **iOS**: dSYM file generation and upload

---

## 📱 Android Configuration

### 1. **Gradle Plugin Setup**

**Status**: ✅ **CONFIGURED**

The Firebase Crashlytics Gradle plugin has been added to automatically upload ProGuard/R8 mapping files during release builds.

**Files Modified**:

#### `android/settings.gradle.kts`:
```kotlin
plugins {
    // ... other plugins
    id("com.google.firebase.crashlytics") version "3.0.2" apply false
}
```

#### `android/app/build.gradle.kts`:
```kotlin
plugins {
    // ... other plugins
    id("com.google.firebase.crashlytics")  // ✅ Added
}

buildTypes {
    getByName("release") {
        isMinifyEnabled = true
        isShrinkResources = true
        
        // ✅ Enable Crashlytics mapping file upload
        configure<com.google.firebase.crashlytics.buildtools.gradle.CrashlyticsExtension> {
            mappingFileUploadEnabled = true
        }
        
        // ✅ ProGuard rules
        proguardFiles(
            getDefaultProguardFile("proguard-android-optimize.txt"),
            "proguard-rules.pro"
        )
        
        // ✅ NDK debug symbols
        ndk {
            debugSymbolLevel = "FULL"
        }
    }
}
```

### 2. **ProGuard Rules**

**Status**: ✅ **CONFIGURED**

**File**: `android/app/proguard-rules.pro`

Created comprehensive ProGuard rules that:
- ✅ Keep source file names and line numbers
- ✅ Preserve exception classes
- ✅ Keep Firebase Crashlytics classes
- ✅ Keep Flutter framework classes
- ✅ Preserve attributes needed for stack traces
- ✅ Keep all Firebase services (Auth, Firestore, Storage, FCM, Analytics)
- ✅ Remove debug logging in release builds

**Key Rules**:
```proguard
# Keep file names and line numbers for crash reports
-keepattributes SourceFile,LineNumberTable

# Keep exception information
-keep public class * extends java.lang.Exception

# Keep Firebase Crashlytics
-keep class com.google.firebase.crashlytics.** { *; }

# Keep all necessary attributes
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes Exceptions
```

### 3. **What Happens Automatically**

When you build a release APK/AAB:

1. **Code Obfuscation** ✅
   - R8 minifies and obfuscates your code
   - Class/method/field names are shortened (e.g., `com.example.MyClass` → `a.b.c`)

2. **Mapping File Generation** ✅
   - R8 creates a `mapping.txt` file showing original → obfuscated names
   - Location: `android/app/build/outputs/mapping/release/mapping.txt`

3. **Automatic Upload** ✅
   - Crashlytics Gradle plugin automatically uploads `mapping.txt` to Firebase
   - Happens during the build process
   - No manual steps needed!

4. **Symbol De-obfuscation** ✅
   - When a crash occurs, Firebase uses the mapping file
   - Crash reports show original class/method names
   - Full, readable stack traces in Firebase Console

### 4. **Verification**

**Build a release APK**:
```bash
cd android
./gradlew :app:assembleRelease
```

**Check logs for**:
```
> Task :app:uploadCrashlyticsMapping...
Uploading mapping file to Crashlytics...
Successfully uploaded mapping file
```

**Verify in Firebase Console**:
1. Go to Crashlytics → Settings → Symbol files
2. You should see uploaded mapping files for each build

---

## 🍎 iOS Configuration

### 1. **Podfile Configuration**

**Status**: ✅ **CONFIGURED**

**File**: `ios/Podfile`

Updated to ensure dSYM generation:
```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    
    target.build_configurations.each do |config|
      # ✅ Ensure dSYMs are generated
      config.build_settings['DEBUG_INFORMATION_FORMAT'] = 'dwarf-with-dsym'
      
      # ✅ Disable bitcode (reduces upload size)
      config.build_settings['ENABLE_BITCODE'] = 'NO'
    end
  end
end
```

### 2. **dSYM Upload Script**

**Status**: ✅ **CONFIGURED**

**File**: `ios/upload_symbols.sh`

Created automatic dSYM upload script that:
- ✅ Only runs for Release builds
- ✅ Skips simulator builds
- ✅ Finds Crashlytics upload tool automatically
- ✅ Uploads dSYM files to Firebase
- ✅ Shows detailed success/error messages

### 3. **⚠️ MANUAL STEP REQUIRED: Xcode Build Phase**

You need to add the upload script to Xcode (one-time setup):

#### Steps:

1. **Open Xcode Project**:
   ```bash
   cd ios
   open Runner.xcworkspace
   ```

2. **Select Runner Target**:
   - In left sidebar, click on **Runner** (blue icon)
   - Select **Runner** target under TARGETS

3. **Add Build Phase**:
   - Click **Build Phases** tab
   - Click **+** button (top left)
   - Select **New Run Script Phase**

4. **Configure Script**:
   - Drag the new "Run Script" phase to be **AFTER** "Compile Sources"
   - Rename it to: **"Upload dSYMs to Crashlytics"**
   - Set Shell: `/bin/bash`
   - Paste this script:
     ```bash
     "${PROJECT_DIR}/upload_symbols.sh"
     ```
   - **Important**: Check **"Run script only when installing"**

5. **Add Input Files** (Optional but recommended):
   ```
   ${DWARF_DSYM_FOLDER_PATH}/${DWARF_DSYM_FILE_NAME}/Contents/Resources/DWARF/${TARGET_NAME}
   $(SRCROOT)/$(BUILT_PRODUCTS_DIR)/$(INFOPLIST_PATH)
   ```

6. **Save and Build**:
   - ⌘+B to build
   - Check build logs for "✅ Successfully uploaded dSYMs"

#### Alternative: Add via Command Line

You can also add the build phase using this Ruby script (experimental):

```bash
cd ios
ruby <<'EOF'
require 'xcodeproj'
project_path = 'Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

# Add run script build phase
phase = target.new_shell_script_build_phase('Upload dSYMs to Crashlytics')
phase.shell_script = '"${PROJECT_DIR}/upload_symbols.sh"'
phase.run_only_for_deployment_postprocessing = '1'

project.save
puts "✅ Build phase added successfully"
EOF
```

### 4. **What Happens Automatically**

When you build for release:

1. **Code Optimization** ✅
   - Swift compiler optimizes code
   - Debug symbols are stripped from binary

2. **dSYM Generation** ✅
   - Xcode generates `.dSYM` files containing debug symbols
   - Location: `ios/build/Runner.app.dSYM`

3. **Automatic Upload** ✅
   - After successful build, our script runs
   - dSYM files are uploaded to Firebase
   - Happens automatically, no manual steps!

4. **Symbol Restoration** ✅
   - When a crash occurs, Firebase matches crash address to dSYM
   - Crash reports show original function names and line numbers
   - Full, readable stack traces in Firebase Console

### 5. **Verification**

**Build for release**:
```bash
flutter build ios --release
```

**Check Xcode build logs for**:
```
📤 Uploading dSYMs to Firebase Crashlytics...
✅ Successfully uploaded dSYMs to Firebase Crashlytics
```

**Verify in Firebase Console**:
1. Go to Crashlytics → Settings → Symbol files
2. You should see uploaded dSYM files for each build

---

## 🧪 Testing

### Android

1. **Build release APK with test crash**:
   ```bash
   flutter build apk --release
   ```

2. **Install on device**:
   ```bash
   adb install build/app/outputs/flutter-apk/app-release.apk
   ```

3. **Trigger test crash**:
   - Add a test button in your app (temporarily):
     ```dart
     ElevatedButton(
       onPressed: () => FirebaseCrashlytics.instance.crash(),
       child: Text("Test Crash"),
     )
     ```
   - Open app and tap button
   - App will crash

4. **Verify in Firebase Console** (wait 5-10 minutes):
   - Go to Crashlytics
   - You should see the crash with **full readable stack trace**
   - Class names should be original (not obfuscated like `a.b.c`)

### iOS

1. **Build release IPA**:
   ```bash
   flutter build ios --release
   ```

2. **Archive in Xcode**:
   - Open Xcode
   - Product → Archive
   - Distribute App → Development

3. **Install on device via Xcode**

4. **Trigger test crash** (same as Android)

5. **Verify in Firebase Console** (wait 5-10 minutes):
   - Go to Crashlytics
   - You should see the crash with **full readable stack trace**
   - Function names should be original Swift/Objective-C names

---

## 📊 What You'll See in Firebase Console

### Before Configuration (❌ Bad):
```
Exception: java.lang.NullPointerException
  at a.b.c.d(Unknown Source)
  at e.f.g.h(Unknown Source)
  at i.j.k(Unknown Source)
```

### After Configuration (✅ Good):
```
Exception: java.lang.NullPointerException: Attempt to invoke virtual method...
  at com.depotcamp.app.anomaly.AnomalyScreen.loadAnomalies(AnomalyScreen.dart:45)
  at com.depotcamp.app.anomaly.AnomalyCubit.refresh(AnomalyCubit.dart:78)
  at com.depotcamp.app.home.HomeScreen.initState(HomeScreen.dart:23)
```

**Benefits**:
- ✅ Real file names
- ✅ Real line numbers
- ✅ Full method/class names
- ✅ Dart file references
- ✅ Easy to debug

---

## 🔧 Troubleshooting

### Android: Mapping Files Not Uploaded

**Symptoms**:
- Obfuscated stack traces in Crashlytics
- Class names like `a.b.c` instead of real names

**Solutions**:

1. **Check Gradle plugin is applied**:
   ```bash
   cd android
   ./gradlew :app:dependencies | grep crashlytics
   ```
   Should show: `com.google.firebase:firebase-crashlytics-gradle`

2. **Check mapping file exists**:
   ```bash
   ls android/app/build/outputs/mapping/release/
   ```
   Should show `mapping.txt`

3. **Manually upload mapping file**:
   ```bash
   cd android
   ./gradlew :app:uploadCrashlyticsMappingFileRelease
   ```

4. **Check build logs**:
   Look for errors during `:app:uploadCrashlyticsMapping...`

5. **Verify Firebase project**:
   - Check `android/app/google-services.json` is up to date
   - Verify package name matches Firebase Console

### iOS: dSYM Files Not Uploaded

**Symptoms**:
- Missing symbolication in crash reports
- Hex addresses instead of function names

**Solutions**:

1. **Check dSYM generation**:
   - Open Xcode build settings
   - Search for "Debug Information Format"
   - Should be: **DWARF with dSYM File** for Release

2. **Check build phase exists**:
   - Open Xcode → Target → Build Phases
   - Look for "Upload dSYMs to Crashlytics" phase
   - Should be after "Compile Sources"

3. **Check script permissions**:
   ```bash
   ls -l ios/upload_symbols.sh
   ```
   Should show `-rwxr-xr-x` (executable)

4. **Manually upload dSYMs**:
   ```bash
   cd ios
   "${PODS_ROOT}/FirebaseCrashlytics/upload-symbols" \
     -gsp Runner/GoogleService-Info.plist \
     -p ios \
     build/Runner.app.dSYM
   ```

5. **Check Crashlytics pod installed**:
   ```bash
   cd ios
   pod list | grep Crashlytics
   ```
   Should show `FirebaseCrashlytics`

### Build Errors After Configuration

**Issue**: Build fails with ProGuard/R8 errors

**Solution**: Add specific rules to `proguard-rules.pro`:
```proguard
# If you get errors for a specific class:
-keep class your.package.YourClass { *; }

# If you get "can't find referenced class":
-dontwarn the.missing.Class
```

**Issue**: iOS build fails with dSYM errors

**Solution**:
1. Clean build folder: Product → Clean Build Folder (⇧⌘K)
2. Delete derived data:
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData
   ```
3. Re-run pod install:
   ```bash
   cd ios && pod install
   ```

---

## 📋 Deployment Checklist

### Before Release

- [ ] Android: Crashlytics Gradle plugin added ✅
- [ ] Android: ProGuard rules file created ✅
- [ ] Android: Mapping file upload enabled ✅
- [ ] iOS: Podfile updated for dSYM generation ✅
- [ ] iOS: Upload script created and executable ✅
- [ ] iOS: Xcode build phase added ⚠️ **MANUAL STEP**
- [ ] Test crash in debug mode
- [ ] Build release APK/IPA
- [ ] Verify mapping/dSYM upload in logs
- [ ] Test crash in release build
- [ ] Verify symbolication in Firebase Console

### After Release

- [ ] Monitor Crashlytics for first 24 hours
- [ ] Verify all crashes are properly symbolicated
- [ ] Check crash-free users percentage (target: >99%)
- [ ] Set up alerts for critical crashes
- [ ] Review top crashes weekly

---

## 📚 Additional Resources

- [Firebase Crashlytics Documentation](https://firebase.google.com/docs/crashlytics)
- [Android ProGuard Rules](https://firebase.google.com/docs/crashlytics/get-deobfuscated-reports?platform=android)
- [iOS dSYM Files](https://firebase.google.com/docs/crashlytics/get-deobfuscated-reports?platform=ios)
- [Troubleshooting Guide](https://firebase.google.com/docs/crashlytics/troubleshooting)

---

## ✅ Configuration Summary

| Platform | Component | Status | Auto/Manual |
|----------|-----------|--------|-------------|
| **Android** | Crashlytics Gradle Plugin | ✅ Done | Auto |
| **Android** | ProGuard Rules | ✅ Done | Auto |
| **Android** | Mapping Upload | ✅ Done | Auto |
| **Android** | NDK Symbols | ✅ Done | Auto |
| **iOS** | Podfile Config | ✅ Done | Auto |
| **iOS** | Upload Script | ✅ Done | Auto |
| **iOS** | Xcode Build Phase | ⚠️ Required | **MANUAL** |

---

**Last Updated**: December 14, 2025
**Configuration Status**: ✅ Complete (except iOS Xcode build phase)
**Testing Status**: ⏳ Pending
**Production Ready**: ⚠️ After iOS manual step
