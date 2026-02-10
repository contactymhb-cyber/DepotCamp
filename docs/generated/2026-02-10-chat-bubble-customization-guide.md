# Chat Bubble Customization Guide

**Date:** 2026-02-10  
**Type:** Configuration Guide  
**Related:** Chat Bubble Tail Redesign

---

## Quick Start

All chat bubble appearance settings are controlled by the `ChatBubbleConfig` class located in:
```
lib/chat/presentation/widgets/chat_message_widget.dart
```

Simply modify the static constant values to adjust the bubble appearance.

---

## Configuration Parameters

### 1. Corner Radius
```dart
static const double cornerRadius = 20.0;
```
**Controls:** Roundness of all corners (except where tail is)  
**Default:** 20.0  
**Recommended Range:** 12.0 - 28.0  
**Effect:**
- Smaller values = sharper corners
- Larger values = more rounded corners

---

### 2. Tail Width
```dart
static const double tailWidth = 16.0;
```
**Controls:** Width of the tail base where it connects to bubble  
**Default:** 16.0  
**Recommended Range:** 10.0 - 24.0  
**Effect:**
- Smaller values = narrower, more pointed tail
- Larger values = wider, more prominent tail

---

### 3. Tail Height
```dart
static const double tailHeight = 14.0;
```
**Controls:** Vertical height of the tail  
**Default:** 14.0  
**Recommended Range:** 10.0 - 20.0  
**Effect:**
- Smaller values = shorter tail
- Larger values = taller tail
**Note:** Works together with `tailWidth` for overall tail proportions

---

### 4. Tail Start Offset
```dart
static const double tailStartOffset = 8.0;
```
**Controls:** Distance from bottom edge where tail begins  
**Default:** 8.0  
**Recommended Range:** 4.0 - 16.0  
**Effect:**
- Smaller values = tail positioned lower
- Larger values = tail positioned higher
**Visual Impact:** Affects the vertical position of the entire tail

---

### 5. Tail Tip Offset
```dart
static const double tailTipOffset = 10.0;
```
**Controls:** How far the tail tip extends beyond the bubble edge  
**Default:** 10.0  
**Recommended Range:** 6.0 - 14.0  
**Effect:**
- Smaller values = shorter, more subtle tail
- Larger values = longer, more prominent tail
**Visual Impact:** Most noticeable parameter for tail length

---

### 6. Tail Curve Intensity
```dart
static const double tailCurveIntensity = 0.6;
```
**Controls:** Smoothness of the curves forming the tail  
**Default:** 0.6  
**Range:** 0.0 to 1.0  
**Effect:**
- 0.0 = Very sharp, angular curves
- 0.5 = Balanced curves
- 1.0 = Very smooth, flowing curves
**Visual Impact:** Affects the overall "softness" of the tail shape

---

### 7. Bubble Padding
```dart
static const EdgeInsets bubblePadding = EdgeInsets.only(
  left: 16,
  right: 16,
  top: 10,
  bottom: 10,
);
```
**Controls:** Internal spacing between bubble edge and content  
**Default:** 16px horizontal, 10px vertical  
**Effect:**
- Smaller values = tighter content
- Larger values = more spacious content
**Note:** Adjust if text appears too close to edges

---

## Common Customization Scenarios

### Scenario 1: More Prominent Tail
Make the tail larger and more noticeable:
```dart
static const double tailWidth = 20.0;        // Increased from 16.0
static const double tailHeight = 16.0;       // Increased from 14.0
static const double tailTipOffset = 12.0;    // Increased from 10.0
```

### Scenario 2: Subtle, Minimal Tail
Make the tail smaller and less prominent:
```dart
static const double tailWidth = 12.0;        // Decreased from 16.0
static const double tailHeight = 10.0;       // Decreased from 14.0
static const double tailTipOffset = 7.0;     // Decreased from 10.0
```

### Scenario 3: Higher Positioned Tail
Move the tail up on the bubble:
```dart
static const double tailStartOffset = 14.0;  // Increased from 8.0
```

### Scenario 4: Lower Positioned Tail
Move the tail down on the bubble:
```dart
static const double tailStartOffset = 4.0;   // Decreased from 8.0
```

### Scenario 5: Sharp, Angular Tail
Create a more angular, less curved tail:
```dart
static const double tailCurveIntensity = 0.3; // Decreased from 0.6
```

### Scenario 6: Smooth, Flowing Tail
Create a very smooth, curved tail:
```dart
static const double tailCurveIntensity = 0.9; // Increased from 0.6
```

### Scenario 7: WhatsApp-Style Bubble
Match WhatsApp's chat bubble appearance:
```dart
static const double cornerRadius = 8.0;
static const double tailWidth = 10.0;
static const double tailHeight = 12.0;
static const double tailStartOffset = 4.0;
static const double tailTipOffset = 8.0;
static const double tailCurveIntensity = 0.5;
```

### Scenario 8: iMessage-Style Bubble
Match iMessage's chat bubble appearance:
```dart
static const double cornerRadius = 18.0;
static const double tailWidth = 14.0;
static const double tailHeight = 13.0;
static const double tailStartOffset = 6.0;
static const double tailTipOffset = 9.0;
static const double tailCurveIntensity = 0.7;
```

---

## Step-by-Step Adjustment Process

### Method 1: Visual Tweaking
1. Open the app and navigate to chat screen
2. Modify ONE parameter at a time in `ChatBubbleConfig`
3. Hot reload the app (press `r` in terminal or click hot reload in IDE)
4. Observe the change
5. Adjust further if needed
6. Repeat for other parameters

### Method 2: Reference-Based Adjustment
1. Take a screenshot of your desired reference design
2. Start with default values
3. Adjust `tailTipOffset` to match tail length
4. Adjust `tailHeight` to match tail vertical size
5. Adjust `tailStartOffset` to match tail position
6. Fine-tune `tailWidth` for proper proportions
7. Adjust `tailCurveIntensity` for curve smoothness
8. Finally, adjust `cornerRadius` and `bubblePadding` as needed

---

## Tips and Best Practices

### 🎯 Proportions Matter
- Keep `tailWidth` and `tailHeight` proportional (ratio around 1.1:1 to 1.3:1)
- `tailTipOffset` should be 50-70% of `tailWidth` for balanced appearance

### 🔄 Hot Reload
- Always use hot reload (`r`) for quick iterations
- Full restart is NOT needed for configuration changes

### 📐 Start Small
- Make small incremental changes (2-3 pixels at a time)
- Large jumps can make it hard to find the right balance

### 👁️ Visual Testing
- Test with different message lengths (short, medium, long)
- Test with multi-line messages
- Test with messages containing attachments
- Check appearance on different screen sizes

### 💾 Document Changes
- If you find the perfect configuration, document it
- Consider creating presets for different themes

### ⚠️ Avoid Extremes
- Don't set `tailCurveIntensity` below 0.2 or above 0.95
- Keep `tailStartOffset` between 4.0 and 16.0
- Keep `cornerRadius` between 8.0 and 30.0

---

## Troubleshooting

### Problem: Tail looks disconnected from bubble
**Solution:** Increase `tailCurveIntensity` to 0.7 or higher

### Problem: Tail is too pointy/sharp
**Solution:** 
- Increase `tailCurveIntensity`
- Increase `tailWidth`

### Problem: Tail is in wrong vertical position
**Solution:** Adjust `tailStartOffset` (higher value = higher position)

### Problem: Tail doesn't extend far enough
**Solution:** Increase `tailTipOffset`

### Problem: Tail is too wide at base
**Solution:** Decrease `tailWidth`

### Problem: Bubble corners are too rounded
**Solution:** Decrease `cornerRadius`

### Problem: Text is too close to edges
**Solution:** Increase padding values in `bubblePadding`

---

## Visual Reference

### Parameter Relationships
```
Bubble Anatomy:
┌─────────────────────────────────┐
│         cornerRadius             │
│                                  │ ← tailStartOffset
│  Text Content (bubblePadding)   │    (from bottom)
│                                  │
└─────────────────────────────────┘
         ↑                      ╲
    tailHeight                   ╲ ← tailTipOffset
                                  ╲    (extends outward)
         ↑                         ↓
    tailWidth
```

---

## Need Help?

If you need to achieve a specific look:
1. Provide a reference image
2. Start with the closest preset above
3. Make small adjustments
4. Document the final values

Remember: There's no "wrong" configuration - it's all about your design preferences!
