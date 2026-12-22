# BySidebar

Responsive vertical navigation sidebar supporting wide-screen docked mode, mobile overlay drawer mode, hover auto-expand preview, and section headers.

![BySidebar Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_sidebar.gif)

## Usage

```dart
BySidebar(
  items: [
    const BySidebarItem(label: 'Dashboard', icon: Icons.space_dashboard_rounded),
    const BySidebarItem(label: 'Analytics', icon: Icons.query_stats_rounded, badge: 'NEW'),
    BySidebarItem.section(title: 'PREFERENCES'),
    const BySidebarItem(label: 'Settings', icon: Icons.settings_rounded),
  ],
  selectedIndex: selectedIndex,
  onItemSelected: (index) => setState(() => selectedIndex = index),
  isExpanded: isExpanded,
  onToggleExpand: (val) => setState(() => isExpanded = val),
  activeColor: const Color(0xFF00F5FF),
);
```
