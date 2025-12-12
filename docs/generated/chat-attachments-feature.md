# Chat Attachments Feature

## Overview

The Chat Attachments feature enables users to send images, videos, and files through the chat interface. It implements a WhatsApp-style user experience with preview screens, progress indicators, and full-screen media viewing capabilities.

## Table of Contents

1. [Features](#features)
2. [Architecture](#architecture)
3. [User Flow](#user-flow)
4. [Implementation Details](#implementation-details)
5. [File Structure](#file-structure)
6. [Configuration](#configuration)
7. [Usage Guide](#usage-guide)
8. [Testing](#testing)
9. [Backend Integration](#backend-integration)

---

## Features

### Core Functionality

- **Multi-Format Support**: Images (JPG, PNG, GIF), videos (MP4, MOV), and documents (PDF, DOCX, etc.)
- **File Size Validation**:
  - Images: 5MB maximum
  - Videos: 50MB maximum
  - Files: 50MB maximum
- **Batch Selection**: Up to 10 images at once
- **Caption Support**: Optional text for single attachments
- **Upload Progress**: Real-time progress indicators
- **Cancel Uploads**: Ability to cancel in-progress uploads
- **Media Caching**: LRU cache for videos/files (100MB maximum)
- **Full-Screen Viewer**: Zoom/pan for images, playback for videos
- **Responsive UI**: Works across all device sizes using `flutter_screenutil`

### User Experience

- WhatsApp-style attachment menu
- Preview screen with carousel for multiple images
- Thumbnail generation for videos
- Download progress indicators
- Tap to view full-screen media
- Cached media loads instantly

---

## Architecture

### Clean Architecture Implementation

The feature follows clean architecture principles with clear separation of concerns:

```
┌─────────────────────────────────────────────────┐
│           Presentation Layer                     │
│  - Screens (Preview, Viewer)                     │
│  - Widgets (Menu, Message Attachment)            │
│  - State Management (HomeCubit)                  │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│           Domain Layer                           │
│  - Entities (AttachmentItem)                     │
│  - Use Cases (Upload, Pick)                      │
│  - Repository Interface                          │
│  - Validators                                    │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│           Data Layer                             │
│  - Repository Implementation                     │
│  - Data Sources (Storage, File Picker)           │
│  - Cache Manager                                 │
└─────────────────────────────────────────────────┘
```

### Dependency Injection

All dependencies are registered in `lib/chat/chat_injection.dart`:

- **Data Sources**: `StorageDataSource`, `FilePickerDataSource`, `MediaCacheManager`
- **Repository**: `ChatRepository`
- **Use Cases**: `UseCaseUploadAttachment`, `UseCasePickImages`, `UseCasePickVideo`, `UseCasePickFile`

Dependencies are injected into `HomeCubit` via constructor injection, following the project's DI pattern.

---

## User Flow

### 1. Sending an Attachment

```mermaid
graph TD
    A[User taps paperclip button] --> B[AttachmentMenuBottomSheet appears]
    B --> C{User selects type}
    C -->|Photo| D[Image picker opens]
    C -->|Video| E[Video picker opens]
    C -->|File| F[File picker opens]
    D --> G[AttachmentPreviewScreen]
    E --> G
    F --> G
    G --> H{Single or multiple?}
    H -->|Single| I[User can add caption]
    H -->|Multiple| J[User views carousel]
    I --> K[User taps Send]
    J --> K
    K --> L[Upload starts with progress]
    L --> M[Message appears in chat]
```

### 2. Viewing an Attachment

```mermaid
graph TD
    A[User sees attachment in message] --> B{Attachment type?}
    B -->|Image| C[CachedNetworkImage loads]
    B -->|Video| D[Thumbnail loads]
    B -->|File| E[File icon + name shown]
    C --> F[User taps to view]
    D --> F
    E --> F
    F --> G[FullScreenMediaViewer opens]
    G -->|Image| H[Photo zoom/pan]
    G -->|Video| I[Video playback]
    G -->|File| J[Open in external app]
```

---

## Implementation Details

### 1. Data Layer

#### Storage Data Source
**File**: `lib/chat/data/datasources/storage_data_source_impl.dart`

Handles Firebase Storage operations:

```dart
class StorageDataSourceImpl implements StorageDataSource {
  final FirebaseStorage _storage;
  final Map<String, UploadTask> _activeUploads = {};

  Future<String> uploadFile({
    required String localPath,
    required String remotePath,
    required void Function(double progress) onProgress,
  }) async {
    // Upload with progress tracking
    // Returns download URL
  }
  
  Future<void> cancelUpload(String taskId) async {
    // Cancel in-progress upload
  }
}
```

**Key Features**:
- Progress callbacks for UI updates
- Task tracking for cancellation
- Automatic metadata setting
- Error handling with custom exceptions

#### File Picker Data Source
**File**: `lib/chat/data/datasources/file_picker_data_source_impl.dart`

Handles native file selection:

```dart
class FilePickerDataSourceImpl implements FilePickerDataSource {
  Future<List<String>> pickImages({int maxSelection = 10}) async {
    // Uses image_picker for multi-select
  }
  
  Future<String?> pickVideo() async {
    // Uses image_picker for single video
  }
  
  Future<String?> pickFile() async {
    // Uses file_picker for any file type
  }
}
```

**Permissions Required**:
- Android: `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_EXTERNAL_STORAGE`
- iOS: Photo Library, Camera, Microphone usage descriptions

#### Media Cache Manager
**File**: `lib/chat/data/datasources/media_cache_manager.dart`

LRU cache for videos and files:

```dart
class MediaCacheManager {
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB

  Future<File?> getCachedFile(String id, String filename) async {
    // Check if file exists in cache
  }
  
  Future<void> saveToCache(String id, String filename, File file) async {
    // Save and clean old files if needed
  }
  
  Future<void> cleanCache() async {
    // Remove oldest files to stay under limit
  }
}
```

**Cache Strategy**:
- LRU (Least Recently Used) eviction
- 100MB maximum size
- Automatic cleanup when limit exceeded
- Files stored in app's cache directory

### 2. Domain Layer

#### Attachment Item Entity
**File**: `lib/chat/domain/entities/attachment_item.dart`

Represents an in-progress attachment:

```dart
class AttachmentItem extends Equatable {
  final String id;
  final String localPath;
  final AttachmentType type; // image, video, file
  final String fileName;
  final int fileSize;
  final bool isUploading;
  final double uploadProgress; // 0.0 to 1.0
  final String? uploadedUrl;
  final String? errorMessage;
  final String? caption;
}
```

#### Chat Message Entity Extension
**File**: `lib/home/domain/entities/chat_message.dart`

Extended to support attachments:

```dart
class ChatMessage {
  // Existing fields...
  final String type; // "text", "image", "video", "file"
  final String? attachmentUrl;
  final String? attachmentFileName;
  final int? attachmentFileSize;
  final String? thumbnailUrl;
}
```

#### Attachment Validator
**File**: `lib/chat/domain/validators/attachment_validator.dart`

Validates file size and type:

```dart
class AttachmentValidator {
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxVideoSize = 50 * 1024 * 1024; // 50MB
  static const int maxFileSize = 50 * 1024 * 1024; // 50MB
  static const int maxImageCount = 10;

  static Future<String?> validateAttachment(
    String path,
    AttachmentType type,
  ) async {
    // Returns error message or null if valid
  }
  
  static AttachmentType detectAttachmentType(String path) {
    // Uses mime package to detect file type
  }
}
```

### 3. State Management

#### Home State Extension
**File**: `lib/home/presentation/state/cubit/home_state.dart`

Added attachment tracking:

```dart
@freezed
abstract class HomeState with _$HomeState {
  factory HomeState({
    // Existing fields...
    @Default(<AttachmentItem>[]) List<AttachmentItem> attachmentsBeingUploaded,
    @Default(false) bool pickingAttachment,
  }) = _HomeState;
}
```

#### Home Cubit Methods
**File**: `lib/home/presentation/state/cubit/home_cubit.dart`

New attachment methods:

```dart
class HomeCubit extends Cubit<HomeState> {
  // Pick files
  Future<List<AttachmentItem>?> pickImages() async { }
  Future<AttachmentItem?> pickVideo() async { }
  Future<AttachmentItem?> pickFile() async { }
  
  // Upload and send
  Future<void> sendAttachment(AttachmentItem attachment) async {
    // 1. Add to attachmentsBeingUploaded
    // 2. Upload file with progress tracking
    // 3. Send message via API
    // 4. Remove from attachmentsBeingUploaded
  }
  
  // Cancel upload
  void cancelAttachmentUpload(String attachmentId) { }
}
```

### 4. Presentation Layer

#### Attachment Menu Bottom Sheet
**File**: `lib/chat/presentation/widgets/attachment_menu_bottom_sheet.dart`

Displays Photo/Video/File options:

```dart
AttachmentMenuBottomSheet.show(
  context,
  onAttachmentsSelected: (List<AttachmentItem> attachments) {
    // Navigate to preview screen
  },
);
```

**Features**:
- Material Design bottom sheet
- Three options with icons and colors
- Calls appropriate picker based on selection
- Validates files before returning

#### Attachment Preview Screen
**File**: `lib/chat/presentation/screens/attachment_preview_screen.dart`

WhatsApp-style preview with enhanced UI:

```dart
AttachmentPreviewScreen(
  attachments: [AttachmentItem(...)],
);
```

**Features for Single Attachment**:
- Full-screen preview
- Caption input with send button **in same row** (improved UX)
- Send button is a green circular icon to the right of caption field
- File info display (name, size)
- Close button in app bar

**Features for Multiple Images**:
- Full-screen PageView carousel
- **Send button at top right** in app bar (always visible)
- **Thumbnail carousel** at bottom:
  - 48x48px thumbnails in horizontal scroll
  - **Clickable thumbnails** - tap to jump to that image
  - Selected thumbnail has green border (3px)
  - Unselected thumbnails have light border (2px)
  - Smooth animation when switching images
- Page indicator showing "X/Y" in app bar
- File info display for current image
- Close button in app bar

#### Message Attachment Widget
**File**: `lib/chat/presentation/widgets/message_attachment_widget.dart`

Displays attachments in chat messages:

```dart
MessageAttachmentWidget(
  message: chatMessage,
  isClientMessage: true,
);
```

**Features**:
- Images: `CachedNetworkImage` with progress
- Videos: Thumbnail with play button
- Files: Icon + filename + size
- Tap to open full-screen viewer
- Caption below attachment

#### Full Screen Media Viewer
**File**: `lib/chat/presentation/screens/full_screen_media_viewer.dart`

Full-screen viewing:

```dart
FullScreenMediaViewer(
  message: chatMessage,
);
```

**Features**:
- Images: Zoom/pan using `photo_view`
- Videos: Playback controls using `video_player`
- Files: Open button using `url_launcher`
- Progress indicators
- Close button

---

## File Structure

```
lib/chat/
├── chat_injection.dart                          # Dependency injection setup
│
├── data/
│   ├── datasources/
│   │   ├── file_picker_data_source.dart         # File picker interface
│   │   ├── file_picker_data_source_impl.dart    # Native file picker impl
│   │   ├── media_cache_manager.dart             # LRU cache for media
│   │   ├── storage_data_source.dart             # Storage interface
│   │   └── storage_data_source_impl.dart        # Firebase Storage impl
│   └── repository/
│       └── chat_repository_impl.dart            # Repository implementation
│
├── domain/
│   ├── entities/
│   │   └── attachment_item.dart                 # Attachment entity
│   ├── repository/
│   │   └── chat_repository.dart                 # Repository interface
│   ├── usecases/
│   │   ├── pick_file.dart                       # Pick file use case
│   │   ├── pick_images.dart                     # Pick images use case
│   │   ├── pick_video.dart                      # Pick video use case
│   │   └── upload_attachment.dart               # Upload use case
│   └── validators/
│       └── attachment_validator.dart            # File validation
│
└── presentation/
    ├── screens/
    │   ├── attachment_preview_screen.dart       # Preview before sending
    │   ├── chat_screen.dart                     # Main chat screen
    │   └── full_screen_media_viewer.dart        # Full-screen viewer
    └── widgets/
        ├── attachment_menu_bottom_sheet.dart    # Attachment type selector
        ├── chat_message_widget.dart             # Chat message bubble
        ├── message_attachment_widget.dart       # Attachment display
        └── message_input.dart                   # Message input with button
```

---

## Configuration

### 1. Dependencies (pubspec.yaml)

```yaml
dependencies:
  firebase_storage: ^13.0.0
  image_picker: ^1.1.2
  file_picker: ^8.3.7
  cached_network_image: ^3.4.1
  path_provider: ^2.1.5
  path: ^1.9.0
  mime: ^2.0.0
  video_player: ^2.9.2
  photo_view: ^0.15.1
  url_launcher: ^6.3.1
  uuid: ^4.5.1
```

### 2. Android Configuration

**File**: `android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
<uses-permission android:name="android.permission.READ_MEDIA_VIDEO"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
                 android:maxSdkVersion="32"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

### 3. iOS Configuration

**File**: `ios/Runner/Info.plist`

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Accéder à vos photos pour les envoyer dans le chat</string>
<key>NSCameraUsageDescription</key>
<string>Prendre des photos pour les envoyer dans le chat</string>
<key>NSMicrophoneUsageDescription</key>
<string>Enregistrer des vidéos pour les envoyer dans le chat</string>
```

### 4. Firebase Storage Rules

**Path**: `/chats/{clientUid}/{messageId}/{filename}`

```javascript
match /chats/{clientUid}/{messageId}/{filename} {
  // Allow authenticated users to upload to their own chat path
  allow write: if request.auth != null && request.auth.uid == clientUid;
  
  // Allow authenticated users to read any chat attachments
  allow read: if request.auth != null;
  
  // Validate file size (50MB max)
  allow write: if request.resource.size < 50 * 1024 * 1024;
}
```

---

## Usage Guide

### For Developers

#### 1. Sending an Attachment Programmatically

```dart
// Get the cubit instance
final homeCubit = context.read<HomeCubit>();

// Pick images
final attachments = await homeCubit.pickImages();

if (attachments != null && attachments.isNotEmpty) {
  // Show preview screen
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => AttachmentPreviewScreen(
        attachments: attachments,
      ),
    ),
  );
}
```

#### 2. Displaying Attachments in Custom Widgets

```dart
// In your custom message widget
if (message.attachmentUrl != null) {
  MessageAttachmentWidget(
    message: message,
    isClientMessage: message.isSenderClient,
  )
}
```

#### 3. Handling Upload Progress

```dart
// Listen to state changes
BlocBuilder<HomeCubit, HomeState>(
  builder: (context, state) {
    return Column(
      children: state.attachmentsBeingUploaded.map((attachment) {
        return LinearProgressIndicator(
          value: attachment.uploadProgress,
        );
      }).toList(),
    );
  },
)
```

#### 4. Canceling Uploads

```dart
context.read<HomeCubit>().cancelAttachmentUpload(attachmentId);
```

### For End Users

#### Sending a Single Image

1. Open the chat screen
2. Tap the paperclip (📎) icon
3. Select "Photo"
4. Choose 1 image
5. Preview screen shows:
   - Full-screen image
   - Caption input field at bottom
   - Green send button (circle) to the right of caption field
6. Optionally add caption
7. Tap green send button (in same row as caption)
8. Image appears immediately in chat with upload progress
9. Progress animates from 0% to 100%
10. Message persists in chat history

#### Sending Multiple Images

1. Open the chat screen
2. Tap the paperclip (📎) icon
3. Select "Photo"
4. Choose 2-10 images
5. Preview screen shows:
   - Main image in center (swipeable)
   - Thumbnail carousel at bottom (48x48px each)
   - "Envoyer" button at top right
6. **Tap any thumbnail to jump to that image**
7. Swipe or tap thumbnails to browse
8. Tap "Envoyer" at top right
9. All images appear immediately in chat
10. Each shows independent upload progress
11. All persist as separate messages

#### Sending a Video

1. Tap paperclip icon
2. Select "Vidéo"
3. Choose a video (max 50MB)
4. Add optional caption
5. Tap "Envoyer"

#### Sending a File

1. Tap paperclip icon
2. Select "Fichier"
3. Choose any file (max 50MB)
4. Add optional caption
5. Tap "Envoyer"

#### Viewing Attachments

1. Tap any attachment in chat
2. Image: Zoom/pan with gestures
3. Video: Tap play button
4. File: Tap "Ouvrir le fichier" button

---

## Testing

### Unit Tests

Test the validators:

```dart
test('validates image size limit', () async {
  final result = await AttachmentValidator.validateAttachment(
    'path/to/large/image.jpg',
    AttachmentType.image,
  );
  
  expect(result, contains('5 MB'));
});
```

### Integration Tests

Test the upload flow:

```dart
testWidgets('uploads and displays attachment', (tester) async {
  await tester.pumpWidget(MyApp());
  
  // Tap paperclip button
  await tester.tap(find.byIcon(Icons.attach_file));
  await tester.pumpAndSettle();
  
  // Select photo option
  await tester.tap(find.text('Photo'));
  await tester.pumpAndSettle();
  
  // Mock image picker returns test image
  // Verify preview screen appears
  expect(find.byType(AttachmentPreviewScreen), findsOneWidget);
  
  // Tap send button
  await tester.tap(find.text('Envoyer'));
  await tester.pumpAndSettle();
  
  // Verify message appears in chat
  expect(find.byType(MessageAttachmentWidget), findsOneWidget);
});
```

### Manual Testing Checklist

**Image Upload**:
- [ ] Single image upload works
- [ ] Multiple images (up to 10) work
- [ ] Images over 5MB are rejected
- [ ] Caption is saved and displayed
- [ ] Progress indicator shows during upload
- [ ] Cancel upload works
- [ ] Image displays in chat with cached loading
- [ ] Tap to view full-screen works

**Video Upload**:
- [ ] Video upload works
- [ ] Videos over 50MB are rejected
- [ ] Caption is saved and displayed
- [ ] Progress indicator shows during upload
- [ ] Thumbnail displays in chat
- [ ] Tap to play video works
- [ ] Video caching works on second view

**File Upload**:
- [ ] File upload works
- [ ] Files over 50MB are rejected
- [ ] Filename displays correctly
- [ ] File icon shows
- [ ] Tap to open in external app works

**Edge Cases**:
- [ ] No permission granted - shows error
- [ ] Network error during upload - shows error
- [ ] User cancels picker - no error
- [ ] Rapid sequential uploads work
- [ ] Works on slow connections

---

## Backend Integration

### Firebase Functions Update

The backend `sendMessage` Firebase Function needs to be updated to handle attachment metadata. See detailed documentation in:

**`docs/backend/chat-attachments-api-changes.md`**

### Required Changes Summary

1. **API Payload**: Accept new fields (`type`, `attachmentUrl`, etc.)
2. **Firestore Document**: Store attachment metadata
3. **Validation**: Validate attachment fields
4. **Security**: Verify file ownership

### Example API Call

```dart
final response = await dio.post(
  '/sendMessage',
  data: {
    'clientUid': clientUid,
    'message': message.caption ?? '',
    'type': 'image', // or 'video', 'file'
    'attachmentUrl': downloadUrl,
    'attachmentFileName': 'photo.jpg',
    'attachmentFileSize': 1024000,
    'thumbnailUrl': thumbnailUrl, // for videos
  },
);
```

---

## Performance Considerations

### Image Caching

Images are cached automatically by `cached_network_image`:
- Disk cache: Unlimited until cleared
- Memory cache: 100 images maximum
- Auto cleanup when memory pressure

### Video/File Caching

Custom cache manager with LRU strategy:
- Max size: 100MB
- Automatic cleanup
- File access time tracking

### Upload Optimization

- Compress images before upload (TODO: future enhancement)
- Generate thumbnails for videos (TODO: backend)
- Parallel uploads for multiple files
- Resume capability (TODO: future enhancement)

### Memory Management

- Large files are streamed, not loaded fully into memory
- Video player releases resources when disposed
- Images use Flutter's memory cache eviction

---

## Troubleshooting

### Common Issues

#### 1. Permission Denied

**Error**: "Permission denied to access photos"

**Solution**: Check that permissions are declared in AndroidManifest.xml / Info.plist

```bash
# Test on device, not simulator
flutter run --release
```

#### 2. Upload Fails

**Error**: "Upload failed: Firebase Storage error"

**Solution**: 
- Check Firebase Storage rules
- Verify authentication token is valid
- Check network connection

#### 3. Image Not Displaying

**Error**: Image placeholder shown indefinitely

**Solution**:
- Verify download URL is correct
- Check Firebase Storage CORS configuration
- Clear cached network image: `await CachedNetworkImage.evictFromCache(url)`

#### 4. Video Won't Play

**Error**: Video player shows error

**Solution**:
- Verify video codec is supported (H.264 recommended)
- Check file is not corrupted
- Test with different video format

#### 5. Out of Memory

**Error**: App crashes with OOM error

**Solution**:
- Reduce image cache size in `cached_network_image`
- Lower video quality before upload
- Clear cache more aggressively

---

## Future Enhancements

### Planned Features

1. **Image Compression**: Compress images before upload to save bandwidth
2. **Video Thumbnails**: Generate thumbnails on upload
3. **Multiple File Types**: Support for audio, location, contacts
4. **Offline Queue**: Queue uploads when offline, send when online
5. **Resume Uploads**: Resume interrupted uploads
6. **Gallery View**: View all media in chat history
7. **Download Manager**: Batch download chat media
8. **Storage Analytics**: Track storage usage per chat

### Performance Improvements

1. **Progressive JPEG**: Show low-res preview while loading
2. **WebP Format**: Use WebP for smaller file sizes
3. **CDN Integration**: Serve media from CDN
4. **Lazy Loading**: Load messages as user scrolls

---

## Maintenance

### Regular Tasks

1. **Clear Old Cache**: Implement periodic cache cleanup
2. **Monitor Upload Failures**: Log and track upload errors
3. **Update Dependencies**: Keep packages up to date
4. **Test on New Devices**: Verify compatibility

### Monitoring

Add analytics tracking for:
- Upload success/failure rates
- Average upload time by file size
- Most common file types
- Cache hit rate
- Storage usage per user

---

## References

### External Documentation

- [Firebase Storage Documentation](https://firebase.google.com/docs/storage)
- [image_picker Package](https://pub.dev/packages/image_picker)
- [file_picker Package](https://pub.dev/packages/file_picker)
- [cached_network_image Package](https://pub.dev/packages/cached_network_image)
- [video_player Package](https://pub.dev/packages/video_player)

### Internal Documentation

- [Backend API Changes](../backend/chat-attachments-api-changes.md)
- [Flutter Architecture Rules](../rules/cursor-flutter-rules.md)
- [Project Rules](../rules/cursor-rules.md)

---

## Changelog

### Version 1.1.1 (Current)

**UI/UX Improvements:**
- ✅ **Single Attachment Preview**: Send button moved to same row as caption input for better ergonomics
- ✅ **Multiple Images Preview**: 
  - Send button stays at top right corner
  - Added thumbnail carousel (48x48px) at bottom
  - Thumbnails are clickable - tap to navigate to that image
  - Selected thumbnail highlighted with green border
  - Smooth scroll animation between images
- ✅ **Error Notifications**: Removed success snackbar, only show errors in red style
- ✅ **Real-time Upload**: Attachments appear immediately in chat with progress indicators
- ✅ **API Integration**: All attachments properly saved to Firestore via sendMessage API

### Version 1.1.0

- ✅ Initial implementation of chat attachments
- ✅ Image, video, and file support
- ✅ WhatsApp-style preview screen
- ✅ Upload progress tracking
- ✅ Media caching (LRU, 100MB)
- ✅ Full-screen viewer
- ✅ File size validation
- ✅ Clean architecture implementation

---

## Support

For questions or issues related to this feature:

1. Check this documentation first
2. Review the backend integration guide
3. Check existing issues in the project
4. Contact the development team

---

**Last Updated**: January 2025  
**Author**: Development Team  
**Version**: 1.1.0
