# ByAppBar

Dynamic floating frosted-glass AppBar with scroll-triggered morphing, sensor/hover parallax, and dual-mode `isLoading` pulse feedback.

| Floating & Parallax | Loading Pulse (`isLoading`) |
| :---: | :---: |
| ![ByAppBar Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_appbar.gif) | ![ByAppBar Loading Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_appbar_loading.gif) |

## Dynamic Floating Glassmorphic AppBar

```dart
Scaffold(
  extendBodyBehindAppBar: true,
  appBar: ByAppBar(
    isFloatingEnabled: true,
    scrollThreshold: 12.0,
    enableSensor: true,
    enableHoverTilt: true,
    borderGradient: const LinearGradient(
      colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
    ),
    borderWidth: 1.0,
    floatingBlurSigma: 16.0,
    floatingOpacity: 0.84,
    child: const Text(
      'Dynamic Floating AppBar',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
  ),
  body: ListView.builder(
    padding: EdgeInsets.fromLTRB(
      16,
      ByAppBar.getContentTopPadding(context),
      16,
      24,
    ),
    itemCount: 50,
    itemBuilder: (_, index) => ListTile(title: Text('Item $index')),
  ),
);
```

## Loading Pulse (`isLoading`)

When static, `isLoading: true` renders a sliding bottom glow pulse bar. When floating, it runs a continuous `ByDynamicBorderLayer` perimeter beam:

```dart
ByAppBar(
  isFloatingEnabled: true,
  isLoading: isRefreshing,
  loadingPulseColors: const [Color(0xFF06B6D4), Color(0xFF38BDF8)],
  loadingPulseDuration: const Duration(milliseconds: 2000),
  child: const Text('Synced Dashboard'),
);
```
