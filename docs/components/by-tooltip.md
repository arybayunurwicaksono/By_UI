# ByTooltip & ByPopover

Interactive contextual tooltips and popovers with cursor/target anchoring, hover bridge persistence, auto-flipping, and dynamic laser borders.

![ByTooltip Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_tooltip.gif)

## Usage

```dart
ByTooltip(
  anchor: ByTooltipAnchor.target,
  offset: const Offset(0, 10),
  width: 260,
  borderRadius: BorderRadius.circular(14),
  dynamicBorder: const ByDynamicBorder(
    colors: [Color(0xFF38BDF8), Color(0xFF818CF8)],
    duration: Duration(milliseconds: 1400),
  ),
  builder: (context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'User Profile Preview',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => ByTooltipScope.close(context),
          child: const Text('Dismiss'),
        ),
      ],
    ),
  ),
  child: ElevatedButton(
    onPressed: () {},
    child: const Text('Hover or Tap Me'),
  ),
);
```
