# ByToast & ByDialog

Multi-anchor toast notifications with tap/drag-to-expand morphing dialogs, opacity control, and standalone modal dialogs.

| Stacked Toasts | Drag-to-Expand & Dialog |
| :---: | :---: |
| ![ByToast Stacked](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_toast_stacked.gif) | ![ByToast Drag](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_toast_drag.gif) |

## Toast Presets & Corner Anchors

```dart
ByToast.showSuccess(
  context,
  message: 'Order #1042 processed successfully.',
);

ByToast.show(
  context,
  title: 'Build Finished',
  message: 'Artifacts uploaded to production server.',
  position: ByToastPosition.topRight,
  backgroundOpacity: 0.85,
  icon: Icons.cloud_done_rounded,
);
```

## Standalone Modal Dialog (`ByDialog`)

![ByDialog Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_dialog.gif)

```dart
final confirmed = await ByDialog.confirm(
  context,
  title: 'Void Transaction?',
  message: 'This will reverse ledger balance for transaction #1042.',
  confirmText: 'Void Now',
  cancelText: 'Keep',
  confirmColor: const Color(0xFFEF4444),
);
```
