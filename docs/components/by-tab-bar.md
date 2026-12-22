# ByTabBar

Fluid segmented tab bar and horizontally scrollable tabs rail with liquid elastic morphing and dynamic perimeter laser pulses.

![ByTabBar Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_tab_bar.gif)

## Usage

```dart
ByTabBar(
  tabs: const [
    ByTabItem(label: 'Overview', icon: Icons.dashboard_rounded),
    ByTabItem(label: 'Analytics', icon: Icons.analytics_rounded, badge: 'LIVE'),
    ByTabItem(label: 'Settings', icon: Icons.settings_rounded),
  ],
  selectedIndex: selectedIndex,
  onTabChanged: (index) => setState(() => selectedIndex = index),
  indicatorColor: const Color(0xFF00F5FF),
  enableLiquidMorphing: true,
  enableSelectionPulse: true,
  dynamicBorderColors: const [Colors.white, Color(0xFF00F5FF)],
);
```
