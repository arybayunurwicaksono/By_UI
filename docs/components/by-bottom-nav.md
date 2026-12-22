# ByBottomNav

Glassmorphic floating navigation dock with spring-physics item expansion, badge counters, and 3-phase selection perimeter border pulses.

![ByBottomNav Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_bottom_nav.gif)

## Usage

```dart
ByBottomNav(
  items: const [
    ByBottomNavItem(label: 'Home', icon: Icons.home_rounded),
    ByBottomNavItem(label: 'Explore', icon: Icons.explore_rounded, badgeText: 'HOT'),
    ByBottomNavItem(label: 'Profile', icon: Icons.person_rounded),
  ],
  selectedIndex: selectedIndex,
  onItemSelected: (index) => setState(() => selectedIndex = index),
  activeColor: const Color(0xFF00F5FF),
  enableSelectionPulse: true,
);
```
