<p align="center">
  <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/logo_by_ui.jpg" width="400" alt="ByUI Logo" />
</p>

# ByUI — Modern Flutter UI Component Library

A modern, highly customizable Flutter UI component library featuring dynamic border buttons, sequential scroll-driven animations, dynamic motion cards, fluid spatial animations, interactive toasts with desktop/web multi-corner anchors, gesture-driven morphing dialogs, and standalone modal systems.

[![pub package](https://img.shields.io/pub/v/by_ui.svg)](https://pub.dev/packages/by_ui)
[![Live Demo](https://img.shields.io/badge/Live_Demo-Vercel-black?logo=vercel)](https://by-ui-showcase.vercel.app/)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](https://github.com/arybayunurwicaksono/By_UI/pulls)

---

## 🎬 Preview

### Interactive Controls & Scroll Motion
| Dynamic Border (`ByButton`) | Scroll Reveal (`BySequence`) | Floating AppBar (`ByAppBar`) |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_button.gif" width="210" alt="ByButton Dynamic Perimeter Pulse & State Transition" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_sequence.gif" width="210" alt="BySequence Scroll Reveal and Scrubbing" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_appbar.gif" width="210" alt="ByAppBar Dynamic Floating & Sensor Parallax" /> |

### Cards, Notifications & Dialogs
| Dynamic Motion Card | Stacked Cards | Drag / Tap to Dialog | Standalone Modal Dialog |
| :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_card.gif" width="210" alt="ByCard Dynamic Motion" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_toast_stacked.gif" width="210" alt="ByToast Stacked Cards" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_toast_drag.gif" width="210" alt="ByToast Drag to Expand into Dialog" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_dialog.gif" width="210" alt="ByDialog Standalone Alert and Confirm" /> |

### Navigation & Layout
| Segmented Tabs (`ByTabBar`) | Floating Dock (`ByBottomNav`) | Vertical Sidebar (`BySidebar`) |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_tab_bar.gif" width="210" alt="ByTabBar Fluid Sliding and Liquid Morphing" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_bottom_nav.gif" width="210" alt="ByBottomNav Floating Dock and Dynamic Border Pulse" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_sidebar.gif" width="210" alt="BySidebar Responsive Vertical Sidebar" /> |

### Skeletons, Tooltips & Node Graphs
| Auto Skeleton (`ByAutoShimmer`) | Contextual Tooltip (`ByTooltip`) | Node Graph (`ByNodeGraph`) |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_auto_shimmer.gif" width="210" alt="ByAutoShimmer Automated Skeleton Layout" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_tooltip.gif" width="210" alt="ByTooltip Contextual Hover and Tap Popover" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_node_graph.png" width="210" alt="ByNodeGraph Interactive Expandable Node Graph" /> |

### Inputs, Date Pickers & Loading Bars
| Kinetic Input (`ByTextField`) | Date Picker (`Wheel & Calendar`) | Date Picker (`1-by-1 Step`) | AppBar Loading (`ByAppBar`) |
| :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_text_field.gif" width="210" alt="ByTextField Kinetic Motion, Debounce & Search" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_date_picker_wheel_calendar.gif" width="210" alt="ByDatePicker Wheel and Scrollable Calendar" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_date_picker_step_by_step.gif" width="210" alt="ByDatePicker Step-by-Step Selection" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_appbar_loading.gif" width="210" alt="ByAppBar Static and Floating Loading Pulse" /> |

### Time Pickers
| Time Picker (`Radial Wheels`) | Time Picker (`Analog Dial`) |
| :---: | :---: |
| <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/0.2.7/ByTimePicker%20-%20wheels.png" width="210" alt="ByTimePicker Radial Wheels" /> | <img src="https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/0.2.7/ByTimePicker%20-%20analog.png" width="210" alt="ByTimePicker Interactive Analog Dial" /> |

---

## ✨ Highlights

* ⏱️ **ByTimePicker (Radial Wheels, Step-by-Step & Analog Clock Dial)**:
  * **3 Layouts**: `multiWheel`, guided `stepByStep`, and interactive `analog` clock dial (`ByAnalogClockView`) with `allowLayoutSwitch`, `ByDynamicBorderLayer` dial pulses, and `showQuickPresets`.
  * **Single, Range & Popover Modes**: `ByTimePicker.show`, `ByTimePicker.showRange` (`allowOvernightRange`, `showDurationBadge`), and anchored `showPopover` / `showRangePopover` (shared with `ByDatePicker` via `ByPopoverOverlay`).
* ⌨️ **ByTextField (Kinetic Input, Search & Clear Effects)**:
  * **Input Type Presets (`ByTextFieldType`)**: `text`, `password` (`*` masking + suffix toggle), `search` (`ByTextField.search`), `number`, `decimal`, `email`, `phone`, `url`, and `multiline` with custom `width`/`height`/`padding` overrides.
  * **Debounce Pulse, Search & Clear Effects**: Periodic `topLeft` loading pulse (`isLoading` / `onSearch`), suffix `ByTooltip` error info, kinetic motion (`scalePop`, `shake`, `shakeAndTilt`, `nod`, `squashPop`), and snapshot clear animations (`tiltDrop`, `scatter`, `fade`).
* 📅 **ByDatePicker (Radial Wheels & Scrollable Calendar)**:
  * **3 Layouts**: 3-column `multiWheel` with hold-to-focus, guided `stepByStep` (`ByTabBar` + `Next`/`Back`/`Confirm`), and scrollable `calendar` with `ByDynamicBorderLayer` cell/range pulses.
  * **Single & Range + Restrictions**: `autoPush`/`hardClamp` range validation, `allowLayoutSwitch`, `showQuickPresets`, `Jump to Today`, `ByDateFormatOrder`, and relative restrictions (`disableFutureDates`, `disablePastDates`, `maxPastDuration`).
* 🔘 **ByButton (Flagship Interactive Button & Dynamic Border Pulse)**:
  * **Dynamic Perimeter Beam Sweep (`ByDynamicBorderLayer`)**: High-energy gradient beam that traces the continuous rounded perimeter and corner curves of the button.
  * **State-Transition Energy Pulse**: Automatically triggers a vibrant border pulse when transitioning from disabled to enabled mode (`enableTransitionPulseColors`).
  * **Autonomous Async State**: Passing a `Future Function()` to `onPressed` automatically engages the loading state with a 3-phase circular pulse spinner.
  * **Zero Content Shift**: Maintains button geometry during loading state to prevent layout jank and abrupt size shifts.
  * **Independent Border Widths**: Independent tuning for resting border (`borderWidth`) versus loading border (`loadingBorderWidth`).
  * **4 Visual Variants**: `filled`, `gradient`, `outline`, and `ghost`.
  * **5 Size Presets**: `xs`, `sm`, `md`, `lg`, and `xl` with customizable padding, font sizes, and corner radiuses.

* 🎞️ **BySequence (Sequential Scroll-Driven Animations)**:
  * **Zero-Boilerplate Scroll Reveal**: Progressively reveals children sequentially as the user scrolls without manual controllers or interpolators.
  * **GSAP-Inspired Motion Engine**: 1:1 continuous scrubbing (`scrub: true`), dynamic batch pacing (`ScrollTrigger.batch`), trigger threshold lines, and viewport gating.
  * **Composability**: Overrides via `BySequenceItem`, multi-property `BySequenceAnimation`, and headless observation with `BySequenceController`.

* 🧭 **ByAppBar (Dynamic Floating & Sensor Parallax)**:
  * **Scroll-Driven Floating Transition**: Smoothly animates from edge-docked top navigation to detached frosted floating card based on scroll threshold via ancestor `ByScrollScope` or custom `ScrollController`.
  * **Dynamic Sensor & Motion Tilt**: Directional gradient border stroke that shifts with physical device tilt (gyroscope/accelerometer) on mobile, and adapts to mouse cursor hover parallax on desktop & web with cubic hermite smoothstep blending.
  * **Directional Inner Shadow & Glow**: Optional directional inner ambient sheen (`enableInnerShadow`, `innerShadowOpacity`) with balanced edge-to-edge coverage in resting pose.
  * **Status Bar & Notch Coverage**: Automatically covers top safe area when static, and smoothly fades to transparent when floating so background content scrolls underneath.
  * **Zero-Border Default & Complete Customization**: Fully configurable borders, margins, blur sigma (`floatingBlurSigma`), surface opacity, and custom bottom widgets.

* 📑 **ByTabBar (Fluid Segmented Tab Bar & Scrollable Tabs Rail)**:
  * **Liquid Elastic Morphing**: Stretches the sliding indicator pill dynamically between distant tabs (`enableLiquidMorphing`, `liquidStretchFactor`).
  * **Dual Indicator Styles**: Sliding pill capsule (`ByTabIndicatorStyle.pill`) and docked bottom underline bar (`ByTabIndicatorStyle.underline`).
  * **Dynamic Perimeter Laser Pulses**: Running 3-phase laser beam on the active indicator (`enableDynamicBorder`, `enableSelectionPulse`) and outer container.
  * **Scrollable Tabs Rail**: Horizontal scrolling (`isScrollable: true`) with concentric `innerClipRadius` anti-aliased viewport clipping and isolated scroll notifications.

* ⚓ **ByBottomNav (Glassmorphic Floating Dock)**:
  * **Spring-Physics Interaction**: Smooth spring item expansion and active indicator pill gliding.
  * **Selection Border Pulse**: 3-phase dynamic perimeter border beam pulse on item tap (`enableSelectionPulse`, `selectionPulseColors`).
  * **Frosted Glassmorphism**: Translucent background surface with customizable blur (`blurSigma`) and opacity (`surfaceOpacity`).
  * **Adaptive Layout**: Fluid label/icon layout transitions with mobile-first badge counters (`badge`, `badgeColor`).

* 📂 **BySidebar (Responsive Vertical Navigation Sidebar)**:
  * **Dual Presentation Modes**: Wide-screen docked sidebar ($\ge 700\text{px}$) and small-screen floating overlay drawer ($< 700\text{px}$) with dismissible scrim backdrop.
  * **Tactile Toggle Placement**: Header toggle button (`togglePlacement: BySidebarTogglePlacement.header`) or tactile bottom action tile (`bottomAction`).
  * **Hover Auto-Expand Preview**: Interactive hover-expand preview (`enableHoverExpand`) on desktop and web.
  * **Rich Item Decorators**: Section headers (`BySidebarItem.section`), trailing status widgets (`trailing`), collapsed tooltips, and badges.

* 💀 **ByAutoShimmer (Automated Skeleton Layout Generator)**:
  * **Recursive Tree Inspection**: Automatically produces high-fidelity bone placeholders (`ByBone`) matching exact card, text, avatar, and button dimensions.
  * **Directional Wave Sweeps**: Multi-tone gradient sweeps (`direction: ByShimmerDirection.ltr`, `rtl`, `ttb`, `btt`, `diagonal`).
  * **Gradient Wave Customization**: Rich gradient sweeps with `shimmerGradient` and customizable wave width (`shimmerWaveWidth`).
  * **Seamless State Transitions**: Zero-overflow cross-fade morphing between skeleton and loaded content (`ClipRect` + `OverflowBox`).

* 🎴 **ByCard (Dynamic Motion & Gradient Surfaces)**:
  * **Zero-Boilerplate Sensor Motion (`ByCard.dynamicSensor`)**: Responsive border gradient shifts with device gyroscope/accelerometer motion on mobile, and seamlessly switches to mouse cursor hover parallax on desktop & web with smooth spring return to neutral.
  * **Lifecycle-Safe Stream Handling**: Automatically subscribes to hardware sensors when mounted and disposes on unmount without user state management boilerplate.
  * **Shorthand & Standard Variants**: `ByCard.dynamicSensor` for interactive motion, `ByCard.gradient` for stylized borders, and standard `ByCard` for solid surfaces.

* 🔔 **ByToast**:
  * **Multi-Anchor Positioning**: Supports mobile standard anchors (`top`, `bottom`) and 4-corner desktop/web anchors (`topRight`, `topLeft`, `bottomRight`, `bottomLeft`).
  * **Background Opacity Control**: Fine-tune card surface transparency (0.0 to 1.0) while keeping foreground icons, text, and actions 100% crisp.
  * **Configurable Text Clamping**: Built-in `maxLines` (defaults to 3) and `overflow` (`TextOverflow.ellipsis`) with optional `titleMaxLines`.
  * **Spatial Gestures**: Swipe away to dismiss, or drag towards screen center to morph into a detailed dialog.
  * **1-Click Presets**: `ByToast.showSuccess`, `ByToast.showError`, `ByToast.showWarning`, `ByToast.showInfo`.

* 🔄 **Morphing Dialog (Toast-to-Dialog)**:
  * Seamless spatial morphing from toast notification to a centered modal dialog upon tap or inward drag.
  * Dedicated scrollbar with custom scroll styling for long notification details.
  * Shrink-wrap layout with smooth spring bounce animation.
  * Independent solid surface rendering regardless of initiating toast opacity.

* 💬 **ByDialog**:
  * Standalone modern modal dialogs sharing ByToast's obsidian and sleek styling.
  * Presets for single-button `ByDialog.alert` and two-button `ByDialog.confirm`.
  * Flexible text truncation controls (`messageMaxLines`, `titleMaxLines`).

* 🎨 **Interactive Sample Showcase (`apps/sample`)**:
  * Complete interactive playground to test live animations, corner anchors, opacity sliders, and colors.
  * Centralized theming architecture with instant dark/light/system theme switching.
  * Live **Active Configuration Preview** cards displaying current parameters in real-time.

---

## 📁 Repository Structure

This repository is organized as a Flutter monorepo:

```
By_UI/
├── packages/
│   └── core/           # The published Flutter package (by_ui on pub.dev)
│       ├── example/    # Minimal runnable package example
│       ├── lib/        # Core library source code
│       ├── test/       # Comprehensive unit & widget test suite
│       ├── CHANGELOG.md
│       ├── LICENSE
│       ├── README.md
│       └── pubspec.yaml
├── apps/
│   └── sample/         # Full-featured interactive showcase & playground application
│       ├── lib/        # Showcase screens (Button, Sequence, Toast, Dialog, AppBar, Card, Theme tokens)
│       └── test/       # Showcase widget test suite
```

---

## 🚀 Quick Start

### Using the Package in your Flutter App

Add `by_ui` to your `pubspec.yaml`:

```yaml
dependencies:
  by_ui: ^0.2.8
```

Or run:

```bash
flutter pub add by_ui
```

```dart
import 'package:by_ui/by_ui.dart';

// 1. Interactive Button with Dynamic Border Pulse & Auto-Async Loading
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

// 2. Sequential Scroll-Driven Animations
BySequence(
  scrub: true,
  trigger: 0.85,
  spacing: 12.0,
  children: [
    Text('Item 1'),
    Text('Item 2'),
    Text('Item 3'),
  ],
);

// 3. Dynamic Floating Glassmorphic AppBar with Sensor Parallax
Scaffold(
  extendBodyBehindAppBar: true,
  appBar: ByAppBar(
    isFloatingEnabled: true,
    enableSensor: true,
    enableHoverTilt: true,
    borderGradient: const LinearGradient(
      colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
    ),
    borderWidth: 1.0,
    floatingBlurSigma: 16.0,
    child: const Text('My Floating AppBar'),
  ),
  body: ListView(...),
);

// 4. Dynamic Motion Card (Device tilt on mobile, cursor parallax on desktop/web)
ByCard.dynamicSensor(
  colors: const [Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFFC084FC)],
  borderWidth: 2.0,
  borderRadius: BorderRadius.circular(20),
  padding: const EdgeInsets.all(20),
  child: const Text('Dynamic Motion Card'),
);

// 5. Show a success notification
ByToast.showSuccess(
  context,
  message: 'Transaction saved successfully.',
);

// 6. Show a corner toast with opacity control (desktop/web)
ByToast.show(
  context,
  title: 'Build Finished',
  message: 'Artifacts uploaded to production server.',
  position: ByToastPosition.topRight,
  backgroundOpacity: 0.85,
  icon: Icons.cloud_done_rounded,
);

// 7. Debounced Search Field with Kinetic Clear & Loading Perimeter Pulse
ByTextField.search(
  hintText: 'Search components...',
  clearEffect: ByTextFieldClearEffect.tiltDrop,
  onSearch: (query) async {
    await Future.delayed(const Duration(seconds: 2));
  },
);

// 8. Radial Wheel & Scrollable Calendar Date Picker
final date = await ByDatePicker.show(
  context,
  layout: ByDatePickerLayout.multiWheel,
  allowLayoutSwitch: true,
  disableFutureDates: true,
);
```

---

## 🎮 Running the Showcase Playground

### 🌐 Live Web Demo
Experience all components, dynamic physics, and interactive customization controls live directly in your browser:  
👉 **[by-ui-showcase.vercel.app](https://by-ui-showcase.vercel.app/)**

### 💻 Running Locally

```bash
# 1. Clone the repository
git clone https://github.com/arybayunurwicaksono/By_UI.git
cd By_UI

# 2. Run the interactive sample app
cd apps/sample
flutter pub get
flutter run
```

---

## 🧪 Testing & Validation

All packages are thoroughly tested:

```bash
# Test the core package
cd packages/core
flutter test

# Test the sample showcase app
cd ../../apps/sample
flutter test
```

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](packages/core/LICENSE) file for details.
