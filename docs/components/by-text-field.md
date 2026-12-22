# ByTextField

Kinetic, validation-aware text input with debounced validation/search, dynamic border pulses, suffix error `ByTooltip` integration, and kinetic clear-text animations.

![ByTextField Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_text_field.gif)

## Validation Input

```dart
ByTextField(
  type: ByTextFieldType.email,
  variant: ByTextFieldVariant.outline,
  label: 'Work Email',
  hintText: 'name@company.com',
  clearEffect: ByTextFieldClearEffect.tiltDrop,
  enableClearButton: true,
  focusEffect: ByTextFieldMotionEffect.scalePop,
  errorEffect: ByTextFieldMotionEffect.shakeAndTilt,
  validator: (value) {
    if (value.isEmpty || !value.contains('@')) {
      return 'Enter a valid email address';
    }
    return null;
  },
);
```

## Debounced Search (`ByTextField.search`)

Automatically shows a search prefix icon, clear (`×`) button, and runs a slow periodic perimeter pulse while `onSearch` returns a pending `Future` (or when `isLoading: true`):

```dart
ByTextField.search(
  hintText: 'Search components...',
  variant: ByTextFieldVariant.glass,
  clearEffect: ByTextFieldClearEffect.scatter,
  debounceDuration: const Duration(milliseconds: 500),
  onSearch: (query) async {
    await Future.delayed(const Duration(seconds: 2));
  },
);
```

## Key Features

- **Types (`ByTextFieldType`)**: `text`, `password` (`*` masking & obscure toggle), `search`, `number`, `decimal`, `email`, `phone`, `url`, `multiline`.
- **Variants (`ByTextFieldVariant`)**: `filled`, `outline`, `glass`, `ghost`.
- **Clear Effects (`ByTextFieldClearEffect`)**: `none`, `fade`, `tiltDrop`, `scatter`.
- **Motion Effects (`ByTextFieldMotionEffect`)**: `none`, `scalePop`, `shake`, `shakeAndTilt`, `nod`, `squashPop`.
