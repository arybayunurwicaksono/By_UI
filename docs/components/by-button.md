# ByButton

Tactile button with automatic async loading state, dynamic perimeter laser pulses, state transition pulses, and variants (`filled`, `tonal`, `outline`, `ghost`).

![ByButton Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_button.gif)

## Dynamic Loading Pulse

```dart
ByButton(
  variant: ByButtonVariant.outline,
  borderWidth: 1.5,
  loadingBorderWidth: 2.0,
  loadingPulseColors: const [
    Color(0xFF38BDF8),
    Color(0xFF818CF8),
    Color(0xFFC084FC),
  ],
  prefix: const Icon(Icons.bolt_rounded, size: 18),
  onPressed: () async {
    await Future.delayed(const Duration(seconds: 2));
  },
  child: const Text('Dynamic Pulse Button'),
);
```

## State Transition Pulse

```dart
ByButton(
  isEnabled: isTermsAccepted,
  enableStateTransitionPulse: true,
  enableTransitionPulseColors: const [Color(0xFF10B981), Color(0xFF06B6D4)],
  onPressed: () => submitForm(),
  child: const Text('Accept & Continue'),
);
```
