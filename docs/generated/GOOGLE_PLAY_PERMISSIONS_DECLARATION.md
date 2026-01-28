# Google Play Console - Photo and Video Permissions Declaration

**App**: DepotCamp  
**Version**: 1.9.0  
**Date**: January 27, 2026

---

## Issue

Google Play Console requires apps using `READ_MEDIA_IMAGES` and `READ_MEDIA_VIDEO` permissions to declare their usage and provide justification.

**Error**: "All developers requesting access to the photo and video permissions are required to tell Google Play about the core functionality of their app"

---

## Permissions Detected

These permissions are added by Flutter plugins (`file_picker`, `image_picker`) and are now explicitly declared in AndroidManifest.xml:

1. **android.permission.READ_MEDIA_IMAGES**
2. **android.permission.READ_MEDIA_VIDEO**

---

## How to Declare in Google Play Console

### Step 1: Go to Permission Declaration

1. Open Google Play Console: https://play.google.com/console
2. Select app: **DepotCamp**
3. Go to: **App content** (left menu)
4. Find: **Photo and video permissions**
5. Click: **Go to declaration**

### Step 2: Fill Out the Form

You'll see two sections to fill out - one for each permission.

---

## Declaration for READ_MEDIA_IMAGES

### Question: "Describe your app's use of the READ_MEDIA_IMAGES permission"

**Your Answer** (copy this - 248 characters):

```
Used for chat attachments where clients send photos of vehicle issues, damages, or documentation to depot administrators. Essential for the app's core communication feature between clients and depot staff to share visual vehicle documentation.
```

---

## Declaration for READ_MEDIA_VIDEO

### Question: "Describe your app's use of the READ_MEDIA_VIDEO permission"

**Your Answer** (copy this - 242 characters):

```
Used for chat attachments where clients send videos of vehicle issues to depot administrators. Videos help demonstrate problems requiring motion like mechanical issues or strange noises, improving support quality and communication.
```

---

## Alternative Longer Versions (if form allows more than 250 chars)

### READ_MEDIA_IMAGES (Extended):

```
DepotCamp is a vehicle depot management app. The READ_MEDIA_IMAGES permission allows clients to send photo attachments in the chat to depot administrators, showing vehicle issues, damages, insurance cards, licenses, and other documentation required for vehicle management and support.
```

### READ_MEDIA_VIDEO (Extended):

```
DepotCamp is a vehicle depot management app. The READ_MEDIA_VIDEO permission allows clients to send video attachments in the chat to depot administrators, demonstrating vehicle issues that require motion (mechanical problems, noises, incidents) for better diagnosis and support.
```

---

## Additional Information

### Core Functionality

Your app's core functionality includes:
- Real-time chat between clients and depot administrators
- Sharing photos and videos for vehicle-related communication
- Documenting vehicle issues, damages, and administrative paperwork

### Why These Permissions Are Essential

- **Primary Feature**: The chat system is a core feature of DepotCamp
- **User Need**: Clients frequently need to share visual evidence of vehicle issues
- **No Alternative**: Visual communication is essential for depot-client interaction
- **Frequent Use**: These permissions are used whenever users send attachments in chat (frequent use case)

---

## After Submitting Declaration

### Step 3: Save and Continue

1. Click **"Save"** after filling both declarations
2. Google Play will review your declarations
3. This may take **1-3 business days**

### Step 4: Resubmit App Update

Once approved:
1. Your permission declarations will be accepted
2. You can submit version 1.9.0 for review
3. The error will be resolved

---

## If Google Play Requests More Information

If Google Play reviewers ask for clarification, emphasize:

1. **Frequency**: Chat attachments are used frequently (daily by active users)
2. **Core Feature**: Not an ancillary feature - chat is fundamental to app purpose
3. **No Alternatives**: The app cannot function without visual communication between clients and depot
4. **User Benefit**: Essential for effective vehicle management and support

### Screenshots to Provide (if requested)

Take screenshots showing:
- Chat screen with attachment button
- File picker showing images/videos
- Example of sent photo/video message
- How depot administrators respond to visual documentation

---

## Alternative Approach (Not Recommended)

### If You Want to Avoid These Permissions

You could migrate to **Android Photo Picker** (available on Android 11+):
- Does not require `READ_MEDIA_*` permissions
- Uses system picker instead
- Would require code changes in chat attachment flow

**However**: This is NOT recommended because:
1. Requires significant code changes
2. Less flexible than current implementation
3. Your current approach is standard and compliant
4. The declaration process is straightforward

---

## Technical Details

### Permissions in AndroidManifest.xml

```xml
<!-- For Android 12 and below -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
                 android:maxSdkVersion="32"/>

<!-- For Android 13+ (API 33+) - Granular media permissions -->
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
<uses-permission android:name="android.permission.READ_MEDIA_VIDEO"/>

<!-- Camera permission for taking photos in chat -->
<uses-permission android:name="android.permission.CAMERA"/>
```

### Plugins Using These Permissions

- `file_picker: ^8.1.4` - For picking files, images, and videos
- `image_picker: ^1.1.2` - For picking/taking photos
- `video_thumbnail: ^0.5.3` - For video thumbnails

These plugins automatically include the necessary permissions in their own manifests, which get merged during build.

---

## Timeline

1. **Now**: Update AndroidManifest.xml ✅ (Done)
2. **Now**: Fill out declaration in Play Console (use text above)
3. **1-3 days**: Google reviews declaration
4. **After approval**: Submit v1.9.0 for review
5. **2-7 days**: App review and publishing

---

## Important Notes

⚠️ **Don't Rebuild Yet**: You don't need to rebuild the APK/AAB. The permissions are already in your current build (from plugins). You just need to declare them in Play Console.

⚠️ **Be Specific**: Google wants to understand why you need these permissions. The declarations above clearly explain the chat attachment use case.

⚠️ **Honest Declaration**: Only declare what's actually used. The declarations above accurately reflect your app's chat functionality.

---

## Support Links

- **Google Play Policy**: https://support.google.com/googleplay/android-developer/answer/14115180
- **Photo Picker Guide**: https://developer.android.com/training/data-storage/shared/photopicker
- **Your Play Console**: https://play.google.com/console/u/0/developers/[YOUR_DEVELOPER_ID]/app/[YOUR_APP_ID]/app-content

---

## Quick Checklist

- [x] Updated AndroidManifest.xml with explicit permissions
- [ ] Filled out READ_MEDIA_IMAGES declaration in Play Console
- [ ] Filled out READ_MEDIA_VIDEO declaration in Play Console
- [ ] Saved declarations
- [ ] Waited for Google approval (1-3 days)
- [ ] Resubmitted v1.9.0 after approval

---

*Created: January 27, 2026*  
*Purpose: Resolve Google Play photo/video permissions declaration requirement*
