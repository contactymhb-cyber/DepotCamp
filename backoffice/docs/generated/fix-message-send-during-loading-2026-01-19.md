# Fix: Prevent Message Sending During Loading

**Date:** January 19, 2026  
**Issue:** Errors when clicking send button during loading or rapid clicks  
**Status:** ✅ Fixed

## Problem Description

When users clicked the send button:
- During an ongoing message send operation (rapid clicks)
- Before client data finished loading
- When no client was selected

The app would throw errors because the code attempted to send messages in invalid states, causing:
- Stream errors
- Null reference exceptions
- Duplicate message sends
- UI inconsistencies

## Root Causes

### 1. No UI Disabling During Send Operation

The send button and attachment button remained enabled even when `sendingChatMessage` was `true`, allowing users to:
- Click send multiple times rapidly
- Start new operations before previous ones completed
- Trigger race conditions

### 2. No Protection Against Concurrent Sends

The `sendChatMessage` method didn't check if a message was already being sent, allowing:
- Multiple simultaneous API calls
- State corruption
- Unpredictable behavior

### 3. Missing Client Selection Check in UI

The UI didn't disable controls when no client was selected (`selectedClient == null`), allowing attempts to send messages without a valid recipient.

## Solutions

### 1. Disable UI Controls During Operations (`lib/ui/widgets/message_input.dart`)

Added proper state-based disabling for both the send button and attachment button.

#### Send Button

**Before:**
```dart
GestureDetector(
  onTap: () {
    if (_formKey.currentState!.validate()) {
      if (_controller.text.isNotEmpty) {
        widget.onSendMessage(_controller.text);
        _controller.clear();
      }
    }
  },
  child: Container(
    decoration: BoxDecoration(
      color: Colors.blueAccent, // Always blue
      shape: BoxShape.circle,
    ),
    // ...
  ),
)
```

**After:**
```dart
GestureDetector(
  onTap: state.sendingChatMessage || state.selectedClient == null
      ? null // Disable when sending or no client selected
      : () {
          if (_formKey.currentState!.validate()) {
            if (_controller.text.isNotEmpty) {
              widget.onSendMessage(_controller.text);
              _controller.clear();
            }
          }
        },
  child: Container(
    decoration: BoxDecoration(
      color: state.sendingChatMessage || state.selectedClient == null
          ? Colors.grey // Grey when disabled
          : Colors.blueAccent,
      shape: BoxShape.circle,
    ),
    // ...
  ),
)
```

#### Attachment Button

**Before:**
```dart
IconButton(
  icon: const Icon(Icons.attach_file),
  onPressed: () async {
    await context.read<ClientCubit>().pickAndShowAttachmentPreview(context);
  },
  tooltip: 'Joindre un fichier',
)
```

**After:**
```dart
IconButton(
  icon: const Icon(Icons.attach_file),
  onPressed: state.sendingChatMessage || state.selectedClient == null
      ? null // Disable when sending or no client selected
      : () async {
          await context.read<ClientCubit>().pickAndShowAttachmentPreview(context);
        },
  tooltip: 'Joindre un fichier',
)
```

### 2. Add Concurrent Send Protection (`lib/state/client/client_cubit.dart`)

Enhanced the `sendChatMessage` method with:
- Check for `state.sendingChatMessage` to prevent concurrent sends
- Try-catch block for error resilience
- Debug logging for troubleshooting

**Before:**
```dart
Future<void> sendChatMessage({
  required String message,
  required Environment environment,
}) async {
  if (state.selectedClient == null || message.isEmpty) {
    return;
  }
  emit(state.copyWith(sendingChatMessage: true));
  final result = await _clientRepository.sendMessage(
    environment: environment,
    isSenderClient: false,
    clientUid: state.selectedClient!.id,
    message: message,
  );
  result.fold(
    (String failure) => emit(state.copyWith(sendingChatMessage: false)),
    (_) => emit(state.copyWith(sendingChatMessage: false)),
  );
}
```

**After:**
```dart
Future<void> sendChatMessage({
  required String message,
  required Environment environment,
}) async {
  // Prevent concurrent sends or sending without a selected client
  if (state.selectedClient == null || message.isEmpty || state.sendingChatMessage) {
    return;
  }
  emit(state.copyWith(sendingChatMessage: true));
  try {
    final result = await _clientRepository.sendMessage(
      environment: environment,
      isSenderClient: false,
      clientUid: state.selectedClient!.id,
      message: message,
    );
    result.fold(
      (String failure) => emit(state.copyWith(sendingChatMessage: false)),
      (_) => emit(state.copyWith(sendingChatMessage: false)),
    );
  } catch (e) {
    debugPrint('Error sending chat message: $e');
    emit(state.copyWith(sendingChatMessage: false));
  }
}
```

### 3. Apply Same Protection to Attachments

Applied the same `state.sendingChatMessage` check to the `sendAttachments` method to prevent attachment uploads during message sends.

**Before:**
```dart
if (state.selectedClient == null) {
  return;
}
```

**After:**
```dart
if (state.selectedClient == null || state.sendingChatMessage) {
  return;
}
```

## User Experience Improvements

### Visual Feedback

1. **Disabled State**: Send button turns grey when disabled
2. **Loading Indicator**: Circular progress indicator replaces send icon during operation
3. **Button State**: Both send and attachment buttons disabled during operations
4. **Prevent Rapid Clicks**: No response to clicks when operation is in progress

### Error Prevention

1. ✅ **No concurrent sends**: Only one message can be sent at a time
2. ✅ **No null reference errors**: Cannot send without a selected client
3. ✅ **Graceful error handling**: Exceptions are caught and logged
4. ✅ **State consistency**: `sendingChatMessage` always properly reset

## Testing Checklist

To verify the fix works:

1. ✅ Select a client and send a message - should work normally
2. ✅ Rapidly click send button multiple times - should only send once
3. ✅ Try to send while message is being sent - button should be disabled and grey
4. ✅ Try to attach file while sending message - button should be disabled
5. ✅ Deselect client (if possible) - send button should be disabled
6. ✅ Check console - no more stream errors during send operations
7. ✅ Verify loading spinner appears while sending

## Files Modified

1. **`lib/ui/widgets/message_input.dart`**
   - Lines 46-51: Disabled attachment button based on state
   - Lines 78-111: Disabled send button based on state, added visual feedback

2. **`lib/state/client/client_cubit.dart`**
   - Lines 468-492: Added concurrent send protection and error handling
   - Lines 623-632: Added state check to prevent attachments during sends

## Technical Details

### State Management

The fix leverages the existing `sendingChatMessage` boolean flag in `ClientState` which:
- Is set to `true` when a send operation starts
- Is set to `false` when the operation completes (success or failure)
- Is used by the UI to show loading indicators

By checking this flag before allowing new operations, we ensure:
- Only one operation at a time
- Clean state transitions
- Proper UI feedback

### Race Condition Prevention

The check `if (state.sendingChatMessage)` at the start of `sendChatMessage` acts as a mutex-like guard, preventing:
- Re-entrant calls
- Overlapping API requests
- State corruption from concurrent modifications

## Related Fixes

- Chat initialization fix (same session)
- RxDart stream error fixes (same session)
- All part of improving chat reliability and error handling
