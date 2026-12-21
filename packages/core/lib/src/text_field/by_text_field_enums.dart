/// Enums for [ByTextField] styling, sizing, label positioning, states, and kinetic effects.
library;

/// Visual variant presets for [ByTextField].
enum ByTextFieldVariant {
  /// Solid filled background with subtle depth.
  filled,

  /// Transparent background with crisp perimeter border stroke.
  outline,

  /// Frosted glassmorphism surface with backdrop blur.
  glass,

  /// Borderless minimal input with subtle hover/focus border.
  ghost,
}

/// Sizing presets for standardized [ByTextField] dimensions and typography.
enum ByTextFieldSize {
  /// Compact height (~38px) for dense forms or toolbars.
  small,

  /// Standard height (~48px) for forms and authentication screens.
  medium,

  /// Prominent height (~56px) for hero inputs and primary search bars.
  large,
}

/// Label presentation modes for [ByTextField].
enum ByTextFieldLabelMode {
  /// Label sits inside when empty and floats above/top-edge on focus or non-empty.
  floating,

  /// Static label rendered above the input container.
  outside,

  /// No label rendered; relies on [ByTextField.hintText].
  none,
}

/// Lifecycle and validation state of [ByTextField].
enum ByTextFieldState {
  /// Resting state without focus or active validation.
  idle,

  /// Input has focus with no active typing debounce.
  focused,

  /// User is actively typing / waiting for debounce to elapse (slow continuous pulse).
  typing,

  /// Asynchronous validation is currently running.
  validating,

  /// Validation succeeded (green border + optional scale pop & green pulse).
  valid,

  /// Validation failed (red border + optional shake/tilt + suffix error tooltip).
  error,

  /// Input is disabled and non-interactive.
  disabled,
}

/// Kinetic motion effects triggered on focus, error, or valid transitions.
enum ByTextFieldMotionEffect {
  /// No physical container motion.
  none,

  /// Scales up slightly and springs back to original size.
  scalePop,

  /// Horizontal damped shake oscillation.
  shake,

  /// Horizontal damped shake combined with subtle left-right Z-axis rotation.
  shakeAndTilt,

  /// Gentle vertical dip-and-return confirmation nod.
  nod,

  /// Elastic horizontal stretch paired with subtle vertical squash, snapping back.
  squashPop,
}

/// Functional input type presets for [ByTextField].
enum ByTextFieldType {
  /// Standard single-line text input.
  text,

  /// Masked password input (`*`) with automatic suffix visibility toggle.
  password,

  /// Search input with leading search icon, trailing clear button, and search action.
  search,

  /// Digits-only numeric input (`0-9`).
  number,

  /// Signed decimal numeric input.
  decimal,

  /// Email address input with email keyboard.
  email,

  /// Phone number input with phone keyboard.
  phone,

  /// URL input with URL keyboard.
  url,

  /// Multi-line text area input.
  multiline,
}

/// Kinetic animation played on the text snapshot when cleared via the clear button.
enum ByTextFieldClearEffect {
  /// Instant clear without overlay animation.
  none,

  /// Smooth fade-out with slight upward drift.
  fade,

  /// Tilts and drops characters sequentially with gravity acceleration.
  tiltDrop,

  /// Micro-shakes while scattering characters outward with rotation and fade.
  scatter,
}
