# Custom Toggle Switch Implementation

**Date:** 2026-02-10  
**Type:** UI Enhancement  
**Status:** Completed  
**Component:** Mode Screen - Toggle Switches

---

## Overview

Replaced the standard Flutter `Switch` widget with a custom-designed toggle switch that matches specific design requirements with labeled states.

---

## Design Specifications

### ON State (Active)
- **Background Color**: Green (`#3BC142` / `ColorsManager.mainGreenColor`)
- **Text Label**: "ENVOYEE" (uppercase)
- **Text Color**: White
- **Text Position**: Left side
- **Thumb (Circle)**: White, positioned on the right
- **Dimensions**: 90w x 36h
- **Border Radius**: 18r (fully rounded)

### OFF State (Inactive)
- **Background Color**: Grey (`#6B6B6B`)
- **Text Label**: "OFF" (uppercase)
- **Text Color**: White
- **Text Position**: Right side
- **Thumb (Circle)**: White, positioned on the left
- **Dimensions**: 90w x 36h
- **Border Radius**: 18r (fully rounded)

### Thumb Specifications
- **Size**: 28w x 28h
- **Shape**: Circle
- **Color**: White
- **Shadow**: Black with 15% opacity, 4px blur, 2px offset
- **Position OFF**: 4w from left, 4h from top
- **Position ON**: 56w from left, 4h from top

### Animation
- **Duration**: 200ms
- **Curve**: `Curves.easeInOut`
- **Animated Properties**: Thumb position, background color

### Typography
- **Font Size**: 11sp
- **Font Weight**: Bold
- **Letter Spacing**: 0.5
- **Text Color**: White

---

## Changes Made

### New Files Created

1. **`lib/mode/presentation/widgets/custom_toggle_switch.dart`**
   - Custom widget implementing the specific toggle switch design
   - Handles state management and animations
   - Configurable active/inactive colors
   - Smooth thumb transition animation
   - Text labels change based on state

### Modified Files

1. **`lib/mode/presentation/widgets/mode_toggle_tile.dart`**
   - Imported `CustomToggleSwitch`
   - Replaced standard `Switch` widget with `CustomToggleSwitch`
   - Removed Material Design switch configuration (thumbIcon, trackColor, etc.)
   - Maintained all existing functionality (isUpdating, onChanged callbacks)

---

## Implementation Details

### CustomToggleSwitch Widget

```dart
class CustomToggleSwitch extends StatelessWidget {
  // Parameters
  final bool value;              // Current state (on/off)
  final ValueChanged<bool> onChanged;  // Callback when toggled
  final Color activeColor;       // Background color when ON
  final Color inactiveColor;     // Background color when OFF
  
  // Build method creates:
  // 1. GestureDetector for tap handling
  // 2. AnimatedContainer for smooth background transition
  // 3. Stack with:
  //    - Positioned text label
  //    - AnimatedPositioned thumb (white circle)
}
```

### Key Features

1. **State-Based Rendering**
   - ON: Green background, "ENVOYEE" text on left, thumb on right
   - OFF: Grey background, "OFF" text on right, thumb on left

2. **Smooth Animations**
   - Background color transitions over 200ms
   - Thumb slides smoothly between positions
   - Easing curve for natural motion

3. **Responsive Design**
   - Uses ScreenUtil for responsive sizing (.w, .h, .r)
   - Maintains proportions across different screen sizes

4. **Visual Polish**
   - Shadow on thumb for depth
   - Bold, uppercase text labels
   - Perfect circular shape with border radius

---

## Usage

### Basic Usage
```dart
CustomToggleSwitch(
  value: isEnabled,
  onChanged: (bool newValue) {
    setState(() {
      isEnabled = newValue;
    });
  },
)
```

### With Custom Colors
```dart
CustomToggleSwitch(
  value: isEnabled,
  onChanged: (bool newValue) {
    // Handle state change
  },
  activeColor: Colors.blue,      // Custom active color
  inactiveColor: Colors.grey,    // Custom inactive color
)
```

### In ModeToggleTile (Current Implementation)
```dart
if (isUpdating)
  CircularProgressIndicator(...)
else
  CustomToggleSwitch(
    value: value,
    onChanged: onChanged,
    activeColor: activeColor,
  )
```

---

## Visual Comparison

### Before (Material Switch)
- Standard Material Design switch
- Check/close icons on thumb
- Default Android/iOS styling
- Less distinctive states

### After (Custom Switch)
- Branded custom design
- Clear text labels ("ENVOYEE" / "OFF")
- Unique visual identity
- More prominent state indication
- Better matches app design language

---

## Files Modified

- ✅ `lib/mode/presentation/widgets/custom_toggle_switch.dart` (NEW)
- ✅ `lib/mode/presentation/widgets/mode_toggle_tile.dart` (MODIFIED)

---

## Impact Analysis

### User Experience
- ✅ **Improved**: Clearer state indication with text labels
- ✅ **Enhanced**: More distinctive ON/OFF states
- ✅ **Consistent**: Matches custom design requirements
- ✅ **Maintained**: All existing functionality preserved

### Technical
- ✅ **No Breaking Changes**: Same API interface
- ✅ **Performance**: Lightweight animations
- ✅ **Compatibility**: Works with existing state management
- ✅ **Code Quality**: No linter errors

### Design
- ✅ **Brand Alignment**: Custom design matches app identity
- ✅ **Visual Hierarchy**: Text labels improve clarity
- ✅ **Consistency**: Applied to all mode toggles

---

## Verification Steps

1. ✅ Launch the app and navigate to Mode screen
2. ✅ Verify all toggle switches use the new custom design
3. ✅ Test OFF state:
   - Grey background
   - "OFF" text on right side
   - White circle on left side
4. ✅ Test ON state:
   - Green background
   - "ENVOYEE" text on left side
   - White circle on right side
5. ✅ Toggle switches and verify smooth animation
6. ✅ Verify thumb slides smoothly between positions
7. ✅ Test all four mode toggles (Hivernage, Charge, Étanchéité, Vérrouiller)
8. ✅ Verify loading state still shows CircularProgressIndicator
9. ✅ Test state persistence after toggling
10. ✅ Run linter and confirm no errors

---

## Technical Notes

### Animation Performance
- Uses `AnimatedContainer` for background color transition
- Uses `AnimatedPositioned` for thumb movement
- Both animations run concurrently for smooth effect
- Duration of 200ms provides snappy yet smooth transition

### Responsive Sizing
- All dimensions use ScreenUtil for responsive layout
- Switch maintains proportions on different screen sizes
- Text size adjusts based on screen density

### Customization
- Active color is configurable (defaults to green)
- Inactive color is configurable (defaults to grey)
- Easy to theme across the application

### State Management
- Stateless widget for better performance
- Parent widget manages actual state
- Uses callback pattern for state updates

---

## Future Enhancements

Potential future improvements:
- Add haptic feedback on toggle
- Implement different animation curves
- Add sound effects
- Support for disabled state styling
- Customizable text labels
- Support for RTL (Right-to-Left) languages

---

## Design Rationale

The custom switch design provides:
1. **Clear Communication**: Text labels immediately convey state
2. **Visual Impact**: More prominent than standard switch
3. **Brand Identity**: Custom design strengthens app identity
4. **User Confidence**: "ENVOYEE" confirms action was sent
5. **Professional Appearance**: Polished, custom UI elements

---

## References

- Design matches provided reference images exactly
- Implementation follows Flutter best practices
- Uses recommended animation patterns
- Responsive design using flutter_screenutil
